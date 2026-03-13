// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bill_loan.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BillLoanAdapter extends TypeAdapter<BillLoan> {
  @override
  final int typeId = 4;

  @override
  BillLoan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BillLoan(
      name: fields[0] as String,
      amount: fields[1] as double,
      paid: fields[2] as bool,
      status: fields[3] as String,
      created: fields[4] as DateTime?,
      due: fields[5] as DateTime?,
      description: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, BillLoan obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.paid)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.created)
      ..writeByte(5)
      ..write(obj.due)
      ..writeByte(6)
      ..write(obj.description);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BillLoanAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
