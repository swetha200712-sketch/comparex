import 'package:flutter/material.dart';
import '../models/scheme.dart';
import '../services/eligibility_service.dart';
import '../services/local_storage_service.dart';

/// Mobile-friendly side-by-side comparison screen showing:
/// 1. Factual Comparison Results & Key Differences (no unsupported recommendations)
/// 2. Profile match breakdown (Eligible / Needs Verification / Not Eligible)
/// 3. Scrollable comparison table for Scheme Name, Eligibility, Benefits,
///    Financial Assistance, Documents, and Application Procedure.
class CompareScreen extends StatelessWidget {
  const CompareScreen({
    super.key,
    required this.selectedSchemes,
    this.profile = const CitizenProfile(),
    this.onRemoveScheme,
    this.onBrowseSchemes,
    this.comparisonHistory = const [],
    this.onRestoreHistory,
    this.onClearHistory,
  });

  final List<GovernmentScheme> selectedSchemes;
  final CitizenProfile profile;
  final ValueChanged<String>? onRemoveScheme;
  final VoidCallback? onBrowseSchemes;
  final List<ComparisonHistoryEntry> comparisonHistory;
  final ValueChanged<ComparisonHistoryEntry>? onRestoreHistory;
  final VoidCallback? onClearHistory;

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

    final matchingSchemes = selectedSchemes
        .where((s) => evalMap[s.id]!.status == EligibilityStatus.eligible)
        .toList();
    final verifySchemes = selectedSchemes
        .where((s) => evalMap[s.id]!.status == EligibilityStatus.needsVerification)
        .toList();
    final notEligibleSchemes = selectedSchemes
        .where((s) => evalMap[s.id]!.status == EligibilityStatus.notEligible)
        .toList();

    // Detect factual differences across selected schemes
    final benefitsDiffer =
        selectedSchemes.map((s) => s.benefitLabel).toSet().length > 1;
    final eligibilityDiffers =
        selectedSchemes.map((s) => evalMap[s.id]!.status).toSet().length > 1;
    final docsDiffer =
        selectedSchemes.map((s) => s.documents.length).toSet().length > 1 ||
            selectedSchemes.map((s) => s.documents.join('|')).toSet().length > 1;
    final procedureDiffers =
        selectedSchemes.map((s) => s.applicationMode).toSet().length > 1;

    const double labelColWidth = 128;
    const double schemeColWidth = 210;

    TableRow buildRow({
      required String label,
      required List<Widget> cells,
      bool isHeader = false,
      bool highlightDiff = false,
      bool alternate = false,
    }) {
      final bgColor = isHeader
          ? colorScheme.primaryContainer
          : highlightDiff
              ? const Color(0xFFFEF9C3).withOpacity(0.55)
              : alternate
                  ? colorScheme.primaryContainer.withOpacity(0.2)
                  : colorScheme.surface;

      return TableRow(
        decoration: BoxDecoration(color: bgColor),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isHeader ? colorScheme.primary : colorScheme.onSurface,
                  ),
                ),
                if (highlightDiff) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Differs',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ],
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
              ? 'Select 1 more scheme to view comparison results and key differences.'
              : 'Comparing ${selectedSchemes.length} selected schemes against your entered profile.',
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

        // Comparison Results & Key Differences Summary (strictly factual)
        if (selectedSchemes.length >= 2) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.fact_check_outlined,
                          size: 20, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text('Comparison Results', style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Profile match summary
                  _ResultLine(
                    color: const Color(0xFF14532D),
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Matches your details (Eligible)',
                    value: matchingSchemes.isEmpty
                        ? 'None of the selected schemes'
                        : matchingSchemes.map((s) => s.shortName).join(', '),
                  ),
                  const SizedBox(height: 6),
                  _ResultLine(
                    color: const Color(0xFF92400E),
                    icon: Icons.help_outline_rounded,
                    label: 'Needs Verification',
                    value: verifySchemes.isEmpty
                        ? 'None'
                        : verifySchemes.map((s) => s.shortName).join(', '),
                  ),
                  const SizedBox(height: 6),
                  _ResultLine(
                    color: const Color(0xFF991B1B),
                    icon: Icons.cancel_outlined,
                    label: 'Does not match entered details',
                    value: notEligibleSchemes.isEmpty
                        ? 'None'
                        : notEligibleSchemes.map((s) => s.shortName).join(', '),
                  ),

                  const Divider(height: 22),
                  Text('Key Differences', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  if (benefitsDiffer)
                    Text(
                      '• Benefits / Assistance: ${selectedSchemes.map((s) => '${s.shortName} (${s.benefitLabel})').join(' vs ')}',
                      style: theme.textTheme.bodySmall,
                    ),
                  if (eligibilityDiffers) ...[
                    const SizedBox(height: 4),
                    Text(
                      '• Eligibility Status: ${selectedSchemes.map((s) => '${s.shortName} (${evalMap[s.id]!.status.label})').join(' vs ')}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (docsDiffer) ...[
                    const SizedBox(height: 4),
                    Text(
                      '• Required Documents: ${selectedSchemes.map((s) => '${s.shortName} (${s.documents.length} docs)').join(' vs ')}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (procedureDiffers) ...[
                    const SizedBox(height: 4),
                    Text(
                      '• Application Mode: ${selectedSchemes.map((s) => '${s.shortName} (${s.applicationMode})').join(' vs ')}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Note: Results summarize factual differences based on your entered '
                      'details and sample data only. No scheme is ranked or recommended '
                      'over another — always verify official rules on .gov.in portals.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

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
                  highlightDiff: selectedSchemes.length >= 2 && eligibilityDiffers,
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
                  highlightDiff: selectedSchemes.length >= 2 && benefitsDiffer,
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
                  highlightDiff: selectedSchemes.length >= 2 && docsDiffer,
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
                  highlightDiff: selectedSchemes.length >= 2 && procedureDiffers,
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

        if (comparisonHistory.isNotEmpty) ...[
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.history_rounded,
                          size: 20, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Comparison History (Saved Locally)',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (onClearHistory != null)
                        TextButton(
                          onPressed: onClearHistory,
                          child: const Text('Clear'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...comparisonHistory.take(5).map((entry) {
                    final dt = entry.timestamp;
                    final dateLabel =
                        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} '
                        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.compare_arrows_rounded,
                          size: 18, color: colorScheme.primary),
                      title: Text(entry.schemeNames.join(' vs ')),
                      subtitle: Text(dateLabel, style: theme.textTheme.bodySmall),
                      trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                      onTap: onRestoreHistory != null
                          ? () => onRestoreHistory!(entry)
                          : null,
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({
    required this.color,
    required this.icon,
    required this.label,
    required this.value,
  });

  final Color color;
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
