import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/savings_entry.dart';

class SavingsPage extends StatefulWidget {
  const SavingsPage({super.key});

  @override
  State<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<SavingsPage> {
  late Box<SavingsEntry> box;

  @override
  void initState() {
    super.initState();
    box = Hive.box<SavingsEntry>('savings_entries');
  }

  double get total => box.values.fold(0.0, (sum, e) => sum + e.amount);

  Future<void> _addEntry() async {
    final textController = TextEditingController();
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add savings'),
        content: TextField(
          controller: textController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Amount'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(textController.text);
              if (value != null) Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      box.add(SavingsEntry(amount: result));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Savings')),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Total savings: ₱${total.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bubbles = <Widget>[];
                  final entries = box.values.toList();
                  double x = 0, y = 0;
                  double bubbleSize = 70;
                  double spacing = 16;
                  for (int i = 0; i < entries.length; i++) {
                    bubbles.add(
                      Positioned(
                        left: x,
                        top: y,
                        child: _bubble(entries[i].amount),
                      ),
                    );
                    x += bubbleSize + spacing;
                    if (i % 2 == 1) {
                      x = 0;
                      y += bubbleSize * 0.8 + spacing;
                    }
                  }
                  // Add button bubble
                  bubbles.add(
                    Positioned(left: x, top: y, child: _bubbleButton()),
                  );
                  return Stack(children: bubbles);
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: null,
    );
  }

  Widget _bubble(double amount) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color.fromARGB(255, 187, 188, 188),
        border: Border.all(color: Colors.black, width: 1),
      ),
      child: Center(
        child: Text(
          '₱${amount.toStringAsFixed(2)}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _bubbleButton() {
    return GestureDetector(
      onTap: _addEntry,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: const Center(
          child: Icon(Icons.add, color: Colors.black, size: 32),
        ),
      ),
    );
  }
}
