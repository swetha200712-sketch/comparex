import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/scheme.dart';

/// Citizen profile & eligibility preferences screen.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.savedCount,
    required this.compareCount,
  });

  final CitizenProfile profile;
  final int savedCount;
  final int compareCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person_rounded,
                    size: 30,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Citizen Profile', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${profile.location} • ${profile.occupation}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.cake_outlined),
                title: const Text('Age'),
                trailing: Text('${profile.age} yrs'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.currency_rupee_rounded),
                title: const Text('Annual Household Income'),
                trailing: Text('₹${profile.annualIncome.toStringAsFixed(0)}'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.group_outlined),
                title: const Text('Family Size'),
                trailing: Text('${profile.familySize} members'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('Location Type'),
                trailing: Text(profile.location),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.bookmark_rounded),
                title: const Text('Saved Schemes'),
                trailing: Text('$savedCount'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.compare_arrows_rounded),
                title: const Text('Schemes in Comparison'),
                trailing: Text('$compareCount / 3'),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('App Version'),
                trailing: Text(AppConstants.appVersion),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
