// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'classification_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ClassificationResultModelAdapter
    extends TypeAdapter<ClassificationResultModel> {
  @override
  final int typeId = 0;

  @override
  ClassificationResultModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ClassificationResultModel(
      id: fields[0] as String,
      foodLabel: fields[1] as String,
      confidence: fields[2] as double,
      imagePath: fields[3] as String,
      timestamp: fields[4] as DateTime,
      isOffline: fields[5] as bool,
      source: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ClassificationResultModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.foodLabel)
      ..writeByte(2)
      ..write(obj.confidence)
      ..writeByte(3)
      ..write(obj.imagePath)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.isOffline)
      ..writeByte(6)
      ..write(obj.source);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClassificationResultModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
