import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/scheme.dart';

/// User profile screen with dedicated Edit Mode, Save Changes, and Cancel buttons.
/// Existing profile data is preserved untouched until valid changes are saved.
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
  bool _isEditing = false;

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
    _nameController = TextEditingController();
    _ageController = TextEditingController();
    _incomeController = TextEditingController();
    _districtController = TextEditingController();
    _syncControllersFromProfile();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing && oldWidget.profile != widget.profile) {
      _syncControllersFromProfile();
    }
  }

  void _syncControllersFromProfile() {
    _nameController.text = widget.profile.name;
    _ageController.text = widget.profile.age.toString();
    _incomeController.text = widget.profile.annualIncome.toStringAsFixed(0);
    _districtController.text = widget.profile.district;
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

  void _startEditing() {
    _syncControllersFromProfile();
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    // Discard unsaved edits and restore existing saved profile values.
    _syncControllersFromProfile();
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Changes cancelled. Existing profile preserved.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _saveChanges() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fix the errors before saving.'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final updated = widget.profile.copyWith(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _gender,
      occupation: _occupation,
      annualIncome: double.parse(_incomeController.text.trim()),
      state: _stateName,
      district: _districtController.text.trim(),
    );

    widget.onUpdateProfile(updated);
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile changes saved successfully.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final p = widget.profile;
    final displayName = p.name.isEmpty ? 'Citizen Profile' : p.name;
    final locationSummary = [
      if (p.district.isNotEmpty) p.district,
      p.state,
    ].join(', ');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Saved Profile Header Card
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
                        '${p.occupation} • $locationSummary',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (!_isEditing)
                  OutlinedButton.icon(
                    onPressed: _startEditing,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // View Mode vs Edit Mode
        if (!_isEditing)
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Full Name'),
                  subtitle: Text(
                    p.name.isEmpty ? 'Not set' : p.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cake_outlined),
                  title: const Text('Age'),
                  subtitle: Text('${p.age} yrs'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.wc_rounded),
                  title: const Text('Gender'),
                  subtitle: Text(p.gender),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.work_outline_rounded),
                  title: const Text('Occupation'),
                  subtitle: Text(p.occupation),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.currency_rupee_rounded),
                  title: const Text('Annual Income'),
                  subtitle: Text('₹${p.annualIncome.toStringAsFixed(0)}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.map_outlined),
                  title: const Text('State & District'),
                  subtitle: Text(
                    locationSummary,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.onOpenPersonalInfoForm != null) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: widget.onOpenPersonalInfoForm,
                        icon: const Icon(Icons.assignment_outlined),
                        label: const Text('Open Full Validation Form'),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Edit Profile Details', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Your existing profile stays unchanged until you tap Save Changes.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        prefixIcon: Icon(Icons.badge_outlined),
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
                              prefixIcon: Icon(Icons.cake_outlined),
                            ),
                            validator: (value) {
                              final age = int.tryParse((value ?? '').trim());
                              if (age == null || age < 1 || age > 120) {
                                return 'Enter age (1–120)';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _gender,
                            decoration: const InputDecoration(labelText: 'Gender *'),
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
                        labelText: 'Occupation *',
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
                        labelText: 'Annual Income (₹) *',
                        prefixIcon: Icon(Icons.currency_rupee_rounded),
                      ),
                      validator: (value) {
                        final income = double.tryParse((value ?? '').trim());
                        if (income == null || income < 0) {
                          return 'Enter a valid non-negative income.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      value: _stateName,
                      decoration: const InputDecoration(
                        labelText: 'State *',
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
                        labelText: 'District *',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'District is required.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _cancelEditing,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _saveChanges,
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: const Text('Save Changes'),
                          ),
                        ),
                      ],
                    ),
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
