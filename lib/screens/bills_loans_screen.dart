import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/bill_loan.dart';
import '../utils/formatter.dart';

class BillsLoansScreen extends StatefulWidget {
  const BillsLoansScreen({super.key});

  @override
  State<BillsLoansScreen> createState() => _BillsLoansScreenState();
}

class _BillsLoansScreenState extends State<BillsLoansScreen> {
  Future<void> _addBillLoan() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();
    final statusController = TextEditingController();
    DateTime? dueDate;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Bill or Loan'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Required' : null,
                  ),
                  TextFormField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Amount'),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      final amount = double.tryParse(v);
                      if (amount == null) return 'Invalid number';
                      if (amount <= 0) return 'Must be positive';
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  TextFormField(
                    controller: statusController,
                    decoration: const InputDecoration(labelText: 'Status'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Due Date: '),
                      Text(
                        dueDate == null
                            ? 'Select'
                            : dueDate!.toLocal().toString().split(' ')[0],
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
                          if (date != null) setState(() => dueDate = date);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate() && dueDate != null) {
                  final name = nameController.text.trim();
                  final amount = double.parse(amountController.text);
                  box.add(
                    BillLoan(
                      name: name,
                      amount: amount,
                      description: descController.text.trim(),
                      status: statusController.text.trim(),
                      due: dueDate!,
                      created: DateTime.now(),
                      paid: false,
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

  late Box<BillLoan> box;

  @override
  void initState() {
    super.initState();
    box = Hive.box<BillLoan>('bills_loans');
  }

  double get total => box.values.fold(0.0, (sum, b) => sum + b.amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bills & Loans')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: ListTile(
                title: const Text('Total Bills & Loans'),
                trailing: Text(
                  formatCurrency(total),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Bills & Loans', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, Box<BillLoan> box, _) {
                  if (box.isEmpty) {
                    return const Center(child: Text('No bills or loans yet.'));
                  }
                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, i) {
                      final bill = box.getAt(i)!;
                      return Card(
                        child: ListTile(
                          title: Text(bill.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(formatCurrency(bill.amount)),
                              if (bill.description != null &&
                                  bill.description!.isNotEmpty)
                                Text('Description: ${bill.description!}'),
                              Row(
                                children: [
                                  Checkbox(
                                    value: bill.paid,
                                    onChanged: (v) {
                                      bill.paid = v!;
                                      bill.save();
                                      setState(() {});
                                    },
                                  ),
                                  const Text('Paid'),
                                ],
                              ),
                              Text('Status: ${bill.status}'),
                              Text(
                                'Created: ${bill.created.toString().split(' ')[0]}',
                              ),
                              Text('Due: ${bill.due.toString().split(' ')[0]}'),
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
        onPressed: _addBillLoan,
        child: const Icon(Icons.add),
      ),
    );
  }
}
