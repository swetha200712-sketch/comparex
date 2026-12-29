import 'package:flutter/material.dart';
import '../models/scheme.dart';

/// Reusable card displaying a government scheme summary with name, category,
/// short description, selection checkbox, View Details button, and bookmark.
class SchemeCard extends StatelessWidget {
  const SchemeCard({
    super.key,
    required this.scheme,
    required this.isComparing,
    required this.onToggleCompare,
    this.isSaved = false,
    this.onToggleSave,
    this.onViewDetails,
    this.showCheckbox = false,
  });

  final GovernmentScheme scheme;
  final bool isComparing;
  final bool isSaved;
  final bool showCheckbox;
  final VoidCallback onToggleCompare;
  final VoidCallback? onToggleSave;
  final VoidCallback? onViewDetails;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isComparing ? colorScheme.primary : colorScheme.outlineVariant,
          width: isComparing ? 1.8 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (showCheckbox) ...[
                  Checkbox(
                    value: isComparing,
                    onChanged: (_) => onToggleCompare(),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const SizedBox(width: 4),
                ],
                Chip(
                  label: Text(scheme.category),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: colorScheme.primaryContainer,
                  side: BorderSide.none,
                ),
                const Spacer(),
                Text(
                  scheme.processingTime,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (onToggleSave != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: isSaved ? colorScheme.primary : colorScheme.onSurfaceVariant,
                    ),
                    tooltip: isSaved ? 'Remove from Saved' : 'Save scheme',
                    onPressed: onToggleSave,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(
              scheme.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              scheme.tagline,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              scheme.benefitLabel,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (onViewDetails != null) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onViewDetails,
                      icon: const Icon(Icons.visibility_outlined, size: 18),
                      label: const Text('View Details'),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                OutlinedButton.icon(
                  onPressed: onToggleCompare,
                  icon: Icon(
                    isComparing ? Icons.check_box_rounded : Icons.add_box_outlined,
                    size: 18,
                  ),
                  label: Text(isComparing ? 'Selected' : 'Select'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
