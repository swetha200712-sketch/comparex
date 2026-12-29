import 'package:flutter/material.dart';
import '../models/scheme.dart';

/// Dedicated form collecting mandatory details required for government scheme comparison.
/// Uses text fields, dropdowns, and clear inline validation messages.
class PersonalInfoFormScreen extends StatefulWidget {
  const PersonalInfoFormScreen({
    super.key,
    required this.initialProfile,
    required this.onSave,
  });

  final CitizenProfile initialProfile;
  final ValueChanged<CitizenProfile> onSave;

  @override
  State<PersonalInfoFormScreen> createState() => _PersonalInfoFormScreenState();
}

class _PersonalInfoFormScreenState extends State<PersonalInfoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _incomeController;
  late final TextEditingController _familySizeController;
  late final TextEditingController _districtController;

  String? _gender;
  String? _occupation;
  String? _locationType;
  String? _stateName;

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
    final p = widget.initialProfile;
    _nameController = TextEditingController(text: p.name);
    _ageController = TextEditingController(text: p.age > 0 ? p.age.toString() : '');
    _incomeController = TextEditingController(
      text: p.annualIncome >= 0 ? p.annualIncome.toStringAsFixed(0) : '',
    );
    _familySizeController = TextEditingController(text: p.familySize.toString());
    _districtController = TextEditingController(text: p.district);
    _gender = _genders.contains(p.gender) ? p.gender : null;
    _occupation = _occupations.contains(p.occupation) ? p.occupation : null;
    _locationType = _locations.contains(p.location) ? p.location : null;
    _stateName = _states.contains(p.state) ? p.state : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _incomeController.dispose();
    _familySizeController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  void _submit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in all required fields marked with *.'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final updated = widget.initialProfile.copyWith(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _gender!,
      occupation: _occupation!,
      annualIncome: double.parse(_incomeController.text.trim()),
      familySize: int.parse(_familySizeController.text.trim()),
      location: _locationType!,
      state: _stateName!,
      district: _districtController.text.trim(),
    );

    widget.onSave(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Personal information saved for scheme comparison.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Information'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Enter your mandatory details (*) so CompareX can check '
                        'eligibility and compare benefits accurately.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Required Details', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        hintText: 'Enter your full name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        final text = (value ?? '').trim();
                        if (text.isEmpty) return 'Full name is required.';
                        if (text.length < 2) return 'Enter at least 2 characters.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _ageController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Age *',
                              hintText: 'e.g. 28',
                              prefixIcon: Icon(Icons.cake_outlined),
                            ),
                            validator: (value) {
                              final text = (value ?? '').trim();
                              if (text.isEmpty) return 'Age is required.';
                              final age = int.tryParse(text);
                              if (age == null || age < 1 || age > 120) {
                                return 'Enter age (1–120).';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _familySizeController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Family Size *',
                              hintText: 'e.g. 4',
                              prefixIcon: Icon(Icons.group_outlined),
                            ),
                            validator: (value) {
                              final text = (value ?? '').trim();
                              if (text.isEmpty) return 'Family size is required.';
                              final size = int.tryParse(text);
                              if (size == null || size < 1 || size > 20) {
                                return 'Enter 1–20 members.';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(
                        labelText: 'Gender *',
                        prefixIcon: Icon(Icons.wc_rounded),
                      ),
                      hint: const Text('Select gender'),
                      items: _genders
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (value) => setState(() => _gender = value),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please select gender.' : null,
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      value: _occupation,
                      decoration: const InputDecoration(
                        labelText: 'Occupation *',
                        prefixIcon: Icon(Icons.work_outline_rounded),
                      ),
                      hint: const Text('Select occupation'),
                      items: _occupations
                          .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                          .toList(),
                      onChanged: (value) => setState(() => _occupation = value),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please select occupation.'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _incomeController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Annual Household Income (₹) *',
                        hintText: 'e.g. 240000',
                        prefixIcon: Icon(Icons.currency_rupee_rounded),
                      ),
                      validator: (value) {
                        final text = (value ?? '').trim();
                        if (text.isEmpty) return 'Annual income is required.';
                        final income = double.tryParse(text);
                        if (income == null || income < 0) {
                          return 'Enter a valid non-negative amount.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      value: _locationType,
                      decoration: const InputDecoration(
                        labelText: 'Area Type *',
                        prefixIcon: Icon(Icons.home_work_outlined),
                      ),
                      hint: const Text('Select Urban or Rural'),
                      items: _locations
                          .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                          .toList(),
                      onChanged: (value) => setState(() => _locationType = value),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please select Urban or Rural.'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      value: _stateName,
                      decoration: const InputDecoration(
                        labelText: 'State *',
                        prefixIcon: Icon(Icons.map_outlined),
                      ),
                      hint: const Text('Select state'),
                      items: _states
                          .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                          .toList(),
                      onChanged: (value) => setState(() => _stateName = value),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Please select your state.' : null,
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _districtController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'District *',
                        hintText: 'Enter your district name',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      validator: (value) {
                        final text = (value ?? '').trim();
                        if (text.isEmpty) return 'District is required.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Save & Continue'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
