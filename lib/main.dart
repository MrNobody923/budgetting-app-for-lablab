import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/saving_module.dart';
import 'models/savings_entry.dart';
import 'models/goal.dart';
import 'models/investment.dart';
import 'models/bill_loan.dart';

import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/savings_screen.dart';
import 'screens/goal_screen.dart';
import 'screens/investments_screen.dart';
import 'screens/bills_loans_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(SavingModuleAdapter());
  Hive.registerAdapter(SavingsEntryAdapter());
  Hive.registerAdapter(GoalAdapter());
  Hive.registerAdapter(InvestmentAdapter());
  Hive.registerAdapter(BillLoanAdapter());

  // open boxes for various data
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.white,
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
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 18),
          bodyMedium: TextStyle(fontSize: 16),
          labelLarge: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/savings': (context) => const SavingsPage(),
        '/goal': (context) => const GoalScreen(),
        '/investments': (context) => const InvestmentsScreen(),
        '/bills_loans': (context) => const BillsLoansScreen(),
      },
    );
  }
}
