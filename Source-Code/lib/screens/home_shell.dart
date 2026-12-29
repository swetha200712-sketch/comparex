import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../data/schemes_data.dart';
import 'compare_screen.dart';
import 'eligibility_screen.dart';
import 'guide_screen.dart';
import 'home_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final Set<String> _compareIds = {'pm-jay', 'pmay'};

  void _toggleCompare(String id) {
    setState(() {
      if (_compareIds.contains(id)) {
        _compareIds.remove(id);
      } else if (_compareIds.length < 3) {
        _compareIds.add(id);
      }
    });
  }

  void _navigateToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final selectedSchemes =
        kGovernmentSchemes.where((s) => _compareIds.contains(s.id)).toList();

    final screens = [
      HomeScreen(
        schemes: kGovernmentSchemes,
        compareIds: _compareIds,
        onToggleCompare: _toggleCompare,
        onNavigateToTab: _navigateToTab,
      ),
      CompareScreen(selectedSchemes: selectedSchemes),
      const EligibilityScreen(),
      GuideScreen(schemes: kGovernmentSchemes),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.appName, style: TextStyle(fontWeight: FontWeight.bold)),
            Text(AppConstants.appTagline, style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateToTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_compareIds.length}'),
              child: const Icon(Icons.compare_arrows_outlined),
            ),
            selectedIcon: Badge(
              label: Text('${_compareIds.length}'),
              child: const Icon(Icons.compare_arrows),
            ),
            label: 'Compare',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Eligibility',
          ),
          const NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Guide',
          ),
        ],
      ),
    );
  }
}
