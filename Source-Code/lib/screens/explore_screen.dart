import 'package:flutter/material.dart';
import '../models/scheme.dart';
import '../widgets/scheme_card.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({
    super.key,
    required this.schemes,
    required this.compareIds,
    required this.onToggleCompare,
  });

  final List<GovernmentScheme> schemes;
  final Set<String> compareIds;
  final ValueChanged<String> onToggleCompare;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Compare Government Schemes',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Explore organized scheme details, eligibility requirements, '
                  'and next-step guidance in one place.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...schemes.map(
          (scheme) => SchemeCard(
            scheme: scheme,
            isComparing: compareIds.contains(scheme.id),
            onToggleCompare: () => onToggleCompare(scheme.id),
          ),
        ),
      ],
    );
  }
}
