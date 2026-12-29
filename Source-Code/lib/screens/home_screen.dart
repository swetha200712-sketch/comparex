import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/scheme.dart';
import '../services/eligibility_service.dart';
import '../widgets/scheme_card.dart';

/// Main CompareX Home screen with welcome message, search bar, quick actions,
/// Compare Schemes CTA, Recommended Schemes matching the user's profile,
/// and featured government schemes.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.schemes,
    required this.compareIds,
    required this.onToggleCompare,
    required this.onNavigateToTab,
    this.savedIds = const {},
    this.onToggleSave,
    this.profile = const CitizenProfile(),
    this.onViewDetails,
    this.onOpenEligibility,
  });

  final List<GovernmentScheme> schemes;
  final Set<String> compareIds;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleCompare;
  final ValueChanged<String>? onToggleSave;
  final ValueChanged<int> onNavigateToTab;
  final CitizenProfile profile;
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

  String _matchReason(EligibilityResult result) {
    final passedLabels = result.criteria
        .where((c) => c.passed && !c.uncertain)
        .map((c) => c.criterion)
        .toList();
    if (result.status == EligibilityStatus.eligible) {
      return 'Matches your ${passedLabels.join(', ').toLowerCase()}.';
    }
    final verifyLabels = result.criteria
        .where((c) => c.uncertain)
        .map((c) => c.criterion)
        .toList();
    return 'Partial match — verify ${verifyLabels.isEmpty ? 'official criteria' : verifyLabels.join(', ').toLowerCase()}.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filteredSchemes;

    final evaluated = widget.schemes
        .map((s) => (scheme: s, result: EligibilityService.evaluate(s, widget.profile)))
        .toList();
    final directMatches = evaluated
        .where((e) => e.result.status == EligibilityStatus.eligible)
        .toList();
    final recommended = (directMatches.isNotEmpty
            ? directMatches
            : evaluated.where((e) => e.result.status == EligibilityStatus.needsVerification).toList())
        .take(3)
        .toList();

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
                onPressed: () => widget.onNavigateToTab(2),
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
                onTap: () => widget.onNavigateToTab(2),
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
                    widget.onNavigateToTab(4);
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionTile(
                icon: Icons.bookmark_border_rounded,
                label: 'Saved',
                onTap: () => widget.onNavigateToTab(3),
              ),
            ),
          ],
        ),

        // Recommended Schemes Section (based on user's entered profile details)
        if (_query.isEmpty && recommended.isNotEmpty) ...[
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recommended for You',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: widget.onOpenEligibility,
                child: const Text('Edit Details'),
              ),
            ],
          ),
          Text(
            'Based on your profile: Age ${widget.profile.age}, '
            '₹${widget.profile.annualIncome.toStringAsFixed(0)}/yr, '
            '${widget.profile.occupation}, ${widget.profile.location}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          ...recommended.map((entry) {
            final s = entry.scheme;
            final res = entry.result;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            res.status.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.category,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_outline_rounded,
                            size: 16, color: colorScheme.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Reason: ${_matchReason(res)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: widget.onViewDetails != null
                            ? () => widget.onViewDetails!(s)
                            : null,
                        icon: const Icon(Icons.visibility_outlined, size: 16),
                        label: const Text('View Details'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],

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
              isSaved: widget.savedIds.contains(scheme.id),
              onToggleCompare: () => widget.onToggleCompare(scheme.id),
              onToggleSave: widget.onToggleSave != null
                  ? () => widget.onToggleSave!(scheme.id)
                  : null,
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
