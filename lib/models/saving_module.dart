import 'package:hive/hive.dart';

part 'saving_module.g.dart';

@HiveType(typeId: 0)
class SavingModule extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  double amount;

  SavingModule({required this.name, required this.amount});
}
