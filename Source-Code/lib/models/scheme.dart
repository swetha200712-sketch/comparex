/// Core data models for CompareX government scheme comparison.
class GovernmentScheme {
  const GovernmentScheme({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
    required this.ministry,
    required this.tagline,
    required this.purpose,
    required this.benefits,
    required this.eligibility,
    required this.benefitLabel,
    required this.processingTime,
    required this.applicationMode,
    required this.documents,
    required this.nextSteps,
    required this.officialUrl,
    required this.helpline,
  });

  final String id;
  final String name;
  final String shortName;
  final String category;
  final String ministry;
  final String tagline;
  final String purpose;
  final List<String> benefits;
  final String eligibility;
  final String benefitLabel;
  final String processingTime;
  final String applicationMode;
  final List<String> documents;
  final List<String> nextSteps;
  final String officialUrl;
  final String helpline;
}

class CitizenProfile {
  const CitizenProfile({
    this.name = '',
    this.age = 28,
    this.gender = 'Female',
    this.occupation = 'General Citizen',
    this.annualIncome = 240000,
    this.state = 'Tamil Nadu',
    this.district = '',
    this.location = 'Urban',
    this.familySize = 4,
  });

  final String name;
  final int age;
  final String gender;
  final String occupation;
  final double annualIncome;
  final String state;
  final String district;
  final String location;
  final int familySize;

  CitizenProfile copyWith({
    String? name,
    int? age,
    String? gender,
    String? occupation,
    double? annualIncome,
    String? state,
    String? district,
    String? location,
    int? familySize,
  }) {
    return CitizenProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      occupation: occupation ?? this.occupation,
      annualIncome: annualIncome ?? this.annualIncome,
      state: state ?? this.state,
      district: district ?? this.district,
      location: location ?? this.location,
      familySize: familySize ?? this.familySize,
    );
  }
}
