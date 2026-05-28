
part of 'model_transaction.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ModelTransactionAdapter extends TypeAdapter<ModelTransaction> {
  @override
  final int typeId = 0;

  @override
  ModelTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ModelTransaction(
      id: fields[0] as String,
      type: fields[1] as String,
      amount: fields[2] as double,
      category: fields[3] as String,
      date: fields[4] as DateTime,
      comment: fields[5] as String,
      title: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ModelTransaction obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.comment)
      ..writeByte(6)
      ..write(obj.title);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ModelTransactionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
