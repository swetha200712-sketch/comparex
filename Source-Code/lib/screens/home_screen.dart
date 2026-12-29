import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/scheme.dart';
import '../widgets/scheme_card.dart';

/// Main CompareX Home screen with welcome message, search bar, quick actions,
/// Compare Schemes CTA, and featured government schemes.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.schemes,
    required this.compareIds,
    required this.onToggleCompare,
    required this.onNavigateToTab,
    this.onViewDetails,
    this.onOpenEligibility,
  });

  final List<GovernmentScheme> schemes;
  final Set<String> compareIds;
  final ValueChanged<String> onToggleCompare;
  final ValueChanged<int> onNavigateToTab;
  final ValueChanged<GovernmentScheme>? onViewDetails;
  final VoidCallback? onOpenEligibility;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GovernmentScheme> get _filteredSchemes {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.schemes;
    return widget.schemes.where((s) {
      final haystack = [
        s.name,
        s.shortName,
        s.category,
        s.ministry,
        s.tagline,
        s.purpose,
        s.eligibility,
        s.benefitLabel,
        ...s.benefits,
        ...s.documents,
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filteredSchemes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Welcome Message Banner + Compare Schemes Button
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.darkGreen, AppTheme.mediumGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to CompareX',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Find accurate details, check eligibility, and compare '
                'government schemes side-by-side to choose what fits you best.',
                style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.darkGreen,
                ),
                onPressed: () => widget.onNavigateToTab(1),
                icon: const Icon(Icons.compare_arrows_rounded, size: 20),
                label: Text('Compare Schemes (${widget.compareIds.length})'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Search Bar
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Search schemes, categories, or benefits...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
        ),

        const SizedBox(height: 20),

        // Quick Actions
        Text(
          'Quick Actions',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickActionTile(
                icon: Icons.compare_arrows_rounded,
                label: 'Compare',
                onTap: () => widget.onNavigateToTab(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.calculate_outlined,
                label: 'Eligibility',
                onTap: () {
                  if (widget.onOpenEligibility != null) {
                    widget.onOpenEligibility!();
                  } else {
                    widget.onNavigateToTab(2);
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.checklist_rounded,
                label: 'Checklist',
                onTap: () => widget.onNavigateToTab(3),
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        // Featured Government Schemes Header
        Row(
          children: [
            Text(
              _query.isEmpty ? 'Featured Schemes' : 'Search Results',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              '${filtered.length} shown',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.search_off_rounded,
                      size: 36, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 8),
                  const Text('No schemes found'),
                  const SizedBox(height: 4),
                  Text(
                    'Try searching with a different scheme name or keyword.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          )
        else
          ...filtered.map(
            (scheme) => SchemeCard(
              scheme: scheme,
              isComparing: widget.compareIds.contains(scheme.id),
              onToggleCompare: () => widget.onToggleCompare(scheme.id),
              onViewDetails: widget.onViewDetails != null
                  ? () => widget.onViewDetails!(scheme)
                  : null,
            ),
          ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colorScheme.primary, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
