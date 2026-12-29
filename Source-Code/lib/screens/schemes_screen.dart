import 'package:flutter/material.dart';
import '../models/scheme.dart';
import '../widgets/scheme_card.dart';

/// Full browsable catalog of government schemes with category filter chips.
class SchemesScreen extends StatefulWidget {
  const SchemesScreen({
    super.key,
    required this.schemes,
    required this.compareIds,
    required this.savedIds,
    required this.onToggleCompare,
    required this.onToggleSave,
  });

  final List<GovernmentScheme> schemes;
  final Set<String> compareIds;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleCompare;
  final ValueChanged<String> onToggleSave;

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      'All',
      ...widget.schemes.map((s) => s.category),
    }.toList();

    final filtered = _selectedCategory == 'All'
        ? widget.schemes
        : widget.schemes.where((s) => s.category == _selectedCategory).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'All Government Schemes',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          'Filter by category, save schemes for later, or add up to 3 to compare.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((cat) {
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
        const SizedBox(height: 14),
        ...filtered.map(
          (scheme) => SchemeCard(
            scheme: scheme,
            isComparing: widget.compareIds.contains(scheme.id),
            isSaved: widget.savedIds.contains(scheme.id),
            onToggleCompare: () => widget.onToggleCompare(scheme.id),
            onToggleSave: () => widget.onToggleSave(scheme.id),
          ),
        ),
      ],
    );
  }
}
