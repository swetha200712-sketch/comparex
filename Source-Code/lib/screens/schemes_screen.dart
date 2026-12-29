import 'package:flutter/material.dart';
import '../data/schemes_data.dart';
import '../models/scheme.dart';
import '../widgets/scheme_card.dart';

/// Full browsable listing of government schemes with keyword search,
/// category filters, checkbox selection, selected count, and Compare Now CTA.
class SchemesScreen extends StatefulWidget {
  const SchemesScreen({
    super.key,
    required this.schemes,
    required this.compareIds,
    required this.savedIds,
    required this.onToggleCompare,
    required this.onToggleSave,
    this.onViewDetails,
    this.onCompareNow,
  });

  final List<GovernmentScheme> schemes;
  final Set<String> compareIds;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleCompare;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<GovernmentScheme>? onViewDetails;
  final VoidCallback? onCompareNow;

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesQuery(GovernmentScheme s, String q) {
    if (q.isEmpty) return true;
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
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = 'All';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final q = _query.trim().toLowerCase();
    final selectedCount = widget.compareIds.length;
    final canCompare = selectedCount >= 2;

    final filtered = widget.schemes.where((s) {
      final matchesCategory =
          _selectedCategory == 'All' || s.category == _selectedCategory;
      return matchesCategory && _matchesQuery(s, q);
    }).toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Government Schemes',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Sample Data',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Select at least 2 schemes (up to 3) using checkboxes, then tap Compare Now.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),

              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search schemes (e.g. farmer, health, loan, scholarship)...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),

              // Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: kSchemeCategories.map((cat) {
                    final selected = cat == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                q.isEmpty
                    ? 'Showing ${filtered.length} scheme${filtered.length == 1 ? '' : 's'} in $_selectedCategory'
                    : 'Found ${filtered.length} matching result${filtered.length == 1 ? '' : 's'} for "${_query.trim()}"',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 10),

              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 40, color: colorScheme.onSurfaceVariant),
                        const SizedBox(height: 10),
                        Text('No schemes found', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          q.isEmpty
                              ? 'No sample schemes found in $_selectedCategory.'
                              : 'No government schemes match "${_query.trim()}". Try another keyword.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Reset Search & Filters'),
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
                    showCheckbox: true,
                    onToggleCompare: () => widget.onToggleCompare(scheme.id),
                    onToggleSave: () => widget.onToggleSave(scheme.id),
                    onViewDetails: widget.onViewDetails != null
                        ? () => widget.onViewDetails!(scheme)
                        : null,
                  ),
                ),
            ],
          ),
        ),

        // Selected Count & Compare Now Bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$selectedCount selected',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      canCompare
                          ? 'Ready to compare side-by-side (max 3)'
                          : 'Select at least 2 schemes to compare',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: canCompare ? widget.onCompareNow : null,
                icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                label: const Text('Compare Now'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
