import 'package:flutter/material.dart';
import 'package:studbudget/features/budget/presentation/screens/budget_screen.dart';
import 'package:studbudget/features/main/screens/main_screen.dart';
import 'package:studbudget/features/profile/presentation/screens/profile_screen.dart';
import 'package:studbudget/shared/widgets/layout/bottom_navigation_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _pages = <Widget>[
    MainScreen(),
    BudgetScreen(),
    Center(child: Text('Добавить')),
    Center(child: Text('Отчёты')),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
    );
  }
}
