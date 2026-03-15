import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/savings_entry.dart';
import '../models/bill_loan.dart';
import '../models/investment.dart';
import '../utils/formatter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _getFormattedDate() {
    final now = DateTime.now();
    final weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return "${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}, ${now.year}";
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<double>>(
      valueListenable: Hive.box<double>('wallet').listenable(),
      builder: (context, walletBox, _) {
        final walletBalance =
            walletBox.get('balance', defaultValue: 0.0) ?? 0.0;

        return ValueListenableBuilder<Box<SavingsEntry>>(
          valueListenable: Hive.box<SavingsEntry>(
            'savings_entries',
          ).listenable(),
          builder: (context, savingsBox, _) {
            final savings = savingsBox.values.fold<double>(
              0.0,
              (sum, e) => sum + (e.amount ?? 0.0),
            );

            return ValueListenableBuilder<Box<BillLoan>>(
              valueListenable: Hive.box<BillLoan>('bills_loans').listenable(),
              builder: (context, expensesBox, _) {
                final expenses = expensesBox.values.fold<double>(
                  0.0,
                  (sum, e) => sum + (e.amount ?? 0.0),
                );

                return ValueListenableBuilder<Box<Investment>>(
                  valueListenable: Hive.box<Investment>(
                    'investments',
                  ).listenable(),
                  builder: (context, investBox, _) {
                    final investments = investBox.values.fold<double>(
                      0.0,
                      (sum, e) => sum + (e.amount ?? 0.0),
                    );

                    return Scaffold(
                      backgroundColor: const Color(0xFFF8F9FA),
                      body: CustomScrollView(
                        slivers: [
                          const SliverAppBar(
                            title: Text('Dashboard'),
                            pinned: true,
                            backgroundColor: Colors.white,
                            surfaceTintColor: Colors.transparent,
                          ),

                          /// UNIFIED OVERVIEW CARD
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Summaries',
                                    style: TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 16,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _getFormattedDate(),
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),

                                  // --- THE MAIN CONTAINER CARD ---
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.black,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        // 1. The Donut Chart inside the card
                                        SizedBox(
                                          height: 200,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              PieChart(
                                                PieChartData(
                                                  sectionsSpace: 4,
                                                  centerSpaceRadius: 60,
                                                  sections: _buildDonutSections(
                                                    walletBalance,
                                                    savings,
                                                    expenses,
                                                    investments,
                                                  ),
                                                ),
                                              ),
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "${_walletPercent(walletBalance, savings, expenses, investments).toStringAsFixed(0)}%",
                                                    style: const TextStyle(
                                                      fontSize: 28,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  const Text(
                                                    "Wallet",
                                                    style: TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 24),

                                        // 2. The Summary Cards Grid inside the card
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildMiniCard(
                                                'Wallet',
                                                walletBalance,
                                                Colors.blue,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: _buildMiniCard(
                                                'Investments',
                                                investments,
                                                const Color.fromARGB(
                                                  255,
                                                  115,
                                                  115,
                                                  115,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _buildMiniCard(
                                                'Savings',
                                                savings,
                                                Colors.green,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: _buildMiniCard(
                                                'Expenses',
                                                expenses,
                                                Colors.red,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          /// ACTION GRADIENT CARD
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1B5E20),
                                      Color(0xFF4CAF50),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.black,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Available Balance",
                                      style: TextStyle(color: Colors.white70),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatCurrency(walletBalance),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () => _cashIn(context),
                                            icon: const Icon(Icons.add),
                                            label: const Text("Cash In"),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () =>
                                                _moveCredits(context),
                                            icon: const Icon(Icons.swap_horiz),
                                            label: const Text("Move"),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          /// MODULE GRID
                          SliverPadding(
                            padding: const EdgeInsets.all(16),
                            sliver: SliverGrid(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final modules = [
                                  {
                                    'title': 'Savings',
                                    'icon': Icons.savings,
                                    'route': '/savings',
                                  },
                                  {
                                    'title': 'Goals',
                                    'icon': Icons.flag,
                                    'route': '/goal',
                                  },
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
                                final m = modules[index];
                                return _buildModuleCard(
                                  context,
                                  m['title'] as String,
                                  m['icon'] as IconData,
                                  m['route'] as String,
                                );
                              }, childCount: 4),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  // --- REVISED HELPER WIDGETS ---

  Widget _buildMiniCard(String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(
          0xFFF8F9FA,
        ), // Slightly darker grey to distinguish from the white parent card
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatCurrency(amount),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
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
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.black),
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.teal),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // --- CHART & DIALOG LOGIC (UNCHANGED) ---

  List<PieChartSectionData> _buildDonutSections(
    double wallet,
    double savings,
    double expenses,
    double investments,
  ) {
    final total = wallet + savings + expenses + investments;
    if (total == 0)
      return [
        PieChartSectionData(
          value: 1,
          color: Colors.grey[300],
          radius: 25,
          showTitle: false,
        ),
      ];
    return [
      PieChartSectionData(
        value: wallet,
        color: Colors.blue,
        radius: 25,
        showTitle: false,
      ),
      PieChartSectionData(
        value: savings,
        color: Colors.green,
        radius: 25,
        showTitle: false,
      ),
      PieChartSectionData(
        value: expenses,
        color: Colors.red,
        radius: 25,
        showTitle: false,
      ),
      PieChartSectionData(
        value: investments,
        color: const Color.fromARGB(255, 137, 137, 137),
        radius: 25,
        showTitle: false,
      ),
    ];
  }

  double _walletPercent(
    double wallet,
    double savings,
    double expenses,
    double investments,
  ) {
    final total = wallet + savings + expenses + investments;
    return total == 0 ? 0 : (wallet / total) * 100;
  }

  Future<void> _cashIn(BuildContext context) async {
    final controller = TextEditingController();
    final result = await _showAmountDialog(context, "Cash In", controller);
    if (result != null) {
      final box = Hive.box<double>('wallet');
      final current = box.get('balance', defaultValue: 0.0) ?? 0.0;
      await box.put('balance', current + result);
    }
  }

  Future<void> _moveCredits(BuildContext context) async {
    final controller = TextEditingController();
    String? destination;
    final amount = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Move Credits"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),
            DropdownButtonFormField<String>(
              items: const [
                DropdownMenuItem(value: 'savings', child: Text("Savings")),
                DropdownMenuItem(
                  value: 'investments',
                  child: Text("Investments"),
                ),
              ],
              onChanged: (v) => destination = v,
              decoration: const InputDecoration(labelText: "To"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, double.tryParse(controller.text)),
            child: const Text("Confirm"),
          ),
        ],
      ),
    );

    if (amount != null && destination != null) {
      final walletBox = Hive.box<double>('wallet');
      final current = walletBox.get('balance', defaultValue: 0.0) ?? 0.0;
      if (amount <= current) {
        await walletBox.put('balance', current - amount);
        if (destination == 'savings') {
          await Hive.box<SavingsEntry>(
            'savings_entries',
          ).add(SavingsEntry(amount: amount, date: DateTime.now()));
        } else if (destination == 'investments') {
          await Hive.box<Investment>('investments').add(
            Investment(
              amount: amount,
              date: DateTime.now(),
              name: "Moved from Wallet",
            ),
          );
        }
      }
    }
  }

  Future<double?> _showAmountDialog(
    BuildContext context,
    String title,
    TextEditingController controller,
  ) {
    return showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, double.tryParse(controller.text)),
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }
}
