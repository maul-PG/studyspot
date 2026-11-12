import 'package:hive/hive.dart';
import 'bookmark_spot.dart';

class BookmarkSpotAdapter extends TypeAdapter<BookmarkSpot> {
  @override
  final int typeId = 0;

  @override
  BookmarkSpot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BookmarkSpot(
      id: fields[0] as int,
      name: fields[1] as String,
      category: fields[2] as String,
      address: fields[3] as String,
      area: fields[4] as String,
      wifiSpeed: fields[5] as String,
      powerOutlets: fields[6] as String,
      crowdStatus: fields[7] as String,
      studyNote: fields[8] as String,
      savedAt: fields[9] as DateTime,
      latitude: (fields[10] as num?)?.toDouble() ?? -7.75982,
      longitude: (fields[11] as num?)?.toDouble() ?? 110.40915,
      rating: (fields[12] as num?)?.toDouble() ?? 4.9,
    );
  }

  @override
  void write(BinaryWriter writer, BookmarkSpot obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.address)
      ..writeByte(4)
      ..write(obj.area)
      ..writeByte(5)
      ..write(obj.wifiSpeed)
      ..writeByte(6)
      ..write(obj.powerOutlets)
      ..writeByte(7)
      ..write(obj.crowdStatus)
      ..writeByte(8)
      ..write(obj.studyNote)
      ..writeByte(9)
      ..write(obj.savedAt)
      ..writeByte(10)
      ..write(obj.latitude)
      ..writeByte(11)
      ..write(obj.longitude)
      ..writeByte(12)
      ..write(obj.rating);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookmarkSpotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
