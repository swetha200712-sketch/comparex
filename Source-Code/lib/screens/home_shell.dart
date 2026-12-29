import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../data/schemes_data.dart';
import '../models/scheme.dart';
import 'compare_screen.dart';
import 'home_screen.dart';
import 'personal_info_form_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';
import 'schemes_screen.dart';

/// Persistent 5-tab navigation shell: Home, Schemes, Compare, Saved, Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final Set<String> _compareIds = {'pm-jay', 'pmay'};
  final Set<String> _savedIds = {'pm-jay'};
  CitizenProfile _profile = const CitizenProfile();

  void _updateProfile(CitizenProfile updated) {
    setState(() => _profile = updated);
  }

  void _toggleCompare(String id) {
    setState(() {
      if (_compareIds.contains(id)) {
        _compareIds.remove(id);
      } else if (_compareIds.length < 3) {
        _compareIds.add(id);
      }
    });
  }

  void _toggleSave(String id) {
    setState(() {
      if (_savedIds.contains(id)) {
        _savedIds.remove(id);
      } else {
        _savedIds.add(id);
      }
    });
  }

  void _openPersonalInfoForm() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PersonalInfoFormScreen(
          initialProfile: _profile,
          onSave: _updateProfile,
        ),
      ),
    );
  }

  void _showSchemeDetails(GovernmentScheme scheme) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text(scheme.category),
                  side: BorderSide.none,
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
                const SizedBox(height: 6),
                Text(scheme.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(scheme.ministry, style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                Text(scheme.tagline, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                Text('Benefit: ${scheme.benefitLabel}', style: theme.textTheme.titleSmall),
                Text('Processing: ${scheme.processingTime}', style: theme.textTheme.bodySmall),
                Text('Application Mode: ${scheme.applicationMode}', style: theme.textTheme.bodySmall),
                Text('Helpline: ${scheme.helpline}', style: theme.textTheme.bodySmall),
                const SizedBox(height: 14),
                Text('Required Documents', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                ...scheme.documents.map((doc) => Text('• $doc')),
                const SizedBox(height: 14),
                Text('Next Steps', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                ...scheme.nextSteps.map((step) => Text('• $step')),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final compareSchemes =
        kGovernmentSchemes.where((s) => _compareIds.contains(s.id)).toList();
    final savedSchemes =
        kGovernmentSchemes.where((s) => _savedIds.contains(s.id)).toList();

    final screens = [
      HomeScreen(
        schemes: kGovernmentSchemes,
        compareIds: _compareIds,
        onToggleCompare: _toggleCompare,
        onNavigateToTab: _navigateToTab,
        onViewDetails: _showSchemeDetails,
      ),
      SchemesScreen(
        schemes: kGovernmentSchemes,
        compareIds: _compareIds,
        savedIds: _savedIds,
        onToggleCompare: _toggleCompare,
        onToggleSave: _toggleSave,
        onViewDetails: _showSchemeDetails,
      ),
      CompareScreen(selectedSchemes: compareSchemes),
      SavedScreen(
        savedSchemes: savedSchemes,
        compareIds: _compareIds,
        onToggleCompare: _toggleCompare,
        onToggleSave: _toggleSave,
        onBrowseSchemes: () => _navigateToTab(1),
      ),
      ProfileScreen(
        profile: _profile,
        savedCount: _savedIds.length,
        compareCount: _compareIds.length,
        onUpdateProfile: _updateProfile,
        onOpenPersonalInfoForm: _openPersonalInfoForm,
      ),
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
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Schemes',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_compareIds.length}'),
              child: const Icon(Icons.compare_arrows_outlined),
            ),
            selectedIcon: Badge(
              label: Text('${_compareIds.length}'),
              child: const Icon(Icons.compare_arrows_rounded),
            ),
            label: 'Compare',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _savedIds.isNotEmpty,
              label: Text('${_savedIds.length}'),
              child: const Icon(Icons.bookmark_border_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: _savedIds.isNotEmpty,
              label: Text('${_savedIds.length}'),
              child: const Icon(Icons.bookmark_rounded),
            ),
            label: 'Saved',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
