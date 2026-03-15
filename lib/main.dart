import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Models
import 'models/saving_module.dart';
import 'models/savings_entry.dart';
import 'models/goal.dart';
import 'models/investment.dart';
import 'models/bill_loan.dart';

// Screens
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/savings_screen.dart';
import 'screens/goal_screen.dart';
import 'screens/investments_screen.dart';
import 'screens/bills_loans_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register all Adapters
  Hive.registerAdapter(SavingModuleAdapter());
  Hive.registerAdapter(SavingsEntryAdapter());
  Hive.registerAdapter(GoalAdapter());
  Hive.registerAdapter(InvestmentAdapter());
  Hive.registerAdapter(BillLoanAdapter());

  // Open ALL boxes
  await Hive.openBox<double>('wallet');
  await Hive.openBox<SavingModule>('Me');
  await Hive.openBox<SavingModule>('Wife');
  await Hive.openBox<SavingsEntry>('savings_entries');
  await Hive.openBox<Goal>('goals');
  await Hive.openBox<Investment>('investments');
  await Hive.openBox<BillLoan>('bills_loans');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoSave',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.black, width: 1),
          ),
        ),
        // Modern Bottom Nav Theme
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Colors.teal,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          elevation: 10,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        // CRITICAL CHANGE: The dashboard route now points to the Shell
        '/dashboard': (context) => const MainNavigationShell(),
        // These routes are still here for direct navigation if needed
        '/savings': (context) => const SavingsPage(),
        '/goal': (context) => const GoalScreen(),
        '/investments': (context) => const InvestmentsScreen(),
        '/bills_loans': (context) => const BillsLoansScreen(),
      },
    );
  }
}

/// --- MAIN NAVIGATION SHELL ---
/// This holds the BottomBar and swaps the middle content
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  // List of screens corresponding to the bottom bar items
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
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Savings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.track_changes),
            label: 'Goals',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Invest'),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Bills',
          ),
        ],
      ),
    );
  }
}
