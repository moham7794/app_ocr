// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_field_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TemplateFieldModelAdapter extends TypeAdapter<TemplateFieldModel> {
  @override
  final int typeId = 0;

  @override
  TemplateFieldModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TemplateFieldModel(
      id: fields[0] as String,
      label: fields[1] as String,
      left: fields[2] as double,
      top: fields[3] as double,
      width: fields[4] as double,
      height: fields[5] as double,
    );
  }

  @override
  void write(BinaryWriter writer, TemplateFieldModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.label)
      ..writeByte(2)
      ..write(obj.left)
      ..writeByte(3)
      ..write(obj.top)
      ..writeByte(4)
      ..write(obj.width)
      ..writeByte(5)
      ..write(obj.height);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemplateFieldModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
