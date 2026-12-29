import 'package:flutter/material.dart';
import '../models/scheme.dart';

/// Application guidance & next steps list for every government scheme.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, required this.schemes});

  final List<GovernmentScheme> schemes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: schemes.length,
      itemBuilder: (context, index) {
        final s = schemes[index];
        final isGov = s.officialUrl.contains('.gov.in');
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Where: ${s.applicationMode} • Helpline: ${s.helpline}'),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isGov ? Icons.verified_rounded : Icons.info_outline_rounded,
                          size: 16,
                          color: isGov ? const Color(0xFF14532D) : const Color(0xFF92400E),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isGov
                              ? 'Verified Official Source (.gov.in)'
                              : 'Official Agency Portal',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isGov ? const Color(0xFF14532D) : const Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text('How to Apply:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    ...s.nextSteps.asMap().entries.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text('${e.key + 1}. ${e.value}'),
                          ),
                        ),
                    const SizedBox(height: 8),
                    const Text('Official Link:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SelectableText(
                      s.officialUrl,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Important: Keep acknowledgement receipts safe and apply only via official portals.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
