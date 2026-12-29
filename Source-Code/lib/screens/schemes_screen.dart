import 'package:flutter/material.dart';
import '../data/schemes_data.dart';
import '../models/scheme.dart';
import '../widgets/scheme_card.dart';

/// Full browsable listing of government schemes with category filter chips.
class SchemesScreen extends StatefulWidget {
  const SchemesScreen({
    super.key,
    required this.schemes,
    required this.compareIds,
    required this.savedIds,
    required this.onToggleCompare,
    required this.onToggleSave,
    this.onViewDetails,
  });

  final List<GovernmentScheme> schemes;
  final Set<String> compareIds;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleCompare;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<GovernmentScheme>? onViewDetails;

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final filtered = _selectedCategory == 'All'
        ? widget.schemes
        : widget.schemes.where((s) => s.category == _selectedCategory).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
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
          'Filter by category, view scheme details, save favorites, or compare up to 3.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 14),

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
          'Showing ${filtered.length} scheme${filtered.length == 1 ? '' : 's'} in $_selectedCategory',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 10),

        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.filter_list_off_rounded,
                      size: 36, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 8),
                  const Text('No sample schemes found in this category.'),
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
              onToggleSave: () => widget.onToggleSave(scheme.id),
              onViewDetails: widget.onViewDetails != null
                  ? () => widget.onViewDetails!(scheme)
                  : null,
            ),
          ),
      ],
    );
  }
}
