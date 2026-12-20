import 'package:flutter/material.dart';

import '../../core/resources/colors_manager.dart';
import '../../core/widgets/figma_bottom_nav_bar.dart';
import 'tabs/faq/faq_screen.dart';
import 'tabs/home/home_screen.dart';
import 'tabs/more/more_screen.dart';
import 'tabs/tips/tips_screen.dart';

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _selectedNavIndex = 0;
  int _tipsRefreshSignal = 0;

  void _onTabSelected(int index) {
    setState(() {
      _selectedNavIndex = index;
      if (index == 1) {
        _tipsRefreshSignal++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const HomeScreen(),
      TipsScreen(
        onBackTap: () => _onTabSelected(0),
        refreshSignal: _tipsRefreshSignal,
      ),
      FaqScreen(onBackTap: () => _onTabSelected(0)),
      const MoreScreen(),
    ];

    return Scaffold(
      backgroundColor: ColorsManager.white,
      body: IndexedStack(
        index: _selectedNavIndex,
        children: tabs,
      ),
      bottomNavigationBar: FigmaBottomNavBar(
        currentIndex: _selectedNavIndex,
        onTap: _onTabSelected,
      ),
    );
  }
}
