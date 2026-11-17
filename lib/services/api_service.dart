import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/spot_model.dart';
import '../models/review_model.dart';
import 'database_service.dart';

class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:3000/api';
  static const String _localUrl = 'http://localhost:3000/api';

  static final List<SpotModel> _spots = [
    SpotModel(
      id: 1, name: 'Ekologi Desk & Coffee', category: 'Coworking',
      address: 'Jl. Pandean Sari Blok IV No.10A, Condongcatur',
      area: 'Condongcatur', latitude: -7.75982, longitude: 110.40915,
      wifiSpeed: '85 Mbps', powerOutlets: 'Tiap Meja',
      noiseLevel: 'Zona Tenang (<45dB)', musholla: 'Lantai 2 Terpisah',
      parkingFee: 'Gratis Mahasiswa', openingHours: '08:00 - 24:00 WIB',
      crowdStatus: 'Sepi', rating: 4.9, reviewCount: 142,
      reviews: [
        ReviewModel(
          id: 1, authorName: "Rafi'i Maulana", authorNim: '124240138',
          rating: 5.0, comment: 'Koneksi 85 Mbps stabil untuk compile Flutter & suasana sangat tenang.',
          timeAgo: '1 jam yang lalu',
        ),
      ],
    ),
    SpotModel(
      id: 2, name: 'Perpustakaan Pusat UPN Veteran', category: 'Perpus',
      address: 'Jl. SWK 104 Ringroad Utara, Condongcatur',
      area: 'Condongcatur', latitude: -7.76180, longitude: 110.40820,
      wifiSpeed: '120 Mbps', powerOutlets: 'Lantai 2',
      noiseLevel: 'Sangat Hening (<35dB)', musholla: 'Tersedia Lengkap',
      parkingFee: 'Gratis Mahasiswa', openingHours: '07:30 - 18:00 WIB',
      crowdStatus: 'Sedang', rating: 4.8, reviewCount: 98, reviews: [],
    ),
    SpotModel(
      id: 3, name: 'Antologi Collaboractive Space', category: 'Coworking',
      address: 'Jl. Tawangsari Gg. Gayamsari II No.9B, Caturtunggal',
      area: 'Caturtunggal', latitude: -7.77123, longitude: 110.38914,
      wifiSpeed: '90 Mbps', powerOutlets: 'Tiap Meja',
      noiseLevel: 'Zona Diskusi Santai', musholla: 'Tersedia Lantai 1',
      parkingFee: 'Rp 2.000', openingHours: '09:00 - 22:00 WIB',
      crowdStatus: 'Sepi', rating: 4.7, reviewCount: 76, reviews: [],
    ),
    SpotModel(
      id: 4, name: 'Couvee Kaliurang', category: 'Kafe',
      address: 'Jl. Kaliurang KM 5.2, Caturtunggal, Depok, Sleman',
      area: 'Kaliurang', latitude: -7.76510, longitude: 110.38310,
      wifiSpeed: '75 Mbps', powerOutlets: 'Banyak Stopkontak',
      noiseLevel: 'Zona Kafe Musik Pelan', musholla: 'Tersedia Terpisah',
      parkingFee: 'Gratis Mahasiswa', openingHours: '08:00 - 00:00 WIB',
      crowdStatus: 'Sedang', rating: 4.8, reviewCount: 115, reviews: [],
    ),
    SpotModel(
      id: 5, name: 'Loko Coffee Shop', category: 'Kafe',
      address: 'Jl. Ps. Kembang, Sosromenduran, Gedong Tengen',
      area: 'Malioboro', latitude: -7.78920, longitude: 110.36450,
      wifiSpeed: '65 Mbps', powerOutlets: 'Area Tertentu',
      noiseLevel: 'Zona Kafe Ramai', musholla: 'Tersedia di Stasiun',
      parkingFee: 'Rp 3.000', openingHours: '24 Jam Nonstop',
      crowdStatus: 'Penuh', rating: 4.6, reviewCount: 204, reviews: [],
    ),
  ];

  static Future<List<SpotModel>> getSpots({String? category, String? search}) async {
    for (final base in [_baseUrl, _localUrl]) {
      try {
        final queryParams = <String, String>{};
        if (category != null && category.isNotEmpty && category != 'Semua') queryParams['category'] = category;
        if (search != null && search.isNotEmpty) queryParams['search'] = search;
        final uri = Uri.parse('$base/spots').replace(queryParameters: queryParams.isEmpty ? null : queryParams);
        final resp = await http.get(uri).timeout(const Duration(seconds: 3));
        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body);
          if (data['success'] == true && data['data'] is List) {
            final List list = data['data'];
            return list.map((item) => SpotModel(
              id: item['id'] as int,
              name: item['name'] ?? '',
              category: item['category'] ?? '',
              address: item['address'] ?? '',
              area: item['area'] ?? 'Condongcatur',
              latitude: (item['latitude'] as num?)?.toDouble() ?? -7.75982,
              longitude: (item['longitude'] as num?)?.toDouble() ?? 110.40915,
              wifiSpeed: item['wifiSpeed'] ?? '85 Mbps',
              powerOutlets: item['powerOutlets'] ?? 'Tiap Meja',
              noiseLevel: item['noiseLevel'] ?? 'Zona Tenang (<45dB)',
              musholla: item['musholla'] ?? 'Lantai 2 Terpisah',
              parkingFee: item['parkingFee'] ?? 'Gratis Mahasiswa',
              openingHours: item['openingHours'] ?? '08:00 - 24:00 WIB',
              crowdStatus: item['crowdStatus'] ?? 'Sepi',
              rating: (item['rating'] as num?)?.toDouble() ?? 4.8,
              reviewCount: item['reviewCount'] as int? ?? 1,
              imageUrl: item['imageUrl'] ?? '',
              reviews: [],
            )).toList();
          }
        }
      } catch (_) {}
    }

    final dbSpots = await DatabaseService.getSpots(category: category, search: search);
    if (dbSpots != null && dbSpots.isNotEmpty) return dbSpots;

    var result = List<SpotModel>.from(_spots);
    if (category != null && category.isNotEmpty && category != 'Semua') {
      result = result.where((s) => s.category.toLowerCase().contains(category.toLowerCase())).toList();
    }
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      result = result.where((s) =>
        s.name.toLowerCase().contains(q) || s.address.toLowerCase().contains(q) || s.area.toLowerCase().contains(q)
      ).toList();
    }
    return result;
  }

  static Future<SpotModel?> getSpotById(int id) async {
    final list = await getSpots();
    try {
      return list.firstWhere((s) => s.id == id);
    } catch (_) {
      return _spots.first;
    }
  }

  static Future<bool> addSpot(SpotModel spot) async {
    for (final base in [_baseUrl, _localUrl]) {
      try {
        await http.post(
          Uri.parse('$base/spots'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': spot.name, 'category': spot.category, 'address': spot.address,
            'area': spot.area, 'latitude': spot.latitude, 'longitude': spot.longitude,
            'wifiSpeed': spot.wifiSpeed, 'powerOutlets': spot.powerOutlets,
            'noiseLevel': spot.noiseLevel, 'musholla': spot.musholla,
            'parkingFee': spot.parkingFee, 'openingHours': spot.openingHours,
            'crowdStatus': spot.crowdStatus, 'imageUrl': spot.imageUrl,
          }),
        ).timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    await DatabaseService.addSpot(spot);
    _spots.insert(0, spot);
    return true;
  }

  static Future<bool> updateCrowdStatus(int spotId, String status) async {
    for (final base in [_baseUrl, _localUrl]) {
      try {
        await http.patch(
          Uri.parse('$base/spots/$spotId/crowd'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'status': status}),
        ).timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    await DatabaseService.updateCrowd(spotId, status);
    final index = _spots.indexWhere((s) => s.id == spotId);
    if (index != -1) _spots[index] = _spots[index].copyWith(crowdStatus: status);
    return true;
  }

  static Future<bool> addReview(int spotId, ReviewModel review) async {
    for (final base in [_baseUrl, _localUrl]) {
      try {
        await http.post(
          Uri.parse('$base/spots/$spotId/reviews'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'rating': review.rating.toInt(), 'comment': review.comment}),
        ).timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
    await DatabaseService.addReview(spotId, review);
    final index = _spots.indexWhere((s) => s.id == spotId);
    if (index != -1) {
      final updatedReviews = List<ReviewModel>.from(_spots[index].reviews)..insert(0, review);
      _spots[index] = _spots[index].copyWith(reviews: updatedReviews, reviewCount: _spots[index].reviewCount + 1);
    }
    return true;
  }
}
