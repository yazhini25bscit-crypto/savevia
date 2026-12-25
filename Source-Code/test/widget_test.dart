import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/app.dart';
import 'package:savevia/data/database/savevia_database.dart';
import 'package:savevia/presentation/widgets/savevia_logo.dart';
import 'package:savevia/presentation/widgets/service_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });
  testWidgets(
    'Savevia covers splash, onboarding, auth, home dashboard, and bilingual navigation',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        SaveviaApp(
          splashDuration: const Duration(milliseconds: 400),
          enableNativeNotifications: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      // 1. Splash screen
      expect(find.byType(SaveviaLogo), findsOneWidget);
      expect(find.text('Savevia'), findsOneWidget);
      expect(find.text('Government Scheme Made Simple'), findsOneWidget);

      // 2. Onboarding slides + immediate language switching in Onboarding
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Smart Scheme Search'), findsOneWidget);
      await tester.tap(find.text('தமிழ்'));
      await tester.pumpAndSettle();
      expect(find.text('எளிய திட்டத் தேடல்'), findsOneWidget);
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text('Smart Scheme Search'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Bookmark & Check Eligibility'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Verified Document Checklist'), findsOneWidget);
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // 3. Login validation & Guest Login
      expect(find.text('Citizen Sign In'), findsOneWidget);
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter your email or 10-digit mobile number'),
        findsOneWidget,
      );

      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();
      expect(find.text('Reset Password'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      expect(find.text('Create Citizen Account'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enter as Guest'));
      await tester.pumpAndSettle();

      // 4. Home Dashboard: Search, Notifications, Eligibility Checker, Checklist, Categories
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Checklist'), findsOneWidget);
      expect(find.text('Eligibility Checker'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);

      // Open Document Checklist, toggle a checkbox, verify auto-saved & progress update
      await tester.tap(find.text('Checklist'));
      await tester.pumpAndSettle();
      expect(find.text('Document Checklist'), findsOneWidget);
      expect(find.text('Auto-saved'), findsOneWidget);
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
      expect(find.text('In Progress'), findsAtLeastNWidgets(1));
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Open Application Guidance via Home Quick Action, verify steps & official portal link
      await tester.tap(find.text('e-Sevai'));
      await tester.pumpAndSettle();
      expect(find.text('Application Guidance'), findsOneWidget);
      expect(find.text('Official Govt Portal'), findsOneWidget);
      expect(find.text('https://www.tnesevai.tn.gov.in/'), findsOneWidget);
      expect(find.text('Application Steps'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Open Eligibility Checker, verify age/income/occupation/state fields, and run check
      await tester.tap(find.text('Eligibility Checker'));
      await tester.pumpAndSettle();
      expect(find.text('Age (Years)'), findsOneWidget);
      expect(find.text('Annual Family Income (₹)'), findsOneWidget);
      expect(find.text('Occupation'), findsOneWidget);
      expect(find.text('State'), findsOneWidget);
      await tester.tap(find.text('Check Eligibility'));
      await tester.pumpAndSettle();
      expect(find.textContaining('schemes match your profile'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Education'), findsOneWidget);
      expect(find.text('Agriculture'), findsOneWidget);
      expect(find.text('Saved Schemes'), findsOneWidget);
      expect(find.text('Popular Schemes'), findsOneWidget);
      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);

      // Open Notification Center, test History, Reminder Settings, Permission, & Sample Alert
      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Enable Notifications'), findsOneWidget);
      expect(find.text('Notification Permission'), findsOneWidget);
      expect(find.text('Daily Scheme Reminders'), findsOneWidget);
      await tester.tap(find.text('Allow Permission'));
      await tester.pumpAndSettle();
      expect(find.text('Granted'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Bilingual toggle to Tamil on Home
      await tester.tap(find.text('தமிழ்'));
      await tester.pumpAndSettle();
      expect(find.text('சேவியா'), findsOneWidget);
      expect(find.text('பிரிவுகள்'), findsOneWidget);
      expect(find.text('சேமித்த திட்டங்கள்'), findsOneWidget);
      expect(find.text('பிரபல திட்டங்கள்'), findsOneWidget);

      // Navigate to Services, open Scheme Comparison, open Scheme Details, & Track
      await tester.tap(find.text('சேவைகள்'));
      await tester.pumpAndSettle();
      expect(find.text('அனைத்தும்'), findsOneWidget);
      expect(find.text('சேமித்தவை மட்டும்'), findsOneWidget);

      await tester.tap(find.text('ஒப்பிடு'));
      await tester.pumpAndSettle();
      expect(find.text('திட்ட ஒப்பீடு'), findsOneWidget);
      expect(find.text('சுருக்க விவரம்'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.swap_vert_rounded));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('திட்டத்தின் நன்மைகள்'), 200);
      expect(find.text('திட்டத்தின் நன்மைகள்'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('விண்ணப்ப செயல்முறை'), 250);
      expect(find.text('விண்ணப்ப செயல்முறை'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('பரிவாஹன்'));
      await tester.pumpAndSettle();
      expect(find.text('ஓட்டுநர் உரிமம் & பரிவாஹன்'), findsOneWidget);
      expect(find.text('போக்குவரத்து மற்றும் சாலைப் பாதுகாப்பு'), findsOneWidget);
      expect(find.textContaining('தகுதி:'), findsAtLeastNWidgets(1));

      // Open Scheme Detail Screen and verify benefits, eligibility, docs, steps, links, verification date
      await tester.tap(find.text('ஓட்டுநர் உரிமம் & பரிவாஹன்'));
      await tester.pumpAndSettle();
      expect(find.text('திட்ட விவரங்கள்'), findsOneWidget);
      expect(find.textContaining('சரிபார்க்கப்பட்ட தேதி:'), findsOneWidget);
      expect(find.text('திட்டத்தின் நன்மைகள்'), findsOneWidget);
      expect(find.text('தகுதி'), findsOneWidget);
      expect(find.text('தேவையான ஆவணங்கள்'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('அதிகாரப்பூர்வ இணையதளம்'),
        200,
      );
      expect(find.text('விண்ணப்பிக்கும் படிகள்'), findsOneWidget);
      expect(find.text('அதிகாரப்பூர்வ இணையதளம்'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Toggle bookmark on Driving License ServiceCard (add then remove)
      await tester.tap(
        find
            .descendant(
              of: find.byType(ServiceCard),
              matching: find.byIcon(Icons.bookmark_outline_rounded),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('புத்தகக்குறியில் சேமிக்கப்பட்டது'), findsOneWidget);

      await tester.tap(
        find
            .descendant(
              of: find.byType(ServiceCard),
              matching: find.byIcon(Icons.bookmark_rounded),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('புத்தகக்குறியிலிருந்து நீக்கப்பட்டது'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Navigate to Saved Schemes page, test filter, search, and remove option
      await tester.tap(find.text('சேமித்தவை'));
      await tester.pumpAndSettle();
      expect(find.text('சேமித்த திட்டங்கள்'), findsOneWidget);
      expect(find.text('இலவச திட்டங்கள்'), findsOneWidget);
      await tester.tap(find.text('இலவச திட்டங்கள்'));
      await tester.pumpAndSettle();
      expect(find.text('பட்டா மற்றும் சிட்டா நில விவரம்'), findsOneWidget);
      await tester.tap(find.text('இலவச திட்டங்கள்'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('நிலை'));
      await tester.pumpAndSettle();
      expect(find.text('செயல்பாட்டு கண்காணிப்பு'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('அடுத்த நிலை'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('அடுத்த நிலை').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('அடுத்த நிலை').first);
      await tester.pumpAndSettle();
      expect(
        find.text('விண்ணப்ப நிலை புதுப்பிக்கப்பட்டது'),
        findsAtLeastNWidgets(1),
      );
      await tester.scrollUntilVisible(
        find.text('சேமித்த திட்ட தயார்நிலை'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('சேமித்த திட்ட தயார்நிலை'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('சமீபத்திய செயல்பாட்டு வரலாறு'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('சமீபத்திய செயல்பாட்டு வரலாறு'), findsOneWidget);

      // Open Profile tab, switch back to English, and verify Profile
      await tester.tap(find.text('சுயவிவரம்'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text('Citizen Profile'), findsOneWidget);
      expect(find.text('Guest Session'), findsOneWidget);

      // Open Help & FAQ and verify bilingual Q&A + expansion
      await tester.scrollUntilVisible(
        find.text('Help & FAQ'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Help & FAQ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Help & FAQ'));
      await tester.pumpAndSettle();
      expect(
        find.text('How do I check which government schemes I qualify for?'),
        findsOneWidget,
      );
      await tester.tap(find.text('தமிழ்'));
      await tester.pumpAndSettle();
      expect(find.text('உதவி & கேள்விகள்'), findsOneWidget);
      expect(
        find.text('எனக்கு தகுதியான அரசுத் திட்டங்களை எப்படிச் சரிபார்ப்பது?'),
        findsOneWidget,
      );
      await tester.tap(
        find.text('எனக்கு தகுதியான அரசுத் திட்டங்களை எப்படிச் சரிபார்ப்பது?'),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('தகுதி சரிபார்ப்பு'), findsAtLeastNWidgets(1));

      // Pop back to Profile, scroll up to EN toggle, switch to English, and verify Privacy Policy
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('EN'),
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('EN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Privacy Policy'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Privacy Policy'));
      await tester.pumpAndSettle();
      expect(find.text('1. On-Device Data Storage'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Switch from Guest to signed-in citizen account, edit profile, and logout
      await tester.scrollUntilVisible(
        find.text('Sign In Instead'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Sign In Instead'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In Instead'));
      await tester.pumpAndSettle();
      expect(find.text('Citizen Sign In'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(
        fields.at(0),
        SaveviaDatabase.defaultDemoContact,
      );
      await tester.enterText(
        fields.at(1),
        SaveviaDatabase.defaultDemoPassword,
      );
      await tester.ensureVisible(find.text('Sign In'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      // Open Profile tab -> Edit Profile Details -> Save Changes
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Profile Details'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Priya Ramesh');
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();
      expect(find.text('Priya Ramesh'), findsOneWidget);

      // Logout confirmation dialog -> Log Out
      await tester.scrollUntilVisible(
        find.text('Sign Out'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Sign Out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Out'));
      await tester.pumpAndSettle();
      expect(find.text('Log out of Savevia?'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Log Out'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Citizen Sign In'), findsOneWidget);
    },
  );
}
