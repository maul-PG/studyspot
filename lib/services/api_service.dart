import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/spot_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import 'session_service.dart';

class ApiService {
  static const List<String> _bases = ['http://10.0.2.2:3000/api', 'http://localhost:3000/api', 'http://192.168.18.236:3000/api'];

  static Future<Map<String, String>> _headers() async {
    final token = await SessionService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response?> _request(String method, String path, {dynamic body, Map<String, String>? query}) async {
    final headers = await _headers();
    for (final base in _bases) {
      try {
        final uri = Uri.parse('$base$path').replace(queryParameters: query?.isEmpty ?? true ? null : query);
        final res = switch (method) {
          'GET' => await http.get(uri, headers: headers).timeout(const Duration(seconds: 15)),
          'POST' => await http.post(uri, headers: headers, body: jsonEncode(body)).timeout(const Duration(seconds: 15)),
          'PATCH' => await http.patch(uri, headers: headers, body: jsonEncode(body)).timeout(const Duration(seconds: 15)),
          'PUT' => await http.put(uri, headers: headers, body: jsonEncode(body)).timeout(const Duration(seconds: 15)),
          _ => null,
        };
        if (res != null && res.statusCode >= 200 && res.statusCode < 500) return res;
      } catch (_) {}
    }
    return null;
  }

  static Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await _request('POST', '/auth/login', body: {'username': username, 'password': password});
    if (res == null) return {'success': false, 'message': 'Gagal terhubung ke server backend.'};
    final json = jsonDecode(res.body);
    if (res.statusCode == 200 && json['success'] == true) {
      final user = UserModel.fromJson(json['data']);
      final token = json['data']?['token']?.toString() ?? '';
      if (token.isNotEmpty) await SessionService.saveToken(token);
      await SessionService.saveCurrentUser(user);
      await SessionService.setLoggedIn(true);
      return {'success': true, 'user': user, 'message': json['message'] ?? 'Login berhasil'};
    }
    return {'success': false, 'message': json['message'] ?? 'Username atau password salah'};
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final res = await _request('POST', '/auth/register', body: data);
    if (res == null) return {'success': false, 'message': 'Gagal terhubung ke server backend.'};
    final json = jsonDecode(res.body);
    return {'success': json['success'] == true, 'message': json['message'] ?? 'Gagal registrasi'};
  }

  static Future<Map<String, dynamic>> verifyOtp({required String email, required String otpCode}) async {
    final res = await _request('POST', '/auth/verify-otp', body: {'email': email, 'otpCode': otpCode});
    if (res == null) return {'success': false, 'message': 'Gagal terhubung ke server backend.'};
    final json = jsonDecode(res.body);
    if (res.statusCode == 200 && json['success'] == true) {
      final user = UserModel.fromJson(json['data']);
      final token = json['data']?['token']?.toString() ?? '';
      if (token.isNotEmpty) await SessionService.saveToken(token);
      await SessionService.saveCurrentUser(user);
      await SessionService.setLoggedIn(true);
      return {'success': true, 'user': user, 'message': json['message'] ?? 'Verifikasi berhasil'};
    }
    return {'success': false, 'message': json['message'] ?? 'Kode OTP tidak cocok'};
  }

  static Future<bool> resendOtp(String email) async {
    final res = await _request('POST', '/auth/resend-otp', body: {'email': email});
    return res != null && jsonDecode(res.body)['success'] == true;
  }

  static Future<Map<String, dynamic>> forgotPassword(String identifier) async {
    final res = await _request('POST', '/auth/forgot-password', body: {'identifier': identifier});
    if (res == null) return {'success': false, 'message': 'Gagal terhubung ke server backend.'};
    final json = jsonDecode(res.body);
    return {'success': json['success'] == true, 'message': json['message'] ?? 'Gagal memproses permintaan'};
  }

