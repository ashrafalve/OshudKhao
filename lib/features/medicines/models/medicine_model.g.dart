// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicine_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MedicineModelAdapter extends TypeAdapter<MedicineModel> {
  @override
  final int typeId = 0;

  @override
  MedicineModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MedicineModel(
      id: fields[0] as String,
      name: fields[1] as String,
      nameBn: fields[2] as String?,
      type: fields[3] as String,
      dosage: fields[4] as String,
      times: (fields[5] as List).cast<String>(),
      frequency: fields[6] as String,
      weekDays: (fields[7] as List).cast<int>(),
      startDate: fields[8] as DateTime,
      endDate: fields[9] as DateTime?,
      mealInstruction: fields[10] as String,
      stockCount: fields[11] as int,
      lowStockThreshold: fields[12] as int,
      isActive: fields[13] as bool,
      prescriptionId: fields[14] as String?,
      color: fields[15] as String,
      profileId: fields[16] as String?,
      lastRefillDate: fields[17] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, MedicineModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.nameBn)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.dosage)
      ..writeByte(5)
      ..write(obj.times)
      ..writeByte(6)
      ..write(obj.frequency)
      ..writeByte(7)
      ..write(obj.weekDays)
      ..writeByte(8)
      ..write(obj.startDate)
      ..writeByte(9)
      ..write(obj.endDate)
      ..writeByte(10)
      ..write(obj.mealInstruction)
      ..writeByte(11)
      ..write(obj.stockCount)
      ..writeByte(12)
      ..write(obj.lowStockThreshold)
      ..writeByte(13)
      ..write(obj.isActive)
      ..writeByte(14)
      ..write(obj.prescriptionId)
      ..writeByte(15)
      ..write(obj.color)
      ..writeByte(16)
      ..write(obj.profileId)
      ..writeByte(17)
      ..write(obj.lastRefillDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MedicineModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
