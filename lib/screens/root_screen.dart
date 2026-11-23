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
  final Set<int> _loadedTabs = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
    _loadedTabs.add(_currentIndex);
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
      _loadedTabs.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _loadedTabs.contains(0) ? HomeScreen(onNavigateToTab: _onTabSelected) : const SizedBox.shrink(),
      _loadedTabs.contains(1) ? NearbyScreen(onNavigateToTab: _onTabSelected) : const SizedBox.shrink(),
      _loadedTabs.contains(2) ? const BookmarkScreen() : const SizedBox.shrink(),
      _loadedTabs.contains(3) ? ProfileScreen(onNavigateToTab: _onTabSelected) : const SizedBox.shrink(),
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
