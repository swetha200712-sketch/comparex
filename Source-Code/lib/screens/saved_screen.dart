import 'package:flutter/material.dart';
import '../models/scheme.dart';
import '../widgets/scheme_card.dart';

/// Displays bookmarked/shortlisted schemes for quick review and next steps.
class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.savedSchemes,
    required this.compareIds,
    required this.onToggleCompare,
    required this.onToggleSave,
    required this.onBrowseSchemes,
    this.onViewDetails,
  });

  final List<GovernmentScheme> savedSchemes;
  final Set<String> compareIds;
  final ValueChanged<String> onToggleCompare;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onBrowseSchemes;
  final ValueChanged<GovernmentScheme>? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (savedSchemes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 48,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text('No Saved Schemes Yet', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Bookmark schemes from Home or Schemes to keep them handy here.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: onBrowseSchemes,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: const Text('Browse Schemes'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Saved Schemes', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          '${savedSchemes.length} shortlisted scheme${savedSchemes.length == 1 ? '' : 's'} ready to compare or apply.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 14),
        ...savedSchemes.map(
          (scheme) => SchemeCard(
            scheme: scheme,
            isComparing: compareIds.contains(scheme.id),
            isSaved: true,
            onToggleCompare: () => onToggleCompare(scheme.id),
            onToggleSave: () => onToggleSave(scheme.id),
            onViewDetails: onViewDetails != null ? () => onViewDetails!(scheme) : null,
          ),
        ),
      ],
    );
  }
}
