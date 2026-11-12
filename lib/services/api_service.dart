import '../models/spot_model.dart';
import '../models/review_model.dart';
import 'database_service.dart';

class ApiService {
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
        ReviewModel(
          id: 2, authorName: 'Juan Titisan', authorNim: '124240147',
          rating: 4.8, comment: 'Stopkontak ada di setiap meja nugas, kopi enak dan bersih.',
          timeAgo: '3 jam yang lalu',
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
      crowdStatus: 'Sedang', rating: 4.8, reviewCount: 98,
      reviews: [
        ReviewModel(
          id: 3, authorName: 'Juan Titisan', authorNim: '124240147',
          rating: 5.0, comment: 'Wi-Fi kampus kencang 120 Mbps, cocok cari jurnal referensi.',
          timeAgo: 'Kemarin',
        ),
      ],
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
    final dbSpots = await DatabaseService.getSpots(category: category, search: search);
    if (dbSpots != null && dbSpots.isNotEmpty) {
      return dbSpots;
    }

    var result = List<SpotModel>.from(_spots);
    if (category != null && category.isNotEmpty && category != 'Semua') {
      result = result.where((s) => s.category.toLowerCase().contains(category.toLowerCase())).toList();
    }
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      result = result.where((s) =>
        s.name.toLowerCase().contains(q) ||
        s.address.toLowerCase().contains(q) ||
        s.area.toLowerCase().contains(q)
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
    await DatabaseService.addSpot(spot);
    _spots.insert(0, spot);
    return true;
  }

  static Future<bool> updateCrowdStatus(int spotId, String status) async {
    await DatabaseService.updateCrowd(spotId, status);
    final index = _spots.indexWhere((s) => s.id == spotId);
    if (index != -1) {
      _spots[index] = _spots[index].copyWith(crowdStatus: status);
    }
    return true;
  }

  static Future<bool> addReview(int spotId, ReviewModel review) async {
    await DatabaseService.addReview(spotId, review);
    final index = _spots.indexWhere((s) => s.id == spotId);
    if (index != -1) {
      final updatedReviews = List<ReviewModel>.from(_spots[index].reviews)..insert(0, review);
      _spots[index] = _spots[index].copyWith(
        reviews: updatedReviews,
        reviewCount: _spots[index].reviewCount + 1,
      );
    }
    return true;
  }
}
