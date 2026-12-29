import 'package:flutter/material.dart';
import '../models/scheme.dart';

/// Reusable card displaying a government scheme summary.
class SchemeCard extends StatelessWidget {
  const SchemeCard({
    super.key,
    required this.scheme,
    required this.isComparing,
    required this.onToggleCompare,
  });

  final GovernmentScheme scheme;
  final bool isComparing;
  final VoidCallback onToggleCompare;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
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
              ],
            ),
            const SizedBox(height: 8),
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
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  scheme.benefitLabel,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: onToggleCompare,
                  icon: Icon(isComparing ? Icons.check : Icons.add, size: 18),
                  label: Text(isComparing ? 'Comparing' : 'Compare'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
