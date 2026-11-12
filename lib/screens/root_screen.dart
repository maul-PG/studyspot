import 'package:flutter/material.dart';
import '../widgets/navigation/bottom_navigation_dock.dart';
import 'home_screen.dart';
import 'nearby_screen.dart';
import 'bookmark_screen.dart';
import 'profile_screen.dart';

class _RootColors {
  static const Color canvas = Color(0xFFF2F4F0);
}

class RootScreen extends StatefulWidget {
  final int initialTab;

  const RootScreen({super.key, this.initialTab = 0});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(onNavigateToTab: _onTabSelected),
      NearbyScreen(onNavigateToTab: _onTabSelected),
      const BookmarkScreen(),
      ProfileScreen(onNavigateToTab: _onTabSelected),
    ];

    return Scaffold(
      backgroundColor: _RootColors.canvas,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationDock(
        currentIndex: _currentIndex,
        onTabSelected: _onTabSelected,
      ),
    );
  }
}
