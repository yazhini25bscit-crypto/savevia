import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/utils/scheme_search_engine.dart';
import 'package:savevia/data/models/gov_service.dart';
import 'package:savevia/data/repositories/gov_service_repository.dart';

void main() {
  const all = GovServiceRepository.services;

  group('SchemeSearchEngine', () {
    test('matches by scheme name in English and Tamil', () {
      final en = SchemeSearchEngine.search(services: all, query: 'Patta');
      expect(en.map((s) => s.id), contains('srv_patta_chitta'));

      final ta = SchemeSearchEngine.search(services: all, query: 'பட்டா');
      expect(ta.map((s) => s.id), contains('srv_patta_chitta'));
    });

    test('matches by category name in English and Tamil', () {
      final transport = SchemeSearchEngine.search(
        services: all,
        query: 'Transport',
      );
      expect(transport.map((s) => s.id), contains('srv_driving_license'));

      final welfareTa = SchemeSearchEngine.search(
        services: all,
        query: 'நலத்திட்டங்கள்',
      );
      expect(welfareTa.length, greaterThanOrEqualTo(2));
    });

    test('matches by department name', () {
      final civilSupplies = SchemeSearchEngine.search(
        services: all,
        query: 'Civil Supplies',
      );
      expect(civilSupplies.single.id, 'srv_smart_ration');

      final municipal = SchemeSearchEngine.search(
        services: all,
        query: 'Municipal',
      );
      expect(municipal.single.id, 'srv_birth_death');
    });

    test('matches by bilingual keywords and multi-token queries', () {
      final parivahan = SchemeSearchEngine.search(
        services: all,
        query: 'parivahan',
      );
      expect(parivahan.single.id, 'srv_driving_license');

      final fmb = SchemeSearchEngine.search(services: all, query: 'fmb land');
      expect(fmb.single.id, 'srv_patta_chitta');

      final tamilKeyword = SchemeSearchEngine.search(
        services: all,
        query: 'ஓய்வூதியம்',
      );
      expect(
        tamilKeyword.map((s) => s.id),
        containsAll(['srv_welfare_pension', 'srv_senior_citizen']),
      );
    });

    test('combines category filter with query and handles no matches', () {
      final filtered = SchemeSearchEngine.search(
        services: all,
        query: 'aadhaar',
        category: ServiceCategory.welfare,
      );
      expect(filtered.map((s) => s.id), contains('srv_smart_ration'));
      expect(filtered.map((s) => s.id), isNot(contains('srv_driving_license')));

      final empty = SchemeSearchEngine.search(
        services: all,
        query: 'nonexistent_xyz_scheme',
      );
      expect(empty, isEmpty);
    });

    test('includes education, agriculture, healthcare, women, employment, housing, and senior citizen categories', () {
      const requiredCategories = [
        ServiceCategory.education,
        ServiceCategory.agriculture,
        ServiceCategory.healthcare,
        ServiceCategory.women,
        ServiceCategory.employment,
        ServiceCategory.housing,
        ServiceCategory.seniorCitizen,
      ];
      for (final category in requiredCategories) {
        final results = SchemeSearchEngine.search(
          services: all,
          query: '',
          category: category,
        );
        expect(results, isNotEmpty, reason: 'Missing scheme for $category');
      }
    });
  });
}
