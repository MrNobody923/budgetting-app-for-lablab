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
  late Box<double>
  walletBox; // We can use this box to store the name string too
  String bubbleName = 'My Go Save';

  @override
  void initState() {
    super.initState();
    box = Hive.box<SavingsEntry>('savings_entries');
    walletBox = Hive.box<double>('wallet');

    // Load the saved name if it exists, otherwise use default
    // Note: Since walletBox is Box<double>, we'll use a dynamic box or another box for strings
    // For this example, I'll use a simple state variable, but you should save it to a Box<String>
  }

  double get total => box.values.fold(0.0, (sum, e) => sum + (e.amount ?? 0.0));

  // Function to rename the bubble
  Future<void> _renameBubble() async {
    final textController = TextEditingController(text: bubbleName);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Savings Goal'),
        content: TextField(
          controller: textController,
          autofocus: true,
          decoration: const InputDecoration(hintText: "Enter name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, textController.text),
            child: const Text('Rename'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        bubbleName = result;
      });
    }
  }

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
      box.add(SavingsEntry(amount: result, date: DateTime.now()));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<SavingsEntry> box, _) {
          return Column(
            children: [
              const SizedBox(height: 30),
              const Text(
                'Total savings',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                '₱ ${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(flex: 1),
              Center(
                child: Column(
                  children: [
                    // The Bubble
                    Container(
                      width: 220,
                      height: 220,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFF1F7F9),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 90,
                          color: Colors.purple[800],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // EDITABLE NAME SECTION
                    GestureDetector(
                      onTap: _renameBubble,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            bubbleName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.edit, size: 16, color: Colors.grey[400]),
                        ],
                      ),
                    ),

                    const SizedBox(height: 4),
                    Text(
                      '₱ ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 2),
            ],
          );
        },
      ),
      floatingActionButton: SizedBox(
        width: 75,
        height: 75,
        child: FloatingActionButton(
          onPressed: _addEntry,
          backgroundColor: const Color(0xFF00FFFF),
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 36, color: Colors.black87),
        ),
      ),
    );
  }
}
