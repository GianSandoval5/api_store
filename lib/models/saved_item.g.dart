// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SavedItemAdapter extends TypeAdapter<SavedItem> {
  @override
  final int typeId = 0;

  @override
  SavedItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavedItem(
      id: fields[0] as String,
      customName: fields[1] as String,
      productId: fields[2] as int,
      productTitle: fields[3] as String,
      productPrice: fields[4] as double,
      productImage: fields[5] as String,
      productDescription: fields[6] as String,
      productCategory: fields[7] as String,
      createdAt: fields[8] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SavedItem obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customName)
      ..writeByte(2)
      ..write(obj.productId)
      ..writeByte(3)
      ..write(obj.productTitle)
      ..writeByte(4)
      ..write(obj.productPrice)
      ..writeByte(5)
      ..write(obj.productImage)
      ..writeByte(6)
      ..write(obj.productDescription)
      ..writeByte(7)
      ..write(obj.productCategory)
      ..writeByte(8)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
