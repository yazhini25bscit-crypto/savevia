import 'app_language.dart';

/// Bilingual localized strings (English + Tamil) for Savevia.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isTamil => language == AppLanguage.tamil;

  String t(String en, String ta) => isTamil ? ta : en;

  String get appName => t('Savevia', 'சேவியா');
  String get tagline => t(
        'Citizen Government Services Portal',
        'குடிமக்கள் அரசு சேவை தளம்',
      );
  String get greeting => t('Welcome, Citizen', 'நல்வரவு, குடிமகன்');
  String get heroHeadline => t(
        'Fast, transparent access to public services',
        'பொது சேவைகளுக்கு விரைவான, வெளிப்படையான அணுகல்',
      );
  String get heroSubline => t(
        'Certificates, welfare schemes & land records in one place',
        'சான்றிதழ்கள், நலத்திட்டங்கள் & நில ஆவணங்கள் ஒரே இடத்தில்',
      );
  String get searchHint => t(
        'Search name, category, department, keyword...',
        'பெயர், பிரிவு, துறை, சொல் மூலம் தேடுக...',
      );
  String get clearSearch => t('Clear', 'நீக்கு');
  String get clearFilters => t('Clear Filters', 'வடிகட்டியை நீக்கு');
  String get quickKeywordsLabel => t('Try searching:', 'விரைவு தேடல்:');

  // Navigation
  String get navHome => t('Home', 'முகப்பு');
  String get navServices => t('Services', 'சேவைகள்');
  String get navSaved => t('Saved', 'சேமித்தவை');
  String get navTrack => t('Track', 'நிலை');
  String get navProfile => t('Profile', 'சுயவிவரம்');

  // Home Sections
  String get quickActionsTitle => t('Quick Actions', 'விரைவு செயல்கள்');
  String get categoriesTitle => t('Categories', 'பிரிவுகள்');
  String get savedSchemesTitle => t('Saved Schemes', 'சேமித்த திட்டங்கள்');
  String get popularServicesTitle => t('Popular Schemes', 'பிரபல திட்டங்கள்');
  String get searchResultsTitle => t('Search Results', 'தேடல் முடிவுகள்');
  String get activeSummaryTitle => t('Civic Snapshot', 'சேவை சுருக்கம்');
  String get viewAll => t('View all', 'அனைத்தும்');
  String get noSavedSchemes => t(
        'Tap the bookmark icon on any scheme to save it here for quick access.',
        'விரைவான அணுகலுக்கு எந்தத் திட்டத்திலும் புத்தகக்குறியைத் தட்டவும்.',
      );
  String get notificationsTitle => t('Notifications', 'அறிவிப்புகள்');
  String get markAllRead => t('Mark all read', 'அனைத்தும் படித்ததாக');
  String get schemesCountSuffix => t('schemes', 'திட்டங்கள்');

  // Quick Actions
  String get actionApply => t('Apply Now', 'விண்ணப்பிக்க');
  String get actionTrack => t('Track ID', 'நிலை அறிக');
  String get actionESevai => t('e-Sevai', 'இ-சேவை');
  String get actionVault => t('DigiLocker', 'ஆவணப் பெட்டகம்');

  // Stats
  String get statActiveApps => t('Active Requests', 'செயலில் உள்ளவை');
  String get statApproved => t('Verified Docs', 'சரிபார்க்கப்பட்டவை');
  String get statAvgDays => t('Avg. Days', 'சராசரி நாட்கள்');

  // Services Screen
  String get allCategories => t('All', 'அனைத்தும்');
  String get servicesSubtitle => t(
        'Browse verified state & central services',
        'சரிபார்க்கப்பட்ட மாநில & மத்திய அரசு சேவைகள்',
      );
  String get noResultsTitle => t('No matching services', 'பொருந்தும் சேவை இல்லை');
  String get noResultsSub => t(
        'Try searching with another keyword or clear filters.',
        'வேறு வார்த்தையைத் தேடுங்கள் அல்லது வடிகட்டியை நீக்குங்கள்.',
      );

  // Detail Screen & Sheet
  String get schemeDetailsTitle => t('Scheme Details', 'திட்ட விவரங்கள்');
  String get processingTime => t('Processing Time', 'செயலாக்க நேரம்');
  String get serviceFee => t('Govt. Fee', 'அரசு கட்டணம்');
  String get eligibilityLabel => t('Eligibility', 'தகுதி');
  String get schemeBenefitsTitle => t('Scheme Benefits', 'திட்டத்தின் நன்மைகள்');
  String get applicationStepsTitle => t('Application Steps', 'விண்ணப்பிக்கும் படிகள்');
  String get officialLinksTitle => t('Official Links', 'அதிகாரப்பூர்வ இணையதளம்');
  String get verificationDateLabel => t('Verified Date', 'சரிபார்க்கப்பட்ட தேதி');
  String get copyLink => t('Copy Link', 'இணைப்பை நகலெடு');
  String get linkCopiedMsg => t('Official link copied to clipboard', 'அதிகாரப்பூர்வ இணைப்பு நகலெடுக்கப்பட்டது');
  String get docsReadyLabel => t('ready', 'தயார்');
  String get bookmarkedOnly => t('Saved Only', 'சேமித்தவை மட்டும்');
  String get requiredDocs => t('Required Documents', 'தேவையான ஆவணங்கள்');
  String get startApplication => t('Start Service Request', 'சேவை விண்ணப்பம் தொடங்கு');
  String get requestQueuedMsg => t(
        'Request draft saved offline in Track tab.',
        'விண்ணப்ப வரைவு நிலைப் பகுதியில் சேமிக்கப்பட்டது.',
      );
  String get savedBookmarkMsg => t('Saved to bookmarks', 'புத்தகக்குறியில் சேமிக்கப்பட்டது');
  String get removedBookmarkMsg => t('Removed from bookmarks', 'புத்தகக்குறியிலிருந்து நீக்கப்பட்டது');
  String get undoLabel => t('Undo', 'மீட்டமை');
  String get savedPageSubtitle => t(
        'Manage your bookmarked schemes offline',
        'சேமித்த அரசுத் திட்டங்களை ஆஃப்லைனில் நிர்வகிக்கவும்',
      );
  String get freeOnlyFilter => t('Free Schemes', 'இலவச திட்டங்கள்');
  String get clearAllSaved => t('Clear All', 'அனைத்தும் நீக்கு');
  String get clearAllConfirmTitle => t('Remove all saved schemes?', 'சேமித்த அனைத்தையும் நீக்கவா?');
  String get clearAllConfirmBody => t(
        'This will clear all bookmarked schemes from your saved list.',
        'உங்கள் சேமிப்பு பட்டியலில் உள்ள அனைத்துத் திட்டங்களும் நீக்கப்படும்.',
      );
  String get cancelLabel => t('Cancel', 'ரத்து');
  String get removeLabel => t('Remove', 'நீக்கு');
  String get browseSchemesCta => t('Browse Schemes', 'திட்டங்களைக் காண்க');
  String get clearedAllBookmarksMsg => t('Cleared all saved schemes', 'சேமித்த அனைத்துத் திட்டங்களும் நீக்கப்பட்டன');

  // Track Screen / Activity Tracker
  String get trackTitle => t('Activity Tracker', 'செயல்பாட்டு கண்காணிப்பு');
  String get trackSubtitle => t(
        'Track bookmarked schemes & application progress',
        'சேமித்த திட்டங்கள் & விண்ணப்ப முன்னேற்றத்தைக் கண்காணிக்கவும்',
      );
  String get referenceLabel => t('Ref ID', 'குறிப்பு எண்');
  String get activityAllFilter => t('All Activity', 'அனைத்தும்');
  String get activityAppsFilter => t('Applications', 'விண்ணப்பங்கள்');
  String get activityBookmarkedFilter => t('Bookmarked', 'சேமித்தவை');
  String get avgProgressLabel => t('Avg. Progress', 'சராசரி முன்னேற்றம்');
  String get advanceStepLabel => t('Advance Step', 'அடுத்த நிலை');
  String get applicationUpdatedMsg => t('Application progress updated', 'விண்ணப்ப நிலை புதுப்பிக்கப்பட்டது');
  String get bookmarkedSectionLabel => t('Bookmarked Scheme Readiness', 'சேமித்த திட்ட தயார்நிலை');
  String get applicationsSectionLabel => t('Application Progress', 'விண்ணப்ப முன்னேற்றம்');

  // Profile Screen
  String get profileTitle => t('Citizen Profile', 'குடிமகன் விவரம்');
  String get verifiedCitizen => t('Verified Citizen Account', 'சரிபார்க்கப்பட்ட குடிமகன்');
  String get preferencesTitle => t('Preferences', 'விருப்பத்தேர்வுகள்');
  String get languageSetting => t('App Language', 'செயலி மொழி');
  String get darkModeSetting => t('Dark Theme', 'இருண்ட தோற்றம்');
  String get savedServicesTitle => t('Saved Services', 'சேமிக்கப்பட்ட சேவைகள்');
  String get replayOnboardingTitle => t('App Guide & Tour', 'செயலி வழிகாட்டி');
  String get replayOnboardingSub => t(
        'View the 3-step Savevia introduction again',
        '3-படி சேவியா அறிமுகத்தை மீண்டும் பார்க்கவும்',
      );
  String get helpDeskTitle => t('e-Sevai Helpdesk', 'இ-சேவை உதவி மையம்');
  String get helpDeskSubtitle => t(
        'Toll-free support: 1800-425-1333 (Mon-Sat, 9 AM - 6 PM)',
        'கட்டணமில்லா உதவி: 1800-425-1333 (திங்கள்-சனி, 9 AM - 6 PM)',
      );

  // Onboarding
  String get skip => t('Skip', 'தவிர்');
  String get next => t('Next', 'அடுத்து');
  String get back => t('Back', 'பின்');
  String get getStarted => t('Get Started', 'தொடங்குங்கள்');
  String get stepBadge => t('GUIDE', 'வழிகாட்டி');

  String get onboardTitle1 => t(
        'Smart Scheme Search',
        'எளிய திட்டத் தேடல்',
      );
  String get onboardDesc1 => t(
        'Find state and central government schemes quickly by keyword, department, or citizen category in English and Tamil.',
        'மாநில மற்றும் மத்திய அரசுத் திட்டங்களை தமிழ் மற்றும் ஆங்கிலத்தில் துறை வாரியாக விரைந்து தேடுங்கள்.',
      );

  String get onboardTitle2 => t(
        'Bookmark & Check Eligibility',
        'சேமிப்பு & தகுதி சரிபார்ப்பு',
      );
  String get onboardDesc2 => t(
        'Save important schemes for instant offline access and verify age, income, and residency eligibility before applying.',
        'முக்கிய திட்டங்களை புத்தகக்குறியில் சேமித்து, விண்ணப்பிக்கும் முன் வயது மற்றும் வருமான தகுதியை சரிபார்க்கவும்.',
      );

  String get onboardTitle3 => t(
        'Verified Document Checklist',
        'சரிபார்க்கப்பட்ட ஆவணப் பட்டியல்',
      );
  String get onboardDesc3 => t(
        'Keep every required document ready—Aadhaar, Ration Card, and certificates—with clear processing times and fees.',
        'ஆதார், குடும்ப அட்டை மற்றும் தேவையான சான்றிதழ்களின் பட்டியலை கட்டணம் மற்றும் நேர விவரத்துடன் தயாராக வைத்திருங்கள்.',
      );

  // Auth & Guest Login
  String get loginTitle => t('Citizen Sign In', 'குடிமகன் உள்நுழைவு');
  String get loginSubtitle => t(
        'Access saved schemes, checklists & application status',
        'சேமித்த திட்டங்கள், பட்டியல் & விண்ணப்ப நிலையை காண உள்நுழையவும்',
      );
  String get emailOrMobileLabel => t('Email or Mobile Number', 'மின்னஞ்சல் அல்லது கைபேசி எண்');
  String get emailOrMobileHint => t('name@example.com or 9876543210', 'name@example.com அல்லது 9876543210');
  String get passwordLabel => t('Password', 'கடவுச்சொல்');
  String get confirmPasswordLabel => t('Confirm Password', 'கடவுச்சொல்லை உறுதி செய்க');
  String get fullNameLabel => t('Full Name', 'முழு பெயர்');
  String get fullNameHint => t('e.g. Karthik Sundaram', 'எ.கா. கார்த்திக் சுந்தரம்');
  String get forgotPassword => t('Forgot Password?', 'கடவுச்சொல் மறந்ததா?');
  String get signIn => t('Sign In', 'உள்நுழைய');
  String get createAccount => t('Create Account', 'கணக்கு உருவாக்க');
  String get noAccountPrompt => t("Don't have an account?", 'புதிய பயனரா?');
  String get haveAccountPrompt => t('Already registered?', 'ஏற்கனவே கணக்கு உள்ளதா?');
  String get continueAsGuest => t('Continue as Guest', 'விருந்தினராக தொடரவும்');
  String get registerTitle => t('Create Citizen Account', 'புதிய குடிமகன் கணக்கு');
  String get registerSubtitle => t(
        'Register once for personalized scheme eligibility & tracking',
        'தனிப்பட்ட தகுதி மற்றும் விண்ணப்ப நிலைக்கு ஒருமுறை பதிவு செய்யவும்',
      );
  String get acceptTerms => t(
        'I agree to Savevia citizen privacy & offline storage terms',
        'சேவியா தனியுரிமை மற்றும் ஆஃப்லைன் சேமிப்பு விதிமுறைகளை ஏற்கிறேன்',
      );
  String get acceptTermsError => t(
        'Please accept the terms to continue',
        'தொடர விதிமுறைகளை ஏற்கவும்',
      );
  String get forgotTitle => t('Reset Password', 'கடவுச்சொல் மீட்டமைப்பு');
  String get forgotSubtitle => t(
        'Verify your registered contact to set a new password',
        'புதிய கடவுச்சொல் அமைக்க உங்கள் தொடர்பை சரிபார்க்கவும்',
      );
  String get sendOtp => t('Send Verification Code', 'சரிபார்ப்பு குறியீடு அனுப்பு');
  String get otpLabel => t('6-Digit OTP Code', '6 இலக்க OTP குறியீடு');
  String get newPasswordLabel => t('New Password', 'புதிய கடவுச்சொல்');
  String get resetPassword => t('Reset Password', 'கடவுச்சொல்லை மாற்று');
  String get otpSentBanner => t(
        'Verification code sent (offline demo: enter any 6 digits).',
        'சரிபார்ப்பு குறியீடு அனுப்பப்பட்டது (6 இலக்க எண்ணை உள்ளிடவும்).',
      );
  String get passwordResetSuccess => t(
        'Password updated. You can now sign in.',
        'கடவுச்சொல் மாற்றப்பட்டது. இப்போது உள்நுழையலாம்.',
      );
  String get guestTitle => t('Guest Citizen Access', 'விருந்தினர் அணுகல்');
  String get guestSubtitle => t(
        'Explore government schemes & checklists without an account',
        'கணக்கு இல்லாமல் அரசு திட்டங்கள் மற்றும் ஆவணப் பட்டியலை காண்க',
      );
  String get enterAsGuest => t('Enter as Guest', 'விருந்தினராக நுழைக');
  String get signInInstead => t('Sign In Instead', 'கணக்கில் உள்நுழைய');
  String get guestModeBadge => t('Guest Session', 'விருந்தினர் அமர்வு');
  String get signOut => t('Sign Out', 'வெளியேறு');

  // Eligibility Checker
  String get eligibilityCheckerTitle => t('Eligibility Checker', 'தகுதி சரிபார்ப்பு');
  String get eligibilityCheckerSubtitle => t(
        'Check matching schemes by age, income, occupation & state',
        'வயது, வருமானம், தொழில் & மாநிலம் மூலம் தகுதியை அறிக',
      );
  String get checkEligibilityCta => t('Check Eligibility', 'தகுதி சரிபார்');
  String get ageLabel => t('Age (Years)', 'வயது (ஆண்டுகள்)');
  String get incomeLabel => t('Annual Family Income (₹)', 'ஆண்டு குடும்ப வருமானம் (₹)');
  String get occupationLabel => t('Occupation', 'தொழில்');
  String get stateLabel => t('State', 'மாநிலம்');
  String get eligibleBadge => t('Eligible', 'தகுதியானது');
  String get notEligibleBadge => t('Not Eligible', 'பொருந்தாது');
  String get eligibleMatchesSuffix => t('schemes match your profile', 'திட்டங்கள் உங்கள் விவரத்திற்கு பொருந்துகின்றன');
  String get ageValidationError => t('Enter a valid age (1 to 110)', 'சரியான வயதை உள்ளிடவும் (1 - 110)');
  String get incomeValidationError => t('Enter a valid annual income (0 or more)', 'சரியான ஆண்டு வருமானத்தை உள்ளிடவும்');

  // Document Checklist
  String get docChecklistTitle => t('Document Checklist', 'ஆவணப் பட்டியல்');
  String get docChecklistSubtitle => t(
        'Check off ready documents — progress saves automatically',
        'தயாரான ஆவணங்களைக் குறிக்கவும் — முன்னேற்றம் தானாகச் சேமிக்கப்படும்',
      );
  String get checklistActionLabel => t('Checklist', 'ஆவணப் பட்டியல்');
  String get overallReadiness => t('Overall Readiness', 'மொத்த தயார்நிலை');
  String get completedStatus => t('Completed', 'நிறைவடைந்தது');
  String get inProgressStatus => t('In Progress', 'நடைபெறுகிறது');
  String get pendingStatus => t('Pending', 'நிலுவையில்');
  String get autoSavedHint => t('Auto-saved', 'தானாக சேமிக்கப்பட்டது');
  String get resetChecklist => t('Reset', 'மீட்டமை');
  String get allSchemesFilter => t('All Schemes', 'அனைத்து திட்டங்கள்');

  // Application Guidance
  String get appGuidanceTitle => t('Application Guidance', 'விண்ணப்ப வழிகாட்டுதல்');
  String get appGuidanceSubtitle => t(
        'Step-by-step instructions & verified government portal links',
        'படிப்படியான வழிகாட்டி & அதிகாரப்பூர்வ அரசு இணையதள இணைப்புகள்',
      );
  String get selectSchemeLabel => t('Choose Scheme', 'திட்டத்தைத் தேர்ந்தெடுக்கவும்');
  String get officialGovtPortalBadge => t('Official Govt Portal', 'அதிகாரப்பூர்வ அரசு தளம்');
  String get generalPortalTipsTitle => t('5-Step Citizen Filing Flow', '5-படி விண்ணப்ப செயல்முறை');
  String get openFullDetails => t('Full Scheme Details', 'முழு விவரங்கள்');

  // Notification Center & Settings
  String get notificationHistoryTab => t('History', 'வரலாறு');
  String get reminderSettingsTab => t('Settings', 'அமைப்புகள்');
  String get enableNotificationsLabel => t('Enable Notifications', 'அறிவிப்புகளை இயக்கு');
  String get enableNotificationsSub => t(
        'Receive background reminders even when app is closed',
        'செயலி மூடியிருந்தாலும் பின்னணி நினைவூட்டல்களைப் பெறுங்கள்',
      );
  String get permissionStatusLabel => t('Notification Permission', 'அறிவிப்பு அனுமதி');
  String get permissionGrantedLabel => t('Granted', 'அனுமதிக்கப்பட்டது');
  String get permissionActionLabel => t('Allow Permission', 'அனுமதி வழங்கு');
  String get reminderTimeLabel => t('Daily Reminder Time', 'தினசரி நினைவூட்டல் நேரம்');
  String get dailyRemindersLabel => t('Daily Scheme Reminders', 'தினசரி திட்ட நினைவூட்டல்கள்');
  String get savedUpdatesLabel => t('Saved Scheme Updates', 'சேமித்த திட்டப் புதுப்பிப்புகள்');
  String get pendingDocsLabel => t('Pending Document Alerts', 'நிலுவை ஆவண எச்சரிக்கைகள்');
  String get deadlineAlertsLabel => t('Verified Application Deadlines', 'சரிபார்க்கப்பட்ட காலக்கெடு');
  String get sendSampleAlert => t('Send Sample Reminder', 'மாதிரி நினைவூட்டல் அனுப்பு');
  String get clearHistoryLabel => t('Clear History', 'வரலாறை அழி');
  String get noNotificationHistory => t('No notification history yet.', 'அறிவிப்பு வரலாறு இல்லை.');

  // Scheme Comparison
  String get compareSchemesTitle => t('Compare Schemes', 'திட்ட ஒப்பீடு');
  String get compareSchemesSubtitle => t(
        'Compare benefits, eligibility, documents & application steps side by side',
        'நன்மைகள், தகுதி, ஆவணங்கள் & விண்ணப்ப படிகளை அருகருகே ஒப்பிடுக',
      );
  String get schemeALabel => t('Scheme A', 'திட்டம் A');
  String get schemeBLabel => t('Scheme B', 'திட்டம் B');
  String get swapSchemesTooltip => t('Swap schemes', 'திட்டங்களை மாற்று');
  String get compareButtonLabel => t('Compare', 'ஒப்பிடு');
  String get compareWithAnotherLabel => t('Compare with Another Scheme', 'மற்றொரு திட்டத்துடன் ஒப்பிடு');
  String get overviewSectionLabel => t('Quick Overview', 'சுருக்க விவரம்');
  String get applicationProcessLabel => t('Application Process', 'விண்ணப்ப செயல்முறை');

  // Help & FAQ
  String get helpFaqTitle => t('Help & FAQ', 'உதவி & கேள்விகள்');
  String get helpFaqSubtitle => t(
        'Answers to common citizen questions & e-Sevai support',
        'குடிமக்களின் பொதுவான கேள்விகள் மற்றும் இ-சேவை உதவி',
      );
  String get searchFaqHint => t('Search questions or keywords...', 'கேள்விகள் அல்லது சொற்களைத் தேடுக...');
  String get copyHelpline => t('Copy Helpline', 'உதவி எண்ணை நகலெடு');
  String get helplineCopiedMsg => t('Helpline number copied', 'உதவி எண் நகலெடுக்கப்பட்டது');
  String get supportHoursLabel => t(
        'Mon–Sat, 9:00 AM – 6:00 PM • Toll-free: 1800-425-1333',
        'திங்கள்–சனி, காலை 9:00 – மாலை 6:00 • கட்டணமில்லா எண்: 1800-425-1333',
      );

  // Database & Security
  String get fillDemoAccount => t('Use Demo Citizen Account', 'மாதிரி குடிமகன் கணக்கு');
  String get accountNotFoundMsg => t(
        'No account found for this email or mobile.',
        'இந்த மின்னஞ்சல் அல்லது கைபேசி எண்ணில் கணக்கு இல்லை.',
      );
  String get recentActivityLabel => t('Recent Activity History', 'சமீபத்திய செயல்பாட்டு வரலாறு');
  String get noActivityYet => t('No activity recorded yet.', 'இன்னும் செயல்பாடுகள் பதிவு செய்யப்படவில்லை.');

  // Profile Edit, Privacy Policy & Logout
  String get editDetailsTitle => t('Edit Profile Details', 'சுயவிவரத்தைத் திருத்து');
  String get editDetailsSub => t('Update your name & contact info', 'பெயர் மற்றும் தொடர்பு விவரங்களை மாற்று');
  String get saveChangesLabel => t('Save Changes', 'மாற்றங்களைச் சேமி');
  String get profileUpdatedMsg => t('Profile details updated', 'சுயவிவர விவரங்கள் புதுப்பிக்கப்பட்டன');
  String get privacyPolicyTitle => t('Privacy Policy', 'தனியுரிமைக் கொள்கை');
  String get privacyPolicySub => t('Data storage, security & official portal policy', 'தரவு சேமிப்பு, பாதுகாப்பு & தளம் விதிகள்');
  String get logoutConfirmTitle => t('Log out of Savevia?', 'சேவியாவிலிருந்து வெளியேறவா?');
  String get logoutConfirmBody => t(
        'Your saved schemes, checklists, and database preferences stay safely stored on your device.',
        'உங்கள் சேமித்த திட்டங்கள், ஆவணப் பட்டியல் மற்றும் விருப்பங்கள் சாதனத்தில் பாதுகாப்பாக இருக்கும்.',
      );
  String get logoutLabel => t('Log Out', 'வெளியேறு');
}
