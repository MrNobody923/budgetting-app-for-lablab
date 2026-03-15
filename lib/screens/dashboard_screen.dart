import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/savings_entry.dart';
import '../models/bill_loan.dart';
import '../models/investment.dart';
import '../utils/formatter.dart';

// Import other screens
import 'savings_screen.dart';
import 'goal_screen.dart';
import 'investments_screen.dart';
import 'bills_loans_screen.dart';

/// 1. MAIN NAVIGATION SHELL
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const SavingsPage(),
    const GoalScreen(),
    const InvestmentsScreen(),
    const BillsLoansScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.savings_outlined),
            label: 'Savings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flag_outlined),
            label: 'Goals',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Invest',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Bills',
          ),
        ],
      ),
    );
  }
}

/// 2. REVISED DASHBOARD SCREEN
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
            final totalSavings = savingsBox.values.fold<double>(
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
                                  _buildTopOverviewCard(
                                    walletBalance,
                                    totalSavings,
                                    expenses,
                                    investments,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: _buildBalanceCard(walletBalance),
                            ),
                          ),

                          /// THE GROUPED BAR CHART
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: _buildGroupedBarChart(),
                            ),
                          ),

                          const SliverToBoxAdapter(child: SizedBox(height: 30)),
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

  Widget _buildGroupedBarChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Monthly Trend",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Text(
            "Income, Expenses & Savings",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              _buildLegendItem(color: Colors.teal[300]!, label: "Income"),
              const SizedBox(width: 12),
              _buildLegendItem(color: Colors.red[300]!, label: "Expenses"),
              const SizedBox(width: 12),
              _buildLegendItem(color: Colors.blue[300]!, label: "Savings"),
            ],
          ),
          const SizedBox(height: 24),

          SizedBox(
            height: 220,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceBetween,
                maxY: 6000,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      getTitlesWidget: (value, meta) => Text(
                        '${value.toInt()}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const months = [
                          'Jan',
                          'Feb',
                          'Mar',
                          'Apr',
                          'May',
                          'Jun',
                          'Jul',
                          'Aug',
                          'Sep',
                          'Oct',
                          'Nov',
                          'Dec',
                        ];
                        if (value.toInt() >= 0 &&
                            value.toInt() < months.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              months[value.toInt()],
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const Text("");
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: Colors.grey[200], strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _buildGroupData(0, 5000, 4200, 800), // Jan
                  _buildGroupData(1, 5000, 4100, 900), // Feb
                  _buildGroupData(2, 5200, 4300, 900), // Mar
                  _buildGroupData(3, 5000, 4000, 1000), // Apr
                  _buildGroupData(4, 5000, 4500, 500), // May
                  _buildGroupData(5, 5500, 4200, 1300), // Jun
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _buildGroupData(
    int x,
    double income,
    double expense,
    double savings,
  ) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: income,
          color: Colors.teal[300],
          width: 6,
          borderRadius: BorderRadius.circular(2),
        ),
        BarChartRodData(
          toY: expense,
          color: Colors.red[300],
          width: 6,
          borderRadius: BorderRadius.circular(2),
        ),
        BarChartRodData(
          toY: savings,
          color: Colors.blue[300],
          width: 6,
          borderRadius: BorderRadius.circular(2),
        ),
      ],
    );
  }

  Widget _buildLegendItem({required Color color, required String label}) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildTopOverviewCard(
    double wallet,
    double savings,
    double expenses,
    double investments,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: Column(
        children: [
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
                      wallet,
                      savings,
                      expenses,
                      investments,
                    ),
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${_walletPercent(wallet, savings, expenses, investments).toStringAsFixed(0)}%",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Wallet",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildMiniCard('Wallet', wallet, Colors.blue)),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMiniCard(
                  'Investments',
                  investments,
                  Colors.grey[700]!,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildMiniCard('Savings', savings, Colors.green)),
              const SizedBox(width: 12),
              Expanded(child: _buildMiniCard('Expenses', expenses, Colors.red)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(double balance) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black, width: 1.5),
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
            formatCurrency(balance),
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
                  onPressed: () => _moveCredits(context),
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text("Move"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCard(String title, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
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
        color: Colors.grey[700]!,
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
