import 'package:hive/hive.dart';
part 'goal.g.dart';

@HiveType(typeId: 2)
class Goal extends HiveObject {
  @HiveField(0)
  double target;
  @HiveField(1)
  double saved;

  Goal({required this.target, this.saved = 0});
}
