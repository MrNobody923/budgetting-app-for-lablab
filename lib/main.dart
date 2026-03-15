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
  // 1. Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Hive
  await Hive.initFlutter();

  // 3. Register all Adapters
  Hive.registerAdapter(SavingModuleAdapter());
  Hive.registerAdapter(SavingsEntryAdapter());
  Hive.registerAdapter(GoalAdapter());
  Hive.registerAdapter(InvestmentAdapter());
  Hive.registerAdapter(BillLoanAdapter());

  // 4. Open ALL boxes used across the app
  // This is the critical part to fix the "Box not found" error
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
      debugShowCheckedModeBanner: false, // Removes the debug ribbon
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(
          0xFFF5F5F5,
        ), // Light grey for better card contrast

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
          elevation: 0, // Set to 0 because you are using outlines
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: Colors.black,
              width: 1,
            ), // Standard black outline
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.black26),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.black, width: 2),
          ),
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
