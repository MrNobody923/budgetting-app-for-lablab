import 'package:hive/hive.dart';
part 'bill_loan.g.dart';

@HiveType(typeId: 4)
class BillLoan extends HiveObject {
  @HiveField(0)
  String name;
  @HiveField(1)
  double amount;
  @HiveField(2)
  bool paid;
  @HiveField(3)
  String status;
  @HiveField(4)
  DateTime created;
  @HiveField(5)
  DateTime due;
  @HiveField(6)
  String? description;

  BillLoan({
    required this.name,
    required this.amount,
    this.paid = false,
    this.status = 'Unpaid',
    DateTime? created,
    DateTime? due,
    this.description,
  }) : created = created ?? DateTime.now(),
       due = due ?? DateTime.now().add(const Duration(days: 30));
}
