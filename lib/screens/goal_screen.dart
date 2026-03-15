import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/goal.dart';
import '../models/savings_entry.dart';
import '../utils/formatter.dart';

class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  late Box<Goal> box;

  @override
  void initState() {
    super.initState();
    box = Hive.box<Goal>('goals');
  }

  double get totalSaved => _getTotalSavings();

  double _getTotalSavings() {
    final savingsBox = Hive.box<SavingsEntry>('savings_entries');
    return savingsBox.values.fold<double>(
      0.0,
      (sum, e) => sum + (e.amount ?? 0.0),
    );
  }

  double get totalTarget => box.values.fold(0.0, (sum, g) => sum + g.target);
  double get progress => totalTarget == 0 ? 0 : totalSaved / totalTarget;

  void _addGoal() async {
    final targetController = TextEditingController();
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Target for the Year'),
        content: TextField(
          controller: targetController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Target Amount'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(targetController.text);
              if (value != null) Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      box.add(Goal(target: result, saved: 0));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Goal Setting')),
      body: ValueListenableBuilder<Box<SavingsEntry>>(
        valueListenable: Hive.box<SavingsEntry>('savings_entries').listenable(),
        builder: (context, savingsBox, _) {
          final saved = _getTotalSavings();
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                Text(
                  'Total Saved: ${formatCurrency(saved)}',
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Yearly Target: '),
                    Text(
                      formatCurrency(totalTarget),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: totalTarget == 0 ? 0 : saved / totalTarget,
                ),
                const SizedBox(height: 8),
                Text(
                  '${(totalTarget == 0 ? 0 : (saved / totalTarget) * 100).toStringAsFixed(1)}%',
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addGoal,
        child: const Icon(Icons.add),
      ),
    );
  }
}
