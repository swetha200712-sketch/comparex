import 'package:flutter/material.dart';
import '../models/scheme.dart';
import '../services/local_storage_service.dart';

/// Detailed information page for a single government scheme.
/// Displays name, purpose, benefits, eligibility, required documents,
/// and application procedure, with Back and Compare buttons.
class SchemeDetailsScreen extends StatefulWidget {
  const SchemeDetailsScreen({
    super.key,
    required this.scheme,
    required this.isInitiallyComparing,
    required this.onToggleCompare,
  });

  final GovernmentScheme scheme;
  final bool isInitiallyComparing;
  final bool Function() onToggleCompare;

  @override
  State<SchemeDetailsScreen> createState() => _SchemeDetailsScreenState();
}

class _SchemeDetailsScreenState extends State<SchemeDetailsScreen> {
  late bool _isComparing;
  Set<String> _checkedDocs = <String>{};

  @override
  void initState() {
    super.initState();
    _isComparing = widget.isInitiallyComparing;
    _loadCheckedDocs();
  }

  Future<void> _loadCheckedDocs() async {
    final loaded = await LocalStorageService.loadCheckedDocs(widget.scheme.id);
    if (!mounted) return;
    setState(() => _checkedDocs = loaded);
  }

  void _toggleDoc(String doc, bool checked) {
    setState(() {
      if (checked) {
        _checkedDocs.add(doc);
      } else {
        _checkedDocs.remove(doc);
      }
    });
    LocalStorageService.saveCheckedDocs(widget.scheme.id, _checkedDocs);
  }

  void _handleCompareTap() {
    final prev = _isComparing;
    final next = widget.onToggleCompare();
    setState(() => _isComparing = next);
    String message;
    if (next == prev && !next) {
      message = 'You can compare up to 3 schemes at a time.';
    } else if (next) {
      message = '${widget.scheme.shortName} added to Compare.';
    } else {
      message = '${widget.scheme.shortName} removed from Compare.';
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scheme;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(s.shortName),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // Header Card: Name, Category, Ministry, Key Highlight
          Card(
            color: colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(
                        label: Text(s.category),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: colorScheme.surface,
                        side: BorderSide.none,
                      ),
                      const Spacer(),
                      Text(
                        'Sample Data',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    s.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.ministry,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.benefitLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Purpose
          _DetailSection(
            icon: Icons.flag_outlined,
            title: 'Purpose',
            child: Text(s.purpose, style: theme.textTheme.bodyMedium),
          ),
          const SizedBox(height: 12),

          // Benefits
          _DetailSection(
            icon: Icons.star_outline_rounded,
            title: 'Benefits',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: s.benefits
                  .map(
                    (b) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_outline_rounded,
                              size: 18, color: colorScheme.primary),
                          const SizedBox(width: 8),
                          Expanded(child: Text(b, style: theme.textTheme.bodyMedium)),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Eligibility
          _DetailSection(
            icon: Icons.verified_user_outlined,
            title: 'Eligibility',
            child: Text(s.eligibility, style: theme.textTheme.bodyMedium),
          ),
          const SizedBox(height: 12),

          // Required Documents Checklist (interactive, persisted locally)
          _DetailSection(
            icon: Icons.checklist_rounded,
            title: 'Required Documents Checklist',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Builder(builder: (context) {
                  final total = s.documents.length;
                  final done =
                      s.documents.where((d) => _checkedDocs.contains(d)).length;
                  final progress = total == 0 ? 0.0 : done / total;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$done of $total completed',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${(progress * 100).round()}%',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                }),
                ...s.documents.map((doc) {
                  final isChecked = _checkedDocs.contains(doc);
                  return CheckboxListTile(
                    value: isChecked,
                    onChanged: (val) => _toggleDoc(doc, val ?? false),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      doc,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        decoration:
                            isChecked ? TextDecoration.lineThrough : null,
                        color: isChecked
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Application Guidance / Next Steps
          _DetailSection(
            icon: Icons.rocket_launch_outlined,
            title: 'Next Steps & Application Guidance',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Verified Official Source Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: s.officialUrl.contains('.gov.in')
                        ? const Color(0xFFD7F5E3)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        s.officialUrl.contains('.gov.in')
                            ? Icons.verified_rounded
                            : Icons.info_outline_rounded,
                        size: 16,
                        color: s.officialUrl.contains('.gov.in')
                            ? const Color(0xFF14532D)
                            : const Color(0xFF92400E),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          s.officialUrl.contains('.gov.in')
                              ? 'Verified Official Government Source (.gov.in)'
                              : 'Official Agency Portal (verify before applying)',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: s.officialUrl.contains('.gov.in')
                                ? const Color(0xFF14532D)
                                : const Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Where to Apply
                Text(
                  'Where to Apply',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '• Channel: ${s.applicationMode}\n'
                  '• Typical Processing Time: ${s.processingTime}\n'
                  '• Helpline: ${s.helpline}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),

                // How to Apply
                Text(
                  'How to Apply',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...s.nextSteps.asMap().entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 11,
                              backgroundColor: colorScheme.primaryContainer,
                              child: Text(
                                '${entry.key + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(entry.value, style: theme.textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                    ),
                const SizedBox(height: 8),

                // Official Application Link
                Text(
                  'Official Application Link',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  s.officialUrl,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
                const SizedBox(height: 12),

                // Important Instructions
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Important Instructions',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '• Confirm names and dates match across Aadhaar and bank records.\n'
                        '• Keep copies of your acknowledgement/application ID.\n'
                        '• Always submit applications directly on official portals — do not pay unauthorized agents.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _handleCompareTap,
                  icon: Icon(
                    _isComparing ? Icons.check_rounded : Icons.compare_arrows_rounded,
                    size: 18,
                  ),
                  label: Text(_isComparing ? 'Added to Compare' : 'Compare'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}
