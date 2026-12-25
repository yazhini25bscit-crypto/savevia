import '../../data/models/gov_service.dart';

/// Citizen occupations supported by Savevia's eligibility checker.
enum CitizenOccupation {
  student,
  farmer,
  employed,
  selfEmployed,
  unemployed,
  homemaker,
  seniorRetired;

  String label(bool isTamil) {
    switch (this) {
      case CitizenOccupation.student:
        return isTamil ? 'மாணவர்' : 'Student';
      case CitizenOccupation.farmer:
        return isTamil ? 'விவசாயி' : 'Farmer';
      case CitizenOccupation.employed:
        return isTamil ? 'பணியாளர் (சம்பளம்)' : 'Salaried / Employed';
      case CitizenOccupation.selfEmployed:
        return isTamil ? 'சுயதொழில்' : 'Self-Employed';
      case CitizenOccupation.unemployed:
        return isTamil ? 'வேலை தேடுபவர்' : 'Job Seeker / Unemployed';
      case CitizenOccupation.homemaker:
        return isTamil ? 'இல்லத்தரசி' : 'Homemaker';
      case CitizenOccupation.seniorRetired:
        return isTamil ? 'மூத்த குடிமகன் / ஓய்வூதியர்' : 'Senior / Retired';
    }
  }
}

/// States selectable in Savevia's eligibility checker.
abstract final class IndianStates {
  static const String tamilNadu = 'Tamil Nadu';
  static const List<String> all = [
    tamilNadu,
    'Puducherry',
    'Kerala',
    'Karnataka',
    'Andhra Pradesh',
    'Other Indian State',
  ];

  static String label(String state, bool isTamil) {
    if (!isTamil) return state;
    switch (state) {
      case tamilNadu:
        return 'தமிழ்நாடு';
      case 'Puducherry':
        return 'புதுச்சேரி';
      case 'Kerala':
        return 'கேரளா';
      case 'Karnataka':
        return 'கர்நாடகா';
      case 'Andhra Pradesh':
        return 'ஆந்திரப் பிரதேசம்';
      default:
        return 'பிற இந்திய மாநிலம்';
    }
  }
}

/// Citizen profile input for checking scheme eligibility.
class EligibilityProfile {
  const EligibilityProfile({
    required this.age,
    required this.annualIncome,
    required this.occupation,
    required this.state,
  });

  final int age;
  final int annualIncome;
  final CitizenOccupation occupation;
  final String state;
}

/// Result of evaluating a single government scheme against a citizen profile.
class EligibilityResult {
  const EligibilityResult({
    required this.service,
    required this.isEligible,
    required this.reasonEn,
    required this.reasonTa,
  });

  final GovService service;
  final bool isEligible;
  final String reasonEn;
  final String reasonTa;

  String reason(bool isTamil) => isTamil ? reasonTa : reasonEn;
}

class _SchemeRule {
  const _SchemeRule({
    this.minAge = 0,
    this.maxAge = 120,
    this.maxIncome,
    this.allowedOccupations,
    this.tamilNaduOnly = true,
  });

  final int minAge;
  final int maxAge;
  final int? maxIncome;
  final Set<CitizenOccupation>? allowedOccupations;
  final bool tamilNaduOnly;
}

