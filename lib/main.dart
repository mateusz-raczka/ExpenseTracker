import 'package:flutter/material.dart';
import 'package:flutter_application/screens/login_screen.dart';
import 'package:flutter_application/screens/transactions_screen.dart';
import 'package:flutter_application/screens/category_budget_screen.dart';
import 'package:flutter_application/screens/charts_screen.dart';

void main() {
  runApp(ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginScreen(),
        '/transactions': (context) => TransactionsScreen(),
        '/budgets': (context) => CategoryBudgetScreen(),
        '/charts': (context) => ChartsScreen(),
      },
    );
  }
}