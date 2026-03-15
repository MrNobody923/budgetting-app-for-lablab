import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/saving_module.dart';
import '../utils/formatter.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.accountName});

  final String accountName;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late Box<SavingModule> box;

  @override
  void initState() {
    super.initState();
    box = Hive.box<SavingModule>(widget.accountName);
  }

  double get total => box.values.fold(0.0, (sum, item) => sum + item.amount);

  void _addOrEditModule([SavingModule? existing]) async {
    final result = await showDialog<SavingModule>(
      context: context,
      builder: (context) => _ModuleDialog(existing: existing),
    );
    if (result != null) {
      if (existing != null) {
        existing.name = result.name;
        existing.amount = result.amount;
        existing.save();
      } else {
        box.add(result);
      }
      setState(() {});
    }
  }

  void _deleteModule(int index) {
    box.deleteAt(index);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.accountName),
        actions: [
          Center(child: Text('Total: ${formatCurrency(total)}')),
          const SizedBox(width: 16),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<SavingModule> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No modules yet'));
          }
          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final module = box.getAt(index)!;
              return ListTile(
                title: Text(module.name),
                subtitle: Text(formatCurrency(module.amount)),
                trailing: PopupMenuButton<String>(
                  onSelected: (choice) {
                    if (choice == 'edit') {
                      _addOrEditModule(module);
                    } else if (choice == 'delete') {
                      _deleteModule(index);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditModule(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ModuleDialog extends StatefulWidget {
  const _ModuleDialog({this.existing});
  final SavingModule? existing;
  @override
  State<_ModuleDialog> createState() => _ModuleDialogState();
}

class _ModuleDialogState extends State<_ModuleDialog> {
  final _formKey = GlobalKey<FormState>();
  late String name;
  late String amount;

  @override
  void initState() {
    super.initState();
    name = widget.existing?.name ?? '';
    amount = widget.existing?.amount.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Module' : 'Edit Module'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              onSaved: (v) => name = v!,
            ),
            TextFormField(
              initialValue: amount,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (double.tryParse(v) == null) return 'Invalid number';
                return null;
              },
              onSaved: (v) => amount = v!,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              final module = SavingModule(
                name: name,
                amount: double.parse(amount),
              );
              Navigator.pop(context, module);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
