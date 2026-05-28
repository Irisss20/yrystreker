import 'package:hive/hive.dart';

part 'model_transaction.g.dart';

@HiveType(typeId: 0)
class ModelTransaction extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String type;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String category;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String comment;

  @HiveField(6)
  String? title;

  ModelTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    required this.comment,
    this.title,
  });
}
