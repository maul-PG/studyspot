import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class BookmarkSpot extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final String address;

  @HiveField(4)
  final String area;

  @HiveField(5)
  final String wifiSpeed;

  @HiveField(6)
  final String powerOutlets;

  @HiveField(7)
  final String crowdStatus;

  @HiveField(8)
  String studyNote;

  @HiveField(9)
  final DateTime savedAt;

  @HiveField(10)
  final double latitude;

  @HiveField(11)
  final double longitude;

  @HiveField(12)
  final double rating;

  BookmarkSpot({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.area,
    required this.wifiSpeed,
    required this.powerOutlets,
    required this.crowdStatus,
    required this.studyNote,
    required this.savedAt,
    this.latitude = -7.75982,
    this.longitude = 110.40915,
    this.rating = 4.9,
  });

  BookmarkSpot copyWith({
    int? id,
    String? name,
    String? category,
    String? address,
    String? area,
    String? wifiSpeed,
    String? powerOutlets,
    String? crowdStatus,
    String? studyNote,
    DateTime? savedAt,
    double? latitude,
    double? longitude,
    double? rating,
  }) {
    return BookmarkSpot(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      address: address ?? this.address,
      area: area ?? this.area,
      wifiSpeed: wifiSpeed ?? this.wifiSpeed,
      powerOutlets: powerOutlets ?? this.powerOutlets,
      crowdStatus: crowdStatus ?? this.crowdStatus,
      studyNote: studyNote ?? this.studyNote,
      savedAt: savedAt ?? this.savedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating ?? this.rating,
    );
  }
}
