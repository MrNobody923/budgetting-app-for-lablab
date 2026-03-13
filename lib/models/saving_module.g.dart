// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saving_module.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavingModuleAdapter extends TypeAdapter<SavingModule> {
  @override
  final int typeId = 0;

  @override
  SavingModule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavingModule(
      name: fields[0] as String,
      amount: fields[1] as double,
    );
  }

  @override
  void write(BinaryWriter writer, SavingModule obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.amount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavingModuleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
