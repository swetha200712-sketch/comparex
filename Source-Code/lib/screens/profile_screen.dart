import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/scheme.dart';

/// Simple, user-friendly editable citizen profile screen.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.savedCount,
    required this.compareCount,
    required this.onUpdateProfile,
    this.onOpenPersonalInfoForm,
  });

  final CitizenProfile profile;
  final int savedCount;
  final int compareCount;
  final ValueChanged<CitizenProfile> onUpdateProfile;
  final VoidCallback? onOpenPersonalInfoForm;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _incomeController;
  late final TextEditingController _districtController;

  late String _gender;
  late String _occupation;
  late String _stateName;

  static const List<String> _genders = ['Female', 'Male', 'Other'];
  static const List<String> _occupations = [
    'General Citizen',
    'Farmer',
    'Student',
    'Business / Self-Employed',
    'Salaried Employee',
    'Homemaker',
  ];
  static const List<String> _states = [
    'Andhra Pradesh',
    'Delhi',
    'Gujarat',
    'Karnataka',
    'Kerala',
    'Maharashtra',
    'Rajasthan',
    'Tamil Nadu',
    'Telangana',
    'Uttar Pradesh',
    'West Bengal',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.name);
    _ageController = TextEditingController(text: widget.profile.age.toString());
    _incomeController = TextEditingController(
      text: widget.profile.annualIncome.toStringAsFixed(0),
    );
    _districtController = TextEditingController(text: widget.profile.district);
    _gender = _genders.contains(widget.profile.gender)
        ? widget.profile.gender
        : _genders.first;
    _occupation = _occupations.contains(widget.profile.occupation)
        ? widget.profile.occupation
        : _occupations.first;
    _stateName = _states.contains(widget.profile.state)
        ? widget.profile.state
        : 'Tamil Nadu';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _incomeController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final updated = widget.profile.copyWith(
      name: _nameController.text.trim(),
      age: int.tryParse(_ageController.text.trim()) ?? widget.profile.age,
      gender: _gender,
      occupation: _occupation,
      annualIncome:
          double.tryParse(_incomeController.text.trim()) ?? widget.profile.annualIncome,
      state: _stateName,
      district: _districtController.text.trim(),
    );

    widget.onUpdateProfile(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayName = widget.profile.name.isEmpty ? 'Citizen Profile' : widget.profile.name;
    final subtitleParts = <String>[
      if (widget.profile.district.isNotEmpty) widget.profile.district,
      widget.profile.state,
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile Header Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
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
                      Text(displayName, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.profile.occupation} • ${subtitleParts.join(', ')}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Editable Details Form
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Personal Details', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Update your details to get more accurate scheme suggestions.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'Enter your name',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Age',
                            hintText: 'e.g. 28',
                            prefixIcon: Icon(Icons.cake_outlined),
                          ),
                          validator: (value) {
                            final age = int.tryParse((value ?? '').trim());
                            if (age == null || age < 0 || age > 120) {
                              return 'Enter valid age';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _gender,
                          decoration: const InputDecoration(
                            labelText: 'Gender',
                          ),
                          items: _genders
                              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) setState(() => _gender = value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  DropdownButtonFormField<String>(
                    value: _occupation,
                    decoration: const InputDecoration(
                      labelText: 'Occupation',
                      prefixIcon: Icon(Icons.work_outline_rounded),
                    ),
                    items: _occupations
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _occupation = value);
                    },
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _incomeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Annual Income (₹)',
                      hintText: 'e.g. 240000',
                      prefixIcon: Icon(Icons.currency_rupee_rounded),
                    ),
                    validator: (value) {
                      final income = double.tryParse((value ?? '').trim());
                      if (income == null || income < 0) {
                        return 'Enter valid income';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  DropdownButtonFormField<String>(
                    value: _stateName,
                    decoration: const InputDecoration(
                      labelText: 'State',
                      prefixIcon: Icon(Icons.map_outlined),
                    ),
                    items: _states
                        .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _stateName = value);
                    },
                  ),
                  const SizedBox(height: 14),

                  TextFormField(
                    controller: _districtController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'District',
                      hintText: 'Enter your district',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _saveProfile,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Save Profile'),
                    ),
                  ),
                  if (widget.onOpenPersonalInfoForm != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: widget.onOpenPersonalInfoForm,
                        icon: const Icon(Icons.assignment_outlined),
                        label: const Text('Open Full Validation Form'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Quick Summary Card
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.bookmark_rounded),
                title: const Text('Saved Schemes'),
                trailing: Text('${widget.savedCount}'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.compare_arrows_rounded),
                title: const Text('Schemes in Comparison'),
                trailing: Text('${widget.compareCount} / 3'),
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
