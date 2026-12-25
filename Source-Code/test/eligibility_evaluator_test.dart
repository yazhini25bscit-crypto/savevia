import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/utils/eligibility_evaluator.dart';
import 'package:savevia/data/repositories/gov_service_repository.dart';

void main() {
  const services = GovServiceRepository.services;

  group('EligibilityEvaluator', () {
    test('matches senior citizen schemes for 65yo TN resident', () {
      const profile = EligibilityProfile(
        age: 65,
        annualIncome: 90000,
        occupation: CitizenOccupation.seniorRetired,
        state: IndianStates.tamilNadu,
      );

      final results = EligibilityEvaluator.evaluate(profile, services);
      final eligibleIds =
          results.where((r) => r.isEligible).map((r) => r.service.id).toSet();

      expect(eligibleIds, contains('srv_senior_citizen'));
      expect(eligibleIds, contains('srv_healthcare_cmchis'));
      expect(eligibleIds, isNot(contains('srv_employment_skill')));
    });

    test('matches student scholarship and youth skill programs for 20yo TN student', () {
      const profile = EligibilityProfile(
        age: 20,
        annualIncome: 100000,
        occupation: CitizenOccupation.student,
        state: IndianStates.tamilNadu,
      );

      final results = EligibilityEvaluator.evaluate(profile, services);
      final eligibleIds =
          results.where((r) => r.isEligible).map((r) => r.service.id).toSet();

      expect(eligibleIds, contains('srv_education_scholarship'));
      expect(eligibleIds, contains('srv_employment_skill'));
      expect(eligibleIds, isNot(contains('srv_senior_citizen')));
    });

    test('restricts TN-only schemes for other states while keeping All-India schemes', () {
      const profile = EligibilityProfile(
        age: 40,
        annualIncome: 110000,
        occupation: CitizenOccupation.farmer,
        state: 'Karnataka',
      );

      final results = EligibilityEvaluator.evaluate(profile, services);
      final eligibleIds =
          results.where((r) => r.isEligible).map((r) => r.service.id).toSet();

      expect(eligibleIds, contains('srv_agri_kisan'));
      expect(eligibleIds, contains('srv_driving_license'));
      expect(eligibleIds, isNot(contains('srv_women_magalir')));
    });

    test('enforces annual income ceiling on welfare and healthcare schemes', () {
      const profile = EligibilityProfile(
        age: 35,
        annualIncome: 800000,
        occupation: CitizenOccupation.employed,
        state: IndianStates.tamilNadu,
      );

      final results = EligibilityEvaluator.evaluate(profile, services);
      final eligibleIds =
          results.where((r) => r.isEligible).map((r) => r.service.id).toSet();

      expect(eligibleIds, isNot(contains('srv_healthcare_cmchis')));
      expect(eligibleIds, isNot(contains('srv_welfare_pension')));
      expect(eligibleIds, contains('srv_patta_chitta'));
    });
  });
}
