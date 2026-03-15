import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/investment.dart';
import '../utils/formatter.dart';

class InvestmentsScreen extends StatefulWidget {
  const InvestmentsScreen({super.key});

  @override
  State<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends State<InvestmentsScreen> {
  Future<void> _addInvestment() async {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();
    DateTime? pickedDate;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Investment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Investment Name',
                  ),
                ),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Date: '),
                    Text(
                      pickedDate == null
                          ? 'Select'
                          : pickedDate!.toLocal().toString().split(' ')[0],
                    ),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (date != null) setState(() => pickedDate = date);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final amount = double.tryParse(amountController.text);
                if (name.isNotEmpty && amount != null && pickedDate != null) {
                  box.add(
                    Investment(
                      name: name,
                      amount: amount,
                      description: descController.text.trim(),
                      date: pickedDate!,
                    ),
                  );
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result == true) setState(() {});
  }

  late Box<Investment> box;

  @override
  void initState() {
    super.initState();
    box = Hive.box<Investment>('investments');
  }

  double get total => box.values.fold(0.0, (sum, i) => sum + i.amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Investments')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                title: const Text('Total Investments'),
                trailing: Text(
                  formatCurrency(total),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('History', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, Box<Investment> box, _) {
                  if (box.isEmpty) {
                    return const Center(child: Text('No investments yet.'));
                  }
                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, i) {
                      final inv = box.getAt(i)!;
                      return Card(
                        child: ListTile(
                          title: Text(inv.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(formatCurrency(inv.amount)),
                              if (inv.description != null &&
                                  inv.description!.isNotEmpty)
                                Text('Description: ${inv.description!}'),
                              if (inv.date != null)
                                Text(
                                  'Date: ${inv.date!.toLocal().toString().split(' ')[0]}',
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addInvestment,
        child: const Icon(Icons.add),
      ),
    );
  }
}