/// Evaluates all government schemes against age, annual income, occupation, and state.
abstract final class EligibilityEvaluator {
  static const Map<String, _SchemeRule> _rules = {
    'srv_community_cert': _SchemeRule(),
    'srv_patta_chitta': _SchemeRule(minAge: 18),
    'srv_smart_ration': _SchemeRule(minAge: 18),
    'srv_welfare_pension': _SchemeRule(minAge: 18, maxIncome: 120000),
    'srv_birth_death': _SchemeRule(tamilNaduOnly: false),
    'srv_driving_license': _SchemeRule(minAge: 18, tamilNaduOnly: false),
    'srv_education_scholarship': _SchemeRule(
      minAge: 17,
      maxAge: 28,
      maxIncome: 250000,
      allowedOccupations: {CitizenOccupation.student},
    ),
    'srv_agri_kisan': _SchemeRule(
      minAge: 18,
      maxIncome: 400000,
      allowedOccupations: {CitizenOccupation.farmer},
      tamilNaduOnly: false,
    ),
    'srv_healthcare_cmchis': _SchemeRule(maxIncome: 120000),
    'srv_women_magalir': _SchemeRule(
      minAge: 21,
      maxIncome: 250000,
      allowedOccupations: {
        CitizenOccupation.homemaker,
        CitizenOccupation.selfEmployed,
        CitizenOccupation.unemployed,
        CitizenOccupation.employed,
        CitizenOccupation.farmer,
      },
    ),
    'srv_employment_skill': _SchemeRule(
      minAge: 18,
      maxAge: 35,
      allowedOccupations: {
        CitizenOccupation.student,
        CitizenOccupation.unemployed,
        CitizenOccupation.selfEmployed,
      },
    ),
    'srv_housing_pmay': _SchemeRule(minAge: 18, maxIncome: 300000),
    'srv_senior_citizen': _SchemeRule(minAge: 60),
  };

  static List<EligibilityResult> evaluate(
    EligibilityProfile profile,
    List<GovService> services,
  ) {
    final results = services
        .map((service) => _evaluateSingle(profile, service))
        .toList();

    results.sort((a, b) {
      if (a.isEligible == b.isEligible) return 0;
      return a.isEligible ? -1 : 1;
    });
    return results;
  }

  static EligibilityResult _evaluateSingle(
    EligibilityProfile profile,
    GovService service,
  ) {
    final rule = _rules[service.id] ?? const _SchemeRule();

    if (rule.tamilNaduOnly && profile.state != IndianStates.tamilNadu) {
      return EligibilityResult(
        service: service,
        isEligible: false,
        reasonEn: 'Restricted to Tamil Nadu residents',
        reasonTa: 'தமிழ்நாடு குடியிருப்பாளர்களுக்கு மட்டும்',
      );
    }

    if (profile.age < rule.minAge || profile.age > rule.maxAge) {
      final rangeEn = rule.maxAge < 120
          ? '${rule.minAge}–${rule.maxAge} yrs'
          : '${rule.minAge}+ yrs';
      final rangeTa = rule.maxAge < 120
          ? '${rule.minAge}–${rule.maxAge} வயது'
          : '${rule.minAge}+ வயது';
      return EligibilityResult(
        service: service,
        isEligible: false,
        reasonEn: 'Requires age $rangeEn (entered: ${profile.age})',
        reasonTa: '$rangeTa தேவை (உள்ளீடு: ${profile.age})',
      );
    }

    if (rule.maxIncome != null && profile.annualIncome > rule.maxIncome!) {
      return EligibilityResult(
        service: service,
        isEligible: false,
        reasonEn: 'Income cap is ₹${rule.maxIncome} per year',
        reasonTa: 'ஆண்டு வருமான வரம்பு ₹${rule.maxIncome}',
      );
    }

    if (rule.allowedOccupations != null &&
        !rule.allowedOccupations!.contains(profile.occupation)) {
      return EligibilityResult(
        service: service,
        isEligible: false,
        reasonEn: 'Targeted for specific occupation groups',
        reasonTa: 'குறிப்பிட்ட தொழில் பிரிவினருக்கான திட்டம்',
      );
    }

    final scopeEn = rule.tamilNaduOnly ? 'Tamil Nadu scheme' : 'All-India scheme';
    final scopeTa = rule.tamilNaduOnly ? 'தமிழ்நாடு திட்டம்' : 'அகில இந்திய திட்டம்';
    return EligibilityResult(
      service: service,
      isEligible: true,
      reasonEn: 'Matches your age, income, occupation & $scopeEn',
      reasonTa: 'வயது, வருமானம், தொழில் & $scopeTa பொருந்துகிறது',
    );
  }
}