  static Future<Map<String, dynamic>> resetPassword({required String email, required String otpCode, required String newPassword}) async {
    final res = await _request('POST', '/auth/reset-password', body: {'email': email, 'otpCode': otpCode, 'newPassword': newPassword});
    if (res == null) return {'success': false, 'message': 'Gagal terhubung ke server backend.'};
    final json = jsonDecode(res.body);
    return {'success': json['success'] == true, 'message': json['message'] ?? 'Gagal mereset kata sandi'};
  }

  static Future<bool> updateProfile({required int id, String? name, String? prodi, String? username, String? password}) async {
    final body = <String, dynamic>{
      if (name != null) 'name': name,
      if (prodi != null) 'prodi': prodi,
      if (username != null) 'username': username,
      if (password != null && password.isNotEmpty) 'password': password,
    };
    final res = await _request('PUT', '/auth/profile/$id', body: body);
    return res != null && jsonDecode(res.body)['success'] == true;
  }

  static Future<List<SpotModel>> getSpots({String? category, String? search}) async {
    final q = <String, String>{
      if (category != null && category.isNotEmpty && category != 'Semua') 'category': category,
      if (search != null && search.isNotEmpty) 'search': search,
    };
    final res = await _request('GET', '/spots', query: q);
    if (res != null && res.statusCode == 200) {
      final json = jsonDecode(res.body);
      if (json['success'] == true && json['data'] is List) {
        return (json['data'] as List).map((item) => SpotModel.fromJson(item)).toList();
      }
    }
    return [];
  }

  static Future<SpotModel?> getSpotById(int id) async {
    final res = await _request('GET', '/spots/$id');
    if (res != null && res.statusCode == 200) {
      final json = jsonDecode(res.body);
      if (json['success'] == true && json['data'] != null) {
        return SpotModel.fromJson(json['data']);
      }
    }
    return null;
  }

  static Future<bool> addSpot(SpotModel spot) async {
    final res = await _request('POST', '/spots', body: {
      'name': spot.name, 'category': spot.category, 'address': spot.address,
      'area': spot.area, 'latitude': spot.latitude, 'longitude': spot.longitude,
      'wifiSpeed': spot.wifiSpeed, 'powerOutlets': spot.powerOutlets,
      'noiseLevel': spot.noiseLevel, 'musholla': spot.musholla,
      'parkingFee': spot.parkingFee, 'openingHours': spot.openingHours,
      'crowdStatus': spot.crowdStatus, 'imageUrl': spot.imageUrl,
    });
    return res != null && jsonDecode(res.body)['success'] == true;
  }

  static Future<bool> updateCrowdStatus(int spotId, String status, {int? userId, String? wifiSpeedMeasured}) async {
    final user = await SessionService.getCurrentUser();
    final body = <String, dynamic>{
      'status': status,
      'userId': userId ?? user?.id,
      if (wifiSpeedMeasured != null) 'wifiSpeedMeasured': wifiSpeedMeasured,
    };
    final res = await _request('PATCH', '/spots/$spotId/crowd', body: body);
    return res != null && jsonDecode(res.body)['success'] == true;
  }

  static String resolveImageUrl(String url) {
    if (url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    final base = _bases.first.replaceAll('/api', '');
    return '$base$url';
  }

  static Future<List<String>> uploadPhotos(List<XFile> files) async {
    if (files.isEmpty) return [];
    try {
      final base64List = <String>[];
      for (final f in files) {
        final bytes = await f.readAsBytes();
        base64List.add('data:image/jpeg;base64,${base64Encode(bytes)}');
      }
      final res = await _request('POST', '/spots/upload', body: {'images': base64List});
      if (res != null && res.statusCode == 200) {
        final json = jsonDecode(res.body);
        if (json['success'] == true && json['data']?['urls'] is List) {
          return List<String>.from(json['data']['urls']);
        }
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> addReview(int spotId, ReviewModel review, {int? userId}) async {
    final user = await SessionService.getCurrentUser();
    final body = <String, dynamic>{
      'userId': userId ?? user?.id ?? 1,
      'rating': review.rating.toInt(),
      'comment': review.comment,
    };
    final res = await _request('POST', '/spots/$spotId/reviews', body: body);
    return res != null && jsonDecode(res.body)['success'] == true;
  }
}
