import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:savevia/app.dart';
import 'package:savevia/core/localization/app_language.dart';
import 'package:savevia/core/localization/app_strings.dart';
import 'package:savevia/core/services/local_notification_service.dart';
import 'package:savevia/core/utils/eligibility_evaluator.dart';
import 'package:savevia/core/utils/form_validators.dart';
import 'package:savevia/data/database/savevia_database.dart';
import 'package:savevia/data/models/app_notification.dart';
import 'package:savevia/data/models/faq_item.dart';
import 'package:savevia/data/models/gov_service.dart';
import 'package:savevia/data/models/notification_settings.dart';
import 'package:savevia/data/repositories/gov_service_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Tamil Localization Completeness', () {
    test('all AppStrings values provide distinct non-empty English and Tamil copy', () {
      const en = AppStrings(AppLanguage.english);
      const ta = AppStrings(AppLanguage.tamil);

      final pairs = [
        (en.tagline, ta.tagline),
        (en.navHome, ta.navHome),
        (en.navServices, ta.navServices),
        (en.navSaved, ta.navSaved),
        (en.navTrack, ta.navTrack),
        (en.navProfile, ta.navProfile),
        (en.loginTitle, ta.loginTitle),
        (en.registerTitle, ta.registerTitle),
        (en.forgotTitle, ta.forgotTitle),
        (en.guestTitle, ta.guestTitle),
        (en.eligibilityCheckerTitle, ta.eligibilityCheckerTitle),
        (en.docChecklistTitle, ta.docChecklistTitle),
        (en.appGuidanceTitle, ta.appGuidanceTitle),
        (en.notificationsTitle, ta.notificationsTitle),
        (en.compareSchemesTitle, ta.compareSchemesTitle),
        (en.helpFaqTitle, ta.helpFaqTitle),
        (en.editDetailsTitle, ta.editDetailsTitle),
        (en.privacyPolicyTitle, ta.privacyPolicyTitle),
        (en.logoutConfirmTitle, ta.logoutConfirmTitle),
        (en.logoutLabel, ta.logoutLabel),
      ];

      for (final (enText, taText) in pairs) {
        expect(enText.trim(), isNotEmpty);
        expect(taText.trim(), isNotEmpty);
        expect(taText, isNot(equals(enText)));
      }
    });

    test('all schemes, categories, FAQs, notifications, and validators localize into Tamil', () {
      for (final cat in ServiceCategory.values) {
        expect(cat.label(false), isNotEmpty);
        expect(cat.label(true), isNotEmpty);
        expect(cat.label(true), isNot(equals(cat.label(false))));
      }

      for (final service in GovServiceRepository.services) {
        expect(service.titleTa.trim(), isNotEmpty);
        expect(service.subtitleTa.trim(), isNotEmpty);
        expect(service.departmentTa.trim(), isNotEmpty);
        expect(service.eligibilityTa.trim(), isNotEmpty);
        expect(service.feeTa.trim(), isNotEmpty);
        expect(service.durationTa.trim(), isNotEmpty);
        expect(service.officialPortalTa.trim(), isNotEmpty);
        expect(service.verifiedDateTa.trim(), isNotEmpty);
        expect(service.documentsTa.length, equals(service.documentsEn.length));
        expect(service.benefitsTa.length, equals(service.benefitsEn.length));
        expect(service.stepsTa.length, equals(service.stepsEn.length));
        expect(service.keywordsTa, isNotEmpty);
      }

      for (final faqCat in FaqCategory.values) {
        expect(faqCat.label(true), isNot(equals(faqCat.label(false))));
      }
      for (final faq in FaqRepository.items) {
        expect(faq.questionTa.trim(), isNotEmpty);
        expect(faq.answerTa.trim(), isNotEmpty);
        expect(faq.questionTa, isNot(equals(faq.questionEn)));
      }

      for (final notifCat in NotificationCategory.values) {
        expect(notifCat.label(true), isNot(equals(notifCat.label(false))));
      }
      for (final status in ApplicationStatus.values) {
        expect(status.label(true), isNot(equals(status.label(false))));
      }
      for (final occ in CitizenOccupation.values) {
        expect(occ.label(true), isNot(equals(occ.label(false))));
      }
      for (final state in IndianStates.all) {
        expect(IndianStates.label(state, true), isNotEmpty);
      }

      expect(
        FormValidators.validateName('', true),
        isNot(equals(FormValidators.validateName('', false))),
      );
      expect(
        FormValidators.validateEmailOrMobile('bad', true),
        isNot(equals(FormValidators.validateEmailOrMobile('bad', false))),
      );
      expect(
        FormValidators.validatePassword('short', true),
        isNot(equals(FormValidators.validatePassword('short', false))),
      );
    });
  });

  group('Notifications & Database Isolation', () {
    test('local notification preview formats Tamil and English times properly', () async {
      final service = LocalNotificationService(enablePlugin: false);
      const settings = NotificationSettings(
        enabled: true,
        reminderHour: 8,
        reminderMinute: 30,
      );

      expect(settings.formattedTimeLocalized(false), '8:30 AM');
      expect(settings.formattedTimeLocalized(true), 'காலை 8:30');

      final dailyEntry = await service.sendReminderPreview(
        settings: settings,
        savedServices: const [],
        checklistProgress: const {},
        applications: GovServiceRepository.initialApplications,
        isTamil: true,
      );
      expect(dailyEntry.titleTa, 'தினசரி திட்ட நினைவூட்டல்');
      expect(dailyEntry.bodyTa, contains('காலை 8:30'));
    });

    test('database isolates bookmarks/checklists across users and persists notifications', () async {
      final db = SaveviaDatabase();
      addTearDown(db.close);

      await db.registerUser(
        fullName: 'User One',
        contact: 'One@Example.com',
        password: 'Password1!',
      );
      await db.registerUser(
        fullName: 'User Two',
        contact: 'two@example.com',
        password: 'Password2!',
      );

      // Case-insensitive authentication
      final authOne = await db.authenticateUser(
        contact: 'one@example.com',
        password: 'Password1!',
      );
      expect(authOne.isSuccess, isTrue);

      await db.saveBookmarks('one@example.com', {'srv_pm_kisan'});
      await db.saveBookmarks('two@example.com', {'srv_widow_pension'});

      expect(await db.loadBookmarks('one@example.com'), {'srv_pm_kisan'});
      expect(await db.loadBookmarks('two@example.com'), {'srv_widow_pension'});

      await db.saveNotificationHistory([NotificationSeed.items.first]);
      final loadedNotifs = await db.loadNotificationHistory();
      expect(loadedNotifs.length, 1);
      expect(loadedNotifs.first.id, NotificationSeed.items.first.id);
    });
  });

  group('Narrow Android Viewport, Dark Mode & Feature Flows', () {
    testWidgets(
      'navigates cleanly without overflow on 360x780 Android screen in Tamil & Dark Mode',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          SaveviaApp(
            splashDuration: const Duration(milliseconds: 200),
            enableNativeNotifications: false,
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pumpAndSettle();

        // Switch to Tamil on Onboarding and skip to Login
        await tester.tap(find.text('தமிழ்'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('தவிர்'));
        await tester.pumpAndSettle();

        // Register a new account and accept terms
        await tester.ensureVisible(find.text('கணக்கு உருவாக்க'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('கணக்கு உருவாக்க'));
        await tester.pumpAndSettle();

        final regFields = find.byType(TextFormField);
        await tester.enterText(regFields.at(0), 'மீனா குமாரி');
        await tester.enterText(regFields.at(1), '9876543210');
        await tester.enterText(regFields.at(2), 'Citizen99');
        await tester.enterText(regFields.at(3), 'Citizen99');

        await tester.ensureVisible(find.byType(CheckboxListTile));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CheckboxListTile));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('கணக்கு உருவாக்க'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('கணக்கு உருவாக்க'));
        await tester.pumpAndSettle();

        // Logged in Home screen in Tamil on narrow 360px screen -> verify no overflow & open Notifications
        expect(find.textContaining('மீனா குமாரி'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.notifications_none_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('அமைப்புகள்'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('அனுமதி வழங்கு'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('மாதிரி நினைவூட்டல் அனுப்பு'),
          180,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text('மாதிரி நினைவூட்டல் அனுப்பு'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('மாதிரி நினைவூட்டல் அனுப்பு'));
        await tester.pumpAndSettle();
        expect(find.text('நிலுவை ஆவண நினைவூட்டல்'), findsAtLeastNWidgets(1));

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();

        // Cycle through all 5 tabs in Tamil on 360px viewport and toggle Dark Mode
        await tester.tap(find.text('சேவைகள்'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('சேமித்தவை'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('நிலை'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('சுயவிவரம்'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(SwitchListTile));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
