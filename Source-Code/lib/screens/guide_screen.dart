import 'package:flutter/material.dart';
import '../models/scheme.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key, required this.schemes});

  final List<GovernmentScheme> schemes;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: schemes.length,
      itemBuilder: (context, index) {
        final s = schemes[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Mode: ${s.applicationMode} • Helpline: ${s.helpline}'),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Next Steps:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    ...s.nextSteps.map((step) => Text('• $step')),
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
