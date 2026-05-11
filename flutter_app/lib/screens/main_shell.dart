import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'calendar_screen.dart';
import 'ai_screen.dart';
import 'garden_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(
          onViewGarden: () => setState(() => _currentIndex = 3)),
      const CalendarScreen(),
      const AiScreen(),
      const GardenScreen(),
      const ProfileScreen(),
    ];
  }

  static const _navItems = [
    BottomNavigationBarItem(icon: Text('🏠', style: TextStyle(fontSize: 22)), label: '首页'),
    BottomNavigationBarItem(icon: Text('📅', style: TextStyle(fontSize: 22)), label: '日历'),
    BottomNavigationBarItem(icon: Text('🤖', style: TextStyle(fontSize: 22)), label: 'AI顾问'),
    BottomNavigationBarItem(icon: Text('🌿', style: TextStyle(fontSize: 22)), label: '我的菜园'),
    BottomNavigationBarItem(icon: Text('👤', style: TextStyle(fontSize: 22)), label: '我的'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          border: const Border(top: BorderSide(color: Color(0xFFF0F0F0))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textHint,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: _navItems,
        ),
      ),
    );
  }
}

