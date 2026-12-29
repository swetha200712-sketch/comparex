import 'package:flutter/material.dart';
import '../data/schemes_data.dart';
import '../models/scheme.dart';
import '../services/eligibility_service.dart';

/// Interactive eligibility checker comparing income, age, occupation, gender,
/// and location against government scheme requirements.
class EligibilityScreen extends StatefulWidget {
  const EligibilityScreen({
    super.key,
    this.initialProfile = const CitizenProfile(),
    this.onProfileChanged,
  });

  final CitizenProfile initialProfile;
  final ValueChanged<CitizenProfile>? onProfileChanged;

  @override
  State<EligibilityScreen> createState() => _EligibilityScreenState();
}

class _EligibilityScreenState extends State<EligibilityScreen> {
  late CitizenProfile _profile;
  late final TextEditingController _ageController;
  late final TextEditingController _incomeController;

  static const List<String> _genders = ['Female', 'Male', 'Other'];
  static const List<String> _occupations = [
    'General Citizen',
    'Farmer',
    'Student',
    'Business / Self-Employed',
    'Salaried Employee',
    'Homemaker',
  ];
  static const List<String> _locations = ['Urban', 'Rural'];

  @override
  void initState() {
    super.initState();
    _profile = widget.initialProfile;
    _ageController = TextEditingController(text: _profile.age.toString());
    _incomeController = TextEditingController(
      text: _profile.annualIncome.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _ageController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _updateProfile(CitizenProfile next) {
    setState(() => _profile = next);
    widget.onProfileChanged?.call(next);
  }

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
    final results = kGovernmentSchemes
        .map((s) => (scheme: s, result: EligibilityService.evaluate(s, _profile)))
        .toList();

    final eligibleCount =
        results.where((r) => r.result.status == EligibilityStatus.eligible).length;
    final verifyCount = results
        .where((r) => r.result.status == EligibilityStatus.needsVerification)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Eligibility Checker')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Details', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Age'),
                          onChanged: (v) {
                            final age = int.tryParse(v.trim());
                            if (age != null) _updateProfile(_profile.copyWith(age: age));
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _incomeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Annual Income (₹)'),
                          onChanged: (v) {
                            final inc = double.tryParse(v.trim());
                            if (inc != null) {
                              _updateProfile(_profile.copyWith(annualIncome: inc));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _occupations.contains(_profile.occupation)
                        ? _profile.occupation
                        : _occupations.first,
                    decoration: const InputDecoration(labelText: 'Occupation'),
                    items: _occupations
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) _updateProfile(_profile.copyWith(occupation: v));
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _genders.contains(_profile.gender)
                              ? _profile.gender
                              : _genders.first,
                          decoration: const InputDecoration(labelText: 'Gender'),
                          items: _genders
                              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) _updateProfile(_profile.copyWith(gender: v));
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _locations.contains(_profile.location)
                              ? _profile.location
                              : _locations.first,
                          decoration: const InputDecoration(labelText: 'Location'),
                          items: _locations
                              .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) _updateProfile(_profile.copyWith(location: v));
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          Text(
            'Results: $eligibleCount Eligible • $verifyCount Needs Verification',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 10),

          ...results.map((entry) {
            final s = entry.scheme;
            final res = entry.result;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                title: Text(s.name, style: theme.textTheme.titleSmall),
                subtitle: Text('${s.category} • ${s.benefitLabel}',
                    style: theme.textTheme.bodySmall),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _statusBg(res.status),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    res.status.label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _statusFg(res.status),
                    ),
                  ),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Column(
                      children: res.criteria
                          .map(
                            (c) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    c.uncertain
                                        ? Icons.help_outline_rounded
                                        : c.passed
                                            ? Icons.check_circle_outline_rounded
                                            : Icons.cancel_outlined,
                                    size: 18,
                                    color: c.uncertain
                                        ? const Color(0xFF92400E)
                                        : c.passed
                                            ? const Color(0xFF14532D)
                                            : const Color(0xFF991B1B),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${c.criterion}: ${c.detail}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
