import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../data/schemes_data.dart';
import '../models/scheme.dart';
import '../services/local_storage_service.dart';
import 'compare_screen.dart';
import 'eligibility_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'personal_info_form_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';
import 'scheme_details_screen.dart';
import 'schemes_screen.dart';

/// Persistent 5-tab navigation shell: Home, Schemes, Compare, Saved, Profile.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  Set<String> _compareIds = {'pm-jay', 'pmay'};
  Set<String> _savedIds = {'pm-jay'};
  CitizenProfile _profile = const CitizenProfile();
  List<ComparisonHistoryEntry> _comparisonHistory = [];
  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'PM-JAY e-KYC Reminder',
      message: 'Complete Aadhaar e-KYC and keep your Ration Card ready for your saved PM-JAY scheme.',
      type: 'Reminder',
      timeLabel: 'Today',
    ),
    AppNotification(
      id: 'n2',
      title: 'NSP Scholarship Window',
      message: 'Sample update: One-Time Registration (OTR) is typically required before submitting scholarship forms.',
      type: 'Update',
      timeLabel: '2 days ago',
    ),
    AppNotification(
      id: 'n3',
      title: 'Document Checklist Check',
      message: 'Verify your Income Certificate and Address Proof are up to date before applying for housing or credit schemes.',
      type: 'Reminder',
      timeLabel: 'This week',
      isRead: true,
    ),
  ];

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (ctx, setModalState) => NotificationsScreen(
            notifications: _notifications,
            onMarkRead: (id) {
              setState(() {
                final item = _notifications.where((n) => n.id == id);
                if (item.isNotEmpty) item.first.isRead = true;
              });
              setModalState(() {});
            },
            onMarkAllRead: () {
              setState(() {
                for (final n in _notifications) {
                  n.isRead = true;
                }
              });
              setModalState(() {});
            },
            onDismiss: (id) {
              setState(() => _notifications.removeWhere((n) => n.id == id));
              setModalState(() {});
            },
            onClearAll: () {
              setState(() => _notifications.clear());
              setModalState(() {});
            },
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  Future<void> _loadLocalData() async {
    final saved = await LocalStorageService.loadSavedSchemes(
      fallback: const {'pm-jay'},
    );
    final compare = await LocalStorageService.loadCompareIds(
      fallback: const {'pm-jay', 'pmay'},
    );
    final profile = await LocalStorageService.loadProfile();
    final history = await LocalStorageService.loadComparisonHistory();
    if (!mounted) return;
    setState(() {
      _savedIds = saved;
      _compareIds = compare;
      _profile = profile;
      _comparisonHistory = history;
    });
  }

  void _recordComparisonHistory() {
    if (_compareIds.length < 2) return;
    final schemes = kGovernmentSchemes.where((s) => _compareIds.contains(s.id)).toList();
    if (schemes.length < 2) return;
    final ids = schemes.map((s) => s.id).toList();
    final names = schemes.map((s) => s.shortName).toList();
    final sig = ids.join(',');
    if (_comparisonHistory.isNotEmpty &&
        _comparisonHistory.first.schemeIds.join(',') == sig) {
      return;
    }
    final entry = ComparisonHistoryEntry(
      schemeIds: ids,
      schemeNames: names,
      timestamp: DateTime.now(),
    );
    setState(() {
      _comparisonHistory = [entry, ..._comparisonHistory].take(15).toList();
    });
    LocalStorageService.saveComparisonHistory(_comparisonHistory);
  }

  void _restoreComparisonHistory(ComparisonHistoryEntry entry) {
    setState(() {
      _compareIds = entry.schemeIds.take(3).toSet();
      _selectedIndex = 2;
    });
    LocalStorageService.saveCompareIds(_compareIds);
  }

  void _clearComparisonHistory() {
    setState(() => _comparisonHistory = []);
    LocalStorageService.saveComparisonHistory(_comparisonHistory);
  }

  void _updateProfile(CitizenProfile updated) {
    setState(() => _profile = updated);
    LocalStorageService.saveProfile(updated);
  }

  void _toggleCompare(String id) {
    setState(() {
      if (_compareIds.contains(id)) {
        _compareIds.remove(id);
      } else if (_compareIds.length < 3) {
        _compareIds.add(id);
      }
    });
    LocalStorageService.saveCompareIds(_compareIds);
  }

  void _toggleSave(String id) {
    setState(() {
      if (_savedIds.contains(id)) {
        _savedIds.remove(id);
      } else {
        _savedIds.add(id);
      }
    });
    LocalStorageService.saveSchemes(_savedIds);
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeDetailsScreen(
          scheme: scheme,
          isInitiallyComparing: _compareIds.contains(scheme.id),
          onToggleCompare: () {
            _toggleCompare(scheme.id);
            return _compareIds.contains(scheme.id);
          },
        ),
      ),
    );
  }

  void _openEligibilityChecker() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EligibilityScreen(
          initialProfile: _profile,
          onProfileChanged: _updateProfile,
        ),
      ),
    );
  }

  void _navigateToTab(int index) {
    if (index == 2) {
      _recordComparisonHistory();
    }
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
        savedIds: _savedIds,
        onToggleCompare: _toggleCompare,
        onToggleSave: _toggleSave,
        onNavigateToTab: _navigateToTab,
        profile: _profile,
        onViewDetails: _showSchemeDetails,
        onOpenEligibility: _openEligibilityChecker,
      ),
      SchemesScreen(
        schemes: kGovernmentSchemes,
        compareIds: _compareIds,
        savedIds: _savedIds,
        onToggleCompare: _toggleCompare,
        onToggleSave: _toggleSave,
        onViewDetails: _showSchemeDetails,
        onCompareNow: () => _navigateToTab(2),
      ),
      CompareScreen(
        selectedSchemes: compareSchemes,
        profile: _profile,
        onRemoveScheme: _toggleCompare,
        onBrowseSchemes: () => _navigateToTab(1),
        comparisonHistory: _comparisonHistory,
        onRestoreHistory: _restoreComparisonHistory,
        onClearHistory: _clearComparisonHistory,
      ),
      SavedScreen(
        savedSchemes: savedSchemes,
        compareIds: _compareIds,
        onToggleCompare: _toggleCompare,
        onToggleSave: _toggleSave,
        onBrowseSchemes: () => _navigateToTab(1),
        onViewDetails: _showSchemeDetails,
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
        actions: [
          IconButton(
            tooltip: 'Notifications & Reminders',
            onPressed: _openNotifications,
            icon: Badge(
              isLabelVisible: _notifications.any((n) => !n.isRead),
              label: Text('${_notifications.where((n) => !n.isRead).length}'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: screens[_selectedIndex],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateToTab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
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
