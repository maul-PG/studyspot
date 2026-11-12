import 'package:postgres/postgres.dart';
import '../models/spot_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';

class DatabaseService {
  static const String _host = 'aws-1-ap-northeast-1.pooler.supabase.com';
  static const int _port = 5432;
  static const String _database = 'postgres';
  static const String _username = 'postgres.aomynqdduhzlgddvvpzv';
  static const String _password = 'studyspot2026';

  static Future<Connection?> _connect() async {
    try {
      final conn = await Connection.open(
        Endpoint(
          host: _host,
          database: _database,
          username: _username,
          password: _password,
          port: _port,
        ),
        settings: const ConnectionSettings(
          sslMode: SslMode.require,
          connectTimeout: Duration(seconds: 4),
        ),
      );
      return conn;
    } catch (_) {
      return null;
    }
  }

  static Future<List<SpotModel>?> getSpots({String? category, String? search}) async {
    final conn = await _connect();
    if (conn == null) return null;
    try {
      final rows = await conn.execute(
        'SELECT id, name, category, address, latitude, longitude, wifi_speed, '
        'power_outlets, noise_level, musholla, parking_fee, opening_hours, '
        'crowd_status, image_url FROM spots ORDER BY id ASC;',
      );
      final List<SpotModel> list = [];
      for (final r in rows) {
        list.add(SpotModel(
          id: r[0] as int,
          name: r[1]?.toString() ?? '',
          category: r[2]?.toString() ?? '',
          address: r[3]?.toString() ?? '',
          area: 'Condongcatur',
          latitude: (r[4] as num?)?.toDouble() ?? -7.75982,
          longitude: (r[5] as num?)?.toDouble() ?? 110.40915,
          wifiSpeed: r[6]?.toString() ?? '85 Mbps',
          powerOutlets: r[7]?.toString() ?? 'Tiap Meja',
          noiseLevel: r[8]?.toString() ?? 'Zona Tenang (<45dB)',
          musholla: r[9]?.toString() ?? 'Lantai 2 Terpisah',
          parkingFee: r[10]?.toString() ?? 'Gratis Mahasiswa',
          openingHours: r[11]?.toString() ?? '08:00 - 24:00 WIB',
          crowdStatus: r[12]?.toString() ?? 'Sepi',
          rating: 4.8,
          reviewCount: 1,
          imageUrl: r[13]?.toString() ?? '',
          reviews: [],
        ));
      }
      await conn.close();

      var result = list;
      if (category != null && category.isNotEmpty && category != 'Semua') {
        result = result.where((s) => s.category.toLowerCase().contains(category.toLowerCase())).toList();
      }
      if (search != null && search.isNotEmpty) {
        final q = search.toLowerCase();
        result = result.where((s) =>
          s.name.toLowerCase().contains(q) || s.address.toLowerCase().contains(q)).toList();
      }
      return result;
    } catch (_) {
      await conn.close();
      return null;
    }
  }

  static Future<bool> addSpot(SpotModel spot) async {
    final conn = await _connect();
    if (conn == null) return false;
    try {
      await conn.execute(
        Sql.named(
          'INSERT INTO spots (name, category, address, latitude, longitude, wifi_speed, '
          'power_outlets, noise_level, musholla, parking_fee, opening_hours, crowd_status, image_url) '
          'VALUES (@name, @cat, @addr, @lat, @lng, @wifi, @outlets, @noise, @mus, @park, @hours, @crowd, @img);',
        ),
        parameters: {
          'name': spot.name, 'cat': spot.category, 'addr': spot.address,
          'lat': spot.latitude, 'lng': spot.longitude, 'wifi': spot.wifiSpeed,
          'outlets': spot.powerOutlets, 'noise': spot.noiseLevel, 'mus': spot.musholla,
          'park': spot.parkingFee, 'hours': spot.openingHours, 'crowd': spot.crowdStatus,
          'img': spot.imageUrl,
        },
      );
      await conn.close();
      return true;
    } catch (_) {
      await conn.close();
      return false;
    }
  }

  static Future<bool> updateCrowd(int spotId, String status) async {
    final conn = await _connect();
    if (conn == null) return false;
    try {
      await conn.execute(
        Sql.named('UPDATE spots SET crowd_status = @status, updated_at = NOW() WHERE id = @id;'),
        parameters: {'status': status, 'id': spotId},
      );
      await conn.execute(
        Sql.named('INSERT INTO crowd_reports (status, spot_id, reported_at) VALUES (@status, @id, NOW());'),
        parameters: {'status': status, 'id': spotId},
      );
      await conn.close();
      return true;
    } catch (_) {
      await conn.close();
      return false;
    }
  }

  static Future<bool> addReview(int spotId, ReviewModel review) async {
    final conn = await _connect();
    if (conn == null) return false;
    try {
      await conn.execute(
        Sql.named('INSERT INTO reviews (rating, comment, spot_id, created_at) VALUES (@rating, @comment, @spotId, NOW());'),
        parameters: {'rating': review.rating.toInt(), 'comment': review.comment, 'spotId': spotId},
      );
      await conn.close();
      return true;
    } catch (_) {
      await conn.close();
      return false;
    }
  }

  static Future<UserModel?> login(String username, String password) async {
    final conn = await _connect();
    if (conn == null) return null;
    try {
      final rows = await conn.execute(
        Sql.named('SELECT id, name, nim, prodi, email, username FROM users WHERE (username = @u OR nim = @u) LIMIT 1;'),
        parameters: {'u': username},
      );
      if (rows.isEmpty) {
        await conn.close();
        return null;
      }
      final r = rows.first;
      final user = UserModel(
        id: r[0] as int,
        name: r[1]?.toString() ?? '',
        nim: r[2]?.toString() ?? '',
        prodi: r[3]?.toString() ?? '',
        email: r[4]?.toString() ?? '',
        username: r[5]?.toString() ?? '',
      );
      await conn.close();
      return user;
    } catch (_) {
      await conn.close();
      return null;
    }
  }
}
