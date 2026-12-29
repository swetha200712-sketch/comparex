import 'package:flutter/material.dart';
import '../models/scheme.dart';
import '../services/eligibility_service.dart';

/// Mobile-friendly side-by-side comparison table for 2–3 selected schemes.
/// Compares: Scheme Name, Eligibility, Benefits, Financial Assistance,
/// Documents, and Application Procedure.
class CompareScreen extends StatelessWidget {
  const CompareScreen({
    super.key,
    required this.selectedSchemes,
    this.profile = const CitizenProfile(),
    this.onRemoveScheme,
    this.onBrowseSchemes,
  });

  final List<GovernmentScheme> selectedSchemes;
  final CitizenProfile profile;
  final ValueChanged<String>? onRemoveScheme;
  final VoidCallback? onBrowseSchemes;

  Color _statusBg(EligibilityStatus status) {
    switch (status) {
      case EligibilityStatus.eligible:
        return const Color(0xFFD7F5E3);
      case EligibilityStatus.notEligible:
        return const Color(0xFFFEE2E2);
      case EligibilityStatus.needsVerification:
        return const Color(0xFFFEF3C7);
    }
  }

  Color _statusFg(EligibilityStatus status) {
    switch (status) {
      case EligibilityStatus.eligible:
        return const Color(0xFF14532D);
      case EligibilityStatus.notEligible:
        return const Color(0xFF991B1B);
      case EligibilityStatus.needsVerification:
        return const Color(0xFF92400E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (selectedSchemes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.compare_arrows_rounded,
                      size: 48, color: colorScheme.primary),
                  const SizedBox(height: 12),
                  Text('No Schemes Selected', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Select at least 2 schemes from the Schemes tab to compare them side-by-side.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                  if (onBrowseSchemes != null) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: onBrowseSchemes,
                      icon: const Icon(Icons.grid_view_rounded, size: 18),
                      label: const Text('Select Schemes'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    final evalMap = <String, EligibilityResult>{
      for (final s in selectedSchemes) s.id: EligibilityService.evaluate(s, profile),
    };

    const double labelColWidth = 128;
    const double schemeColWidth = 210;

    TableRow buildRow({
      required String label,
      required List<Widget> cells,
      bool isHeader = false,
      bool alternate = false,
    }) {
      final bgColor = isHeader
          ? colorScheme.primaryContainer
          : alternate
              ? colorScheme.primaryContainer.withOpacity(0.22)
              : colorScheme.surface;

      return TableRow(
        decoration: BoxDecoration(color: bgColor),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isHeader ? colorScheme.primary : colorScheme.onSurface,
              ),
            ),
          ),
          ...cells.map(
            (c) => Container(
              padding: const EdgeInsets.all(12),
              child: c,
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Side-by-Side Comparison', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          selectedSchemes.length < 2
              ? 'Select 1 more scheme for a complete side-by-side comparison. Scroll horizontally on smaller screens.'
              : 'Comparing ${selectedSchemes.length} schemes. Swipe horizontally to inspect every column.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),

        // Selected scheme chips with quick remove
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: selectedSchemes.map((s) {
            return InputChip(
              label: Text(s.shortName),
              onDeleted: onRemoveScheme != null ? () => onRemoveScheme!(s.id) : null,
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        // Scrollable Comparison Table
        Card(
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultVerticalAlignment: TableCellVerticalAlignment.top,
              border: TableBorder(
                horizontalInside: BorderSide(color: colorScheme.outlineVariant),
                verticalInside: BorderSide(color: colorScheme.outlineVariant),
              ),
              columnWidths: {
                0: const FixedColumnWidth(labelColWidth),
                for (int i = 0; i < selectedSchemes.length; i++)
                  i + 1: const FixedColumnWidth(schemeColWidth),
              },
              children: [
                // 1. Scheme Name
                buildRow(
                  label: 'Scheme Name',
                  isHeader: true,
                  cells: selectedSchemes.map((s) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.category,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),

                // 2. Eligibility
                buildRow(
                  label: 'Eligibility',
                  cells: selectedSchemes.map((s) {
                    final res = evalMap[s.id]!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _statusBg(res.status),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            res.status.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _statusFg(res.status),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(s.eligibility, style: theme.textTheme.bodySmall),
                      ],
                    );
                  }).toList(),
                ),

                // 3. Benefits
                buildRow(
                  label: 'Benefits',
                  alternate: true,
                  cells: selectedSchemes.map((s) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: s.benefits
                          .map(
                            (b) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('• $b', style: theme.textTheme.bodySmall),
                            ),
                          )
                          .toList(),
                    );
                  }).toList(),
                ),

                // 4. Financial Assistance
                buildRow(
                  label: 'Financial Assistance',
                  cells: selectedSchemes.map((s) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.benefitLabel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Processing: ${s.processingTime}',
                            style: theme.textTheme.bodySmall),
                      ],
                    );
                  }).toList(),
                ),

                // 5. Documents
                buildRow(
                  label: 'Documents',
                  alternate: true,
                  cells: selectedSchemes.map((s) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${s.documents.length} required',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        ...s.documents.map(
                          (d) => Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text('• $d', style: theme.textTheme.bodySmall),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),

                // 6. Application Procedure
                buildRow(
                  label: 'Application Procedure',
                  cells: selectedSchemes.map((s) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mode: ${s.applicationMode}',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        ...s.nextSteps.asMap().entries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('${e.key + 1}. ${e.value}',
                                    style: theme.textTheme.bodySmall),
                              ),
                            ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (onBrowseSchemes != null && selectedSchemes.length < 3)
          OutlinedButton.icon(
            onPressed: onBrowseSchemes,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(selectedSchemes.length < 2
                ? 'Add Another Scheme'
                : 'Change / Add 3rd Scheme'),
          ),
      ],
    );
  }
}
