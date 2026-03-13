import 'package:flutter/material.dart';

class AccountSelectionScreen extends StatelessWidget {
  const AccountSelectionScreen({super.key});

  static const List<String> accounts = ['Me', 'Wife'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Account')),
      body: ListView.builder(
        itemCount: accounts.length,
        itemBuilder: (context, index) {
          final name = accounts[index];
          return ListTile(
            title: Text(name),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.pushNamed(context, '/account', arguments: name);
            },
          );
        },
      ),
    );
  }
}
