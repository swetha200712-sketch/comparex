/// Core data models for CompareX government scheme comparison.
class GovernmentScheme {
  const GovernmentScheme({
    required this.id,
    required this.name,
    required this.shortName,
    required this.category,
    required this.ministry,
    required this.tagline,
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
    this.age = 28,
    this.annualIncome = 240000,
    this.gender = 'Female',
    this.occupation = 'Any',
    this.location = 'Urban',
    this.familySize = 4,
  });

  final int age;
  final double annualIncome;
  final String gender;
  final String occupation;
  final String location;
  final int familySize;
}
