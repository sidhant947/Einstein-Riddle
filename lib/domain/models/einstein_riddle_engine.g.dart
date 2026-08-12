// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'einstein_riddle_engine.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EinsteinRiddleEngineAdapter extends TypeAdapter<EinsteinRiddleEngine> {
  @override
  final int typeId = 0;

  @override
  EinsteinRiddleEngine read(BinaryReader reader) {
    return EinsteinRiddleEngine();
  }

  @override
  void write(BinaryWriter writer, EinsteinRiddleEngine obj) {
    writer.writeByte(0);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EinsteinRiddleEngineAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ClueAdapter extends TypeAdapter<Clue> {
  @override
  final int typeId = 2;

  @override
  Clue read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Clue(
      fields[0] as String,
      (fields[2] as List).cast<String>(),
      fields[1] as ClueType,
    );
  }

  @override
  void write(BinaryWriter writer, Clue obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.text)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.data);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClueAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ClueTypeAdapter extends TypeAdapter<ClueType> {
  @override
  final int typeId = 1;

  @override
  ClueType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ClueType.sameHouse;
      case 1:
        return ClueType.leftOf;
      case 2:
        return ClueType.nextTo;
      case 3:
        return ClueType.fixedHouse;
      default:
        return ClueType.sameHouse;
    }
  }

  @override
  void write(BinaryWriter writer, ClueType obj) {
    switch (obj) {
      case ClueType.sameHouse:
        writer.writeByte(0);
        break;
      case ClueType.leftOf:
        writer.writeByte(1);
        break;
      case ClueType.nextTo:
        writer.writeByte(2);
        break;
      case ClueType.fixedHouse:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClueTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
