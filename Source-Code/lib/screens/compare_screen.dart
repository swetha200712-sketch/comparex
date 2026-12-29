import 'package:flutter/material.dart';
import '../models/scheme.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({
    super.key,
    required this.selectedSchemes,
  });

  final List<GovernmentScheme> selectedSchemes;

  @override
  Widget build(BuildContext context) {
    if (selectedSchemes.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Select schemes from Explore to compare them side-by-side.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: selectedSchemes.length,
      itemBuilder: (context, index) {
        final s = selectedSchemes[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${s.category} • ${s.benefitLabel} • ${s.processingTime}'),
            trailing: Text('${s.documents.length} docs'),
          ),
        );
      },
    );
  }
}
