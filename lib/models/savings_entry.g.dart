// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'savings_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavingsEntryAdapter extends TypeAdapter<SavingsEntry> {
  @override
  final int typeId = 1;

  @override
  SavingsEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavingsEntry(
      amount: fields[0] as double,
      date: fields[1] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, SavingsEntry obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.amount)
      ..writeByte(1)
      ..write(obj.date);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavingsEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
