import 'package:hive/hive.dart';
part 'investment.g.dart';

@HiveType(typeId: 3)
class Investment extends HiveObject {
  @HiveField(0)
  String name;
  @HiveField(1)
  double amount;
  @HiveField(2)
  String? description;
  @HiveField(3)
  DateTime? date;

  Investment({
    required this.name,
    required this.amount,
    this.description,
    this.date,
  });
}
