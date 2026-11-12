import 'review_model.dart';

class SpotModel {
  final int id;
  final String name;
  final String category;
  final String address;
  final String area;
  final double latitude;
  final double longitude;
  final String wifiSpeed;
  final String powerOutlets;
  final String noiseLevel;
  final String musholla;
  final String parkingFee;
  final String openingHours;
  final String crowdStatus;
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final List<ReviewModel> reviews;
  double? distanceMeters;

  SpotModel({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.area,
    required this.latitude,
    required this.longitude,
    required this.wifiSpeed,
    required this.powerOutlets,
    this.noiseLevel = 'Zona Tenang (<45dB)',
    this.musholla = 'Lantai 2 Terpisah',
    this.parkingFee = 'Gratis Mahasiswa',
    this.openingHours = '08:00 - 24:00 WIB',
    this.crowdStatus = 'Sepi',
    this.rating = 4.9,
    this.reviewCount = 142,
    this.imageUrl = '',
    this.reviews = const [],
    this.distanceMeters,
  });

  factory SpotModel.fromJson(Map<String, dynamic> json) {
    var rawReviews = json['reviews'] as List<dynamic>? ?? [];
    List<ReviewModel> parsedReviews = rawReviews
        .map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return SpotModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 1,
      name: json['name'] ?? '',
      category: json['category'] ?? 'Kafe',
      address: json['address'] ?? '',
      area: json['area'] ?? 'Condongcatur',
      latitude: (json['latitude'] is num) ? (json['latitude'] as num).toDouble() : -7.75982,
      longitude: (json['longitude'] is num) ? (json['longitude'] as num).toDouble() : 110.40915,
      wifiSpeed: json['wifi_speed'] ?? json['wifiSpeed'] ?? '85 Mbps',
      powerOutlets: json['power_outlets'] ?? json['powerOutlets'] ?? 'Tiap Meja',
      noiseLevel: json['noise_level'] ?? json['noiseLevel'] ?? 'Zona Tenang (<45dB)',
      musholla: json['musholla'] ?? 'Lantai 2 Terpisah',
      parkingFee: json['parking_fee'] ?? json['parkingFee'] ?? 'Gratis Mahasiswa',
      openingHours: json['opening_hours'] ?? json['openingHours'] ?? '08:00 - 24:00 WIB',
      crowdStatus: json['crowd_status'] ?? json['crowdStatus'] ?? 'Sepi',
      rating: (json['rating'] is num) ? (json['rating'] as num).toDouble() : 4.9,
      reviewCount: json['review_count'] ?? json['reviewCount'] ?? 142,
      imageUrl: json['image_url'] ?? json['imageUrl'] ?? '',
      reviews: parsedReviews,
      distanceMeters: (json['distance_meters'] is num)
          ? (json['distance_meters'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'address': address,
      'area': area,
      'latitude': latitude,
      'longitude': longitude,
      'wifi_speed': wifiSpeed,
      'power_outlets': powerOutlets,
      'noise_level': noiseLevel,
      'musholla': musholla,
      'parking_fee': parkingFee,
      'opening_hours': openingHours,
      'crowd_status': crowdStatus,
      'rating': rating,
      'review_count': reviewCount,
      'image_url': imageUrl,
      'reviews': reviews.map((e) => e.toJson()).toList(),
    };
  }

  SpotModel copyWith({
    int? id,
    String? name,
    String? category,
    String? address,
    String? area,
    double? latitude,
    double? longitude,
    String? wifiSpeed,
    String? powerOutlets,
    String? noiseLevel,
    String? musholla,
    String? parkingFee,
    String? openingHours,
    String? crowdStatus,
    double? rating,
    int? reviewCount,
    String? imageUrl,
    List<ReviewModel>? reviews,
    double? distanceMeters,
  }) {
    return SpotModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      address: address ?? this.address,
      area: area ?? this.area,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      wifiSpeed: wifiSpeed ?? this.wifiSpeed,
      powerOutlets: powerOutlets ?? this.powerOutlets,
      noiseLevel: noiseLevel ?? this.noiseLevel,
      musholla: musholla ?? this.musholla,
      parkingFee: parkingFee ?? this.parkingFee,
      openingHours: openingHours ?? this.openingHours,
      crowdStatus: crowdStatus ?? this.crowdStatus,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      imageUrl: imageUrl ?? this.imageUrl,
      reviews: reviews ?? this.reviews,
      distanceMeters: distanceMeters ?? this.distanceMeters,
    );
  }
}
