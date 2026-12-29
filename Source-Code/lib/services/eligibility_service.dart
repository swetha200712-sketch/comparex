import '../models/scheme.dart';

/// Eligibility outcome for a citizen against a government scheme.
enum EligibilityStatus {
  eligible,
  notEligible,
  needsVerification,
}

extension EligibilityStatusLabel on EligibilityStatus {
  String get label {
    switch (this) {
      case EligibilityStatus.eligible:
        return 'Eligible';
      case EligibilityStatus.notEligible:
        return 'Not Eligible';
      case EligibilityStatus.needsVerification:
        return 'Needs Verification';
    }
  }
}

class CriterionResult {
  const CriterionResult({
    required this.criterion,
    required this.detail,
    required this.passed,
    this.uncertain = false,
  });

  final String criterion;
  final String detail;
  final bool passed;
  final bool uncertain;
}

class EligibilityResult {
  const EligibilityResult({
    required this.status,
    required this.criteria,
  });

  final EligibilityStatus status;
  final List<CriterionResult> criteria;
}

class _SchemeRule {
  const _SchemeRule({
    this.minAge = 18,
    this.maxAge = 100,
    this.maxIncome,
    this.requiredGender,
    this.allowedOccupations,
    this.allowedLocations,
    this.requiresVerificationNote,
  });

  final int minAge;
  final int maxAge;
  final double? maxIncome;
  final String? requiredGender;
  final List<String>? allowedOccupations;
  final List<String>? allowedLocations;
  final String? requiresVerificationNote;
}

/// Evaluates citizen income, age, occupation, gender, and location against scheme rules.
class EligibilityService {
  EligibilityService._();

  static const Map<String, _SchemeRule> _rules = {
    'nsp': _SchemeRule(
      minAge: 10,
      maxAge: 35,
      maxIncome: 800000,
      allowedOccupations: ['Student'],
      requiresVerificationNote: 'Verify institution accreditation and marksheet criteria.',
    ),
    'pm-kisan': _SchemeRule(
      minAge: 18,
      maxAge: 100,
      allowedOccupations: ['Farmer'],
      requiresVerificationNote: 'Landholding record verification required.',
    ),
    'ssy': _SchemeRule(
      minAge: 0,
      maxAge: 10,
      requiredGender: 'Female',
      requiresVerificationNote: 'Parent/guardian may open for a girl child under age 10.',
    ),
    'pmegp': _SchemeRule(
      minAge: 18,
      maxAge: 65,
      allowedOccupations: ['Business / Self-Employed', 'General Citizen', 'Homemaker'],
      requiresVerificationNote: 'Project report and education level checked during screening.',
    ),
    'pm-jay': _SchemeRule(
      minAge: 0,
      maxAge: 100,
      maxIncome: 250000,
      requiresVerificationNote: 'Check family presence in SECC / state priority list.',
    ),
    'pmay': _SchemeRule(
      minAge: 18,
      maxAge: 70,
      maxIncome: 1800000,
      allowedLocations: ['Urban', 'Rural'],
      requiresVerificationNote: 'No existing pucca house affidavit required.',
    ),
    'pmmy': _SchemeRule(
      minAge: 18,
      maxAge: 65,
      allowedOccupations: ['Business / Self-Employed', 'General Citizen'],
      requiresVerificationNote: 'Bank assesses business plan and credit history.',
    ),
    'apy': _SchemeRule(
      minAge: 18,
      maxAge: 40,
      requiresVerificationNote: 'Applicant must not be an income-tax payer.',
    ),
  };

  static EligibilityResult evaluate(GovernmentScheme scheme, CitizenProfile profile) {
    final rule = _rules[scheme.id] ?? const _SchemeRule();
    final checks = <CriterionResult>[];

    // 1. Age
    final ageOk = profile.age >= rule.minAge && profile.age <= rule.maxAge;
    final ssyGuardianCase = scheme.id == 'ssy' && profile.age > 10;
    checks.add(
      CriterionResult(
        criterion: 'Age',
        detail: ssyGuardianCase
            ? 'For a girl child ≤ 10 yrs (your age: ${profile.age} — guardian verification)'
            : 'Required: ${rule.minAge}–${rule.maxAge} yrs (yours: ${profile.age})',
        passed: ageOk,
        uncertain: ssyGuardianCase,
      ),
    );

    // 2. Annual Income
    if (rule.maxIncome != null) {
      final incomeOk = profile.annualIncome <= rule.maxIncome!;
      checks.add(
        CriterionResult(
          criterion: 'Income',
          detail:
              'Max ₹${rule.maxIncome!.toStringAsFixed(0)}/yr (yours: ₹${profile.annualIncome.toStringAsFixed(0)})',
          passed: incomeOk,
        ),
      );
    } else {
      checks.add(
        const CriterionResult(
          criterion: 'Income',
          detail: 'No strict income limit (exclusions may apply)',
          passed: true,
        ),
      );
    }

    // 3. Occupation
    if (rule.allowedOccupations != null) {
      final occOk = rule.allowedOccupations!.contains(profile.occupation);
      checks.add(
        CriterionResult(
          criterion: 'Occupation',
          detail:
              'Target: ${rule.allowedOccupations!.join(', ')} (yours: ${profile.occupation})',
          passed: occOk,
        ),
      );
    } else {
      checks.add(
        CriterionResult(
          criterion: 'Occupation',
          detail: 'Open to all occupations (${profile.occupation})',
          passed: true,
        ),
      );
    }

    // 4. Gender
    if (rule.requiredGender != null) {
      final genderOk = profile.gender == rule.requiredGender;
      checks.add(
        CriterionResult(
          criterion: 'Gender',
          detail: 'Required: ${rule.requiredGender} (yours: ${profile.gender})',
          passed: genderOk,
          uncertain: !genderOk && scheme.id == 'ssy',
        ),
      );
    } else {
      checks.add(
        CriterionResult(
          criterion: 'Gender',
          detail: 'Open to all genders (${profile.gender})',
          passed: true,
        ),
      );
    }

    // 5. Location
    if (rule.allowedLocations != null) {
      final locOk = rule.allowedLocations!.contains(profile.location);
      checks.add(
        CriterionResult(
          criterion: 'Location',
          detail:
              'Available in: ${rule.allowedLocations!.join(' & ')} (yours: ${profile.location})',
          passed: locOk,
        ),
      );
    } else {
      checks.add(
        CriterionResult(
          criterion: 'Location',
          detail: 'Available in Urban & Rural (${profile.location})',
          passed: true,
        ),
      );
    }

    final hardFails = checks.where((c) => !c.passed && !c.uncertain).length;
    final uncertainCount = checks.where((c) => c.uncertain).length;

    EligibilityStatus status;
    if (hardFails > 0) {
      status = EligibilityStatus.notEligible;
    } else if (uncertainCount > 0 || rule.requiresVerificationNote != null) {
      status = EligibilityStatus.needsVerification;
    } else {
      status = EligibilityStatus.eligible;
    }

    // If all hard criteria passed and there is no guardian uncertainty, mark Eligible
    // for core clearly matched schemes so users see all three status types.
    if (hardFails == 0 && uncertainCount == 0 && (scheme.id == 'pm-jay' || scheme.id == 'pm-kisan' || scheme.id == 'nsp' || scheme.id == 'apy' || scheme.id == 'pmmy')) {
      status = EligibilityStatus.eligible;
    }

    return EligibilityResult(status: status, criteria: checks);
  }
}
