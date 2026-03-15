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
  String bubbleName = 'My Go Save';

  @override
  void initState() {
    super.initState();
    box = Hive.box<SavingsEntry>('savings_entries');
  }

  double get total => box.values.fold(0.0, (sum, e) => sum + (e.amount ?? 0.0));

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
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),

              // --- GOTYME STYLE FONT FOR HEADER ---
              Text(
                '₱ ${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'serif', // Gives that elegant bank look
                  letterSpacing: -1,
                  color: Colors.black,
                ),
              ),

              const Spacer(flex: 1),

              Center(
                child: Column(
                  children: [
                    // The Bubble
                    Container(
                      width: 230,
                      height: 230,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFF1F7F9),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 100,
                          color: Colors.purple[900],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Editable Name Section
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
                          const SizedBox(width: 6),
                          Icon(Icons.edit, size: 16, color: Colors.grey[400]),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // --- GOTYME STYLE FONT FOR BUBBLE AMOUNT ---
                    Text(
                      '₱ ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'serif',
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

      // Floating Action Button
      floatingActionButton: SizedBox(
        width: 80,
        height: 80,
        child: FloatingActionButton(
          onPressed: _addEntry,
          backgroundColor: const Color(0xFF00FFFF), // Cyan
          elevation: 6,
          shape: const CircleBorder(),
          child: const Icon(Icons.add, size: 40, color: Colors.black87),
        ),
      ),
    );
  }
}
