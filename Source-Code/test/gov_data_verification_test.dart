import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/data/repositories/gov_service_repository.dart';

void main() {
  group('Official Government Scheme Data Integrity', () {
    test('all schemes include official HTTPS links, verification date, eligibility, benefits, docs, and steps', () {
      for (final scheme in GovServiceRepository.services) {
        expect(scheme.titleEn, isNotEmpty);
        expect(scheme.titleTa, isNotEmpty);
        expect(scheme.eligibilityEn, isNotEmpty);
        expect(scheme.eligibilityTa, isNotEmpty);
        expect(scheme.benefitsEn, isNotEmpty);
        expect(scheme.benefitsTa, isNotEmpty);
        expect(scheme.documentsEn, isNotEmpty);
        expect(scheme.documentsTa, isNotEmpty);
        expect(scheme.stepsEn, isNotEmpty);
        expect(scheme.stepsTa, isNotEmpty);
        expect(scheme.officialUrl, startsWith('https://'));
        expect(
          scheme.officialUrl.contains('.gov.in') ||
              scheme.officialUrl.contains('cmchistn.com'),
          isTrue,
          reason: 'Expected official portal domain for ${scheme.id}',
        );
        expect(scheme.verifiedDateEn, '24 Dec 2026');
        expect(scheme.verifiedDateTa, '24 டிச 2026');
      }
    });
  });
}
