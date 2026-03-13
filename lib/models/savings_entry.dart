import 'package:hive/hive.dart';
part 'savings_entry.g.dart';

@HiveType(typeId: 1)
class SavingsEntry extends HiveObject {
  @HiveField(0)
  double amount;
  @HiveField(1)
  DateTime date;

  SavingsEntry({required this.amount, DateTime? date})
    : date = date ?? DateTime.now();
}
