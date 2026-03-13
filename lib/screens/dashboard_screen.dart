import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive/hive.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double walletBalance = 0.0;
  double savings = 0.0;
  double expenses = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final walletBox = await Hive.openBox<double>('wallet');
    final savingsBox = await Hive.openBox('savings_entries');
    final expensesBox = await Hive.openBox('bills_loans');

    setState(() {
      walletBalance = walletBox.get('balance', defaultValue: 0.0) ?? 0.0;

      savings = savingsBox.values.fold(
        0.0,
        (sum, e) => sum + (e['amount'] ?? 0.0),
      );

      expenses = expensesBox.values.fold(
        0.0,
        (sum, e) => sum + (e['amount'] ?? 0.0),
      );
    });
  }

  /// DONUT CHART SECTIONS
  List<PieChartSectionData> _buildDonutSections() {
    final total = walletBalance + savings + expenses;

    if (total == 0) {
      return [
        PieChartSectionData(
          value: 1,
          color: Colors.grey.shade300,
          radius: 35,
          showTitle: false,
        ),
      ];
    }

    return [
      PieChartSectionData(
        value: walletBalance,
        color: const Color(0xFF3B82F6),
        radius: 35,
        showTitle: false,
      ),
      PieChartSectionData(
        value: savings,
        color: const Color(0xFF22C55E),
        radius: 35,
        showTitle: false,
      ),
      PieChartSectionData(
        value: expenses,
        color: const Color(0xFFF59E0B),
        radius: 35,
        showTitle: false,
      ),
    ];
  }

  double _walletPercent() {
    final total = walletBalance + savings + expenses;
    if (total == 0) return 0;
    return (walletBalance / total) * 100;
  }

  Future<void> _cashIn() async {
    final controller = TextEditingController();

    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cash In'),
        content: TextField(
          controller: controller,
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
              final value = double.tryParse(controller.text);
              if (value != null && value > 0) {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (result != null) {
      final walletBox = await Hive.openBox<double>('wallet');

      final newBalance =
          (walletBox.get('balance', defaultValue: 0.0) ?? 0.0) + result;

      await walletBox.put('balance', newBalance);

      setState(() {
        walletBalance = newBalance;
      });
    }
  }

  Future<void> _moveCredits() async {
    final controller = TextEditingController();
    String? selected;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Move Credits'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 16),
            const Text('Where should we move your credits?'),
            const SizedBox(height: 8),
            StatefulBuilder(
              builder: (context, setStateSB) {
                return DropdownButton<String>(
                  value: selected,
                  hint: const Text('Select destination'),
                  items: const [
                    DropdownMenuItem(value: 'savings', child: Text('Savings')),
                    DropdownMenuItem(
                      value: 'investments',
                      child: Text('Investments'),
                    ),
                  ],
                  onChanged: (v) {
                    setStateSB(() => selected = v);
                  },
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value > 0 && selected != null) {
                Navigator.pop(context, {
                  'amount': value,
                  'destination': selected,
                });
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (result != null) {
      final amount = result['amount'];
      final destination = result['destination'];

      final walletBox = await Hive.openBox<double>('wallet');
      final currentBalance = walletBox.get('balance', defaultValue: 0.0) ?? 0.0;

      if (amount > currentBalance) return;

      await walletBox.put('balance', currentBalance - amount);

      if (destination == 'savings') {
        final savingsBox = await Hive.openBox('savings_entries');
        await savingsBox.add({'amount': amount});
      } else {
        final investBox = await Hive.openBox('investments');
        await investBox.add({'amount': amount});
      }

      _fetchData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(title: Text('Dashboard'), pinned: true),

          /// SUMMARY
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Summaries',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryCard(
                    'Wallet',
                    '₱${walletBalance.toStringAsFixed(2)}',
                    Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          'Savings',
                          '₱${savings.toStringAsFixed(2)}',
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          'Expenses',
                          '₱${expenses.toStringAsFixed(2)}',
                          const Color.fromARGB(255, 255, 0, 0),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          /// PROFESSIONAL DONUT CHART
          SliverToBoxAdapter(
            child: Container(
              height: 260,
              margin: const EdgeInsets.all(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 6,
                      centerSpaceRadius: 70,
                      startDegreeOffset: -90,
                      sections: _buildDonutSections(),
                    ),
                    swapAnimationDuration: const Duration(milliseconds: 800),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${_walletPercent().toStringAsFixed(0)}%",
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Wallet",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          /// MODERN WALLET CARD
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 1, 150, 1),
                    Color.fromARGB(254, 0, 82, 3),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Available Balance",
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "₱${walletBalance.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _cashIn,
                        icon: const Icon(Icons.add),
                        label: const Text("Cash In"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.blue,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _moveCredits,
                        icon: const Icon(Icons.swap_horiz),
                        label: const Text("Move"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          /// MODULE GRID
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                final modules = [
                  {
                    'title': 'Savings',
                    'icon': Icons.savings,
                    'route': '/savings',
                  },
                  {'title': 'Goals', 'icon': Icons.flag, 'route': '/goals'},
                  {
                    'title': 'Investments',
                    'icon': Icons.trending_up,
                    'route': '/investments',
                  },
                  {
                    'title': 'Bills/Loans',
                    'icon': Icons.receipt_long,
                    'route': '/bills_loans',
                  },
                ];

                final module = modules[index];

                return _buildModuleCard(
                  context,
                  module['title'] as String,
                  module['icon'] as IconData,
                  module['route'] as String,
                );
              }, childCount: 4),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String amount, Color color) {
    return SizedBox(
      width: double.infinity,
      child: Card(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.black),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                amount,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context,
    String title,
    IconData icon,
    String route,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, route),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.blue.withOpacity(0.1),
                child: Icon(icon, color: const Color.fromARGB(255, 11, 93, 0)),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
