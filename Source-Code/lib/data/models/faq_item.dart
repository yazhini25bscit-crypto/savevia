/// Categories for Savevia's Help & FAQ items.
enum FaqCategory {
  general,
  eligibility,
  documents,
  applications;

  String label(bool isTamil) {
    switch (this) {
      case FaqCategory.general:
        return isTamil ? 'பொது' : 'General';
      case FaqCategory.eligibility:
        return isTamil ? 'தகுதி' : 'Eligibility';
      case FaqCategory.documents:
        return isTamil ? 'ஆவணங்கள்' : 'Documents';
      case FaqCategory.applications:
        return isTamil ? 'விண்ணப்பம்' : 'Applications';
    }
  }
}

/// Bilingual Frequently Asked Question and Answer item.
class FaqItem {
  const FaqItem({
    required this.id,
    required this.category,
    required this.questionEn,
    required this.questionTa,
    required this.answerEn,
    required this.answerTa,
  });

  final String id;
  final FaqCategory category;
  final String questionEn;
  final String questionTa;
  final String answerEn;
  final String answerTa;

  String question(bool isTamil) => isTamil ? questionTa : questionEn;
  String answer(bool isTamil) => isTamil ? answerTa : answerEn;
}

/// Seeded bilingual FAQ catalog for Savevia citizens.
abstract final class FaqRepository {
  static const List<FaqItem> items = [
    FaqItem(
      id: 'faq_eligibility',
      category: FaqCategory.eligibility,
      questionEn: 'How do I check which government schemes I qualify for?',
      questionTa: 'எனக்கு தகுதியான அரசுத் திட்டங்களை எப்படிச் சரிபார்ப்பது?',
      answerEn:
          'Open the Eligibility Checker from the Home dashboard, enter your age, annual family income, occupation, and state, then tap Check Eligibility to see matching schemes with clear reasons.',
      answerTa:
          'முகப்புத் திரையில் உள்ள "தகுதி சரிபார்ப்பு" பகுதியைத் திறந்து உங்கள் வயது, ஆண்டு குடும்ப வருமானம், தொழில் மற்றும் மாநிலத்தை உள்ளிட்டுத் தகுதியான திட்டங்களைக் காணலாம்.',
    ),
    FaqItem(
      id: 'faq_guest_offline',
      category: FaqCategory.general,
      questionEn: 'Can I use Savevia offline or without signing in?',
      questionTa: 'உள்நுழையாமல் அல்லது இணையம் இன்றி சேவியாவைப் பயன்படுத்தலாமா?',
      answerEn:
          'Yes. Tap Continue as Guest on the Sign In screen to browse all schemes, check eligibility, save bookmarks, and manage your document checklists offline on your device.',
      answerTa:
          'ஆம். உள்நுழைவு திரையில் "விருந்தினராக தொடரவும்" என்பதைத் தட்டி அனைத்துத் திட்டங்களையும் ஆஃப்லைனில் பார்க்கலாம், சேமிக்கலாம் மற்றும் ஆவணப் பட்டியலைப் பயன்படுத்தலாம்.',
    ),
    FaqItem(
      id: 'faq_language',
      category: FaqCategory.general,
      questionEn: 'How do I switch between Tamil and English?',
      questionTa: 'தமிழ் மற்றும் ஆங்கில மொழியை எவ்வாறு மாற்றுவது?',
      answerEn:
          'Use the EN / தமிழ் toggle pill in Onboarding, screen headers, or Profile Settings. Your selected language is saved automatically and updates the entire app right away.',
      answerTa:
          'அறிமுகத் திரை, பக்கத் தலைப்புகள் அல்லது சுயவிவர அமைப்புகளில் உள்ள EN / தமிழ் பொத்தானைத் தட்டவும். நீங்கள் தேர்ந்தெடுத்த மொழி தானாகச் சேமிக்கப்பட்டு உடனே மாறும்.',
    ),
    FaqItem(
      id: 'faq_checklist_save',
      category: FaqCategory.documents,
      questionEn: 'Is my document checklist progress saved automatically?',
      questionTa: 'ஆவணப் பட்டியல் முன்னேற்றம் தானாகச் சேமிக்கப்படுமா?',
      answerEn:
          'Yes. Every document checkbox you mark in the Document Checklist or Scheme Details screen is automatically stored locally on your device and synced with Activity Tracker.',
      answerTa:
          'ஆம். ஆவணப் பட்டியல் அல்லது திட்ட விவரங்களில் நீங்கள் குறிக்கும் ஒவ்வொரு ஆவணமும் தானாகச் சேமிக்கப்பட்டு செயல்பாட்டு கண்காணிப்பிலும் காட்டப்படும்.',
    ),
    FaqItem(
      id: 'faq_official_portal',
      category: FaqCategory.applications,
      questionEn: 'Where do I submit official government applications?',
      questionTa: 'அதிகாரப்பூர்வ அரசு விண்ணப்பங்களை எங்கு சமர்ப்பிக்க வேண்டும்?',
      answerEn:
          'Savevia provides verified official portal links (such as tnesevai.tn.gov.in, tnpds.gov.in, and parivahan.gov.in) inside Scheme Details and Application Guidance. Copy the official URL or visit your nearest e-Sevai center.',
      answerTa:
          'திட்ட விவரங்கள் மற்றும் விண்ணப்ப வழிகாட்டியில் அதிகாரப்பூர்வ அரசு இணையதள இணைப்புகள் (tnesevai.tn.gov.in, tnpds.gov.in, parivahan.gov.in) உள்ளன. அருகிலுள்ள இ-சேவை மையம் மூலமாகவும் விண்ணப்பிக்கலாம்.',
    ),
    FaqItem(
      id: 'faq_compare',
      category: FaqCategory.eligibility,
      questionEn: 'How can I compare two schemes before applying?',
      questionTa: 'விண்ணப்பிக்கும் முன் இரண்டு திட்டங்களை எப்படி ஒப்பிடுவது?',
      answerEn:
          'Tap Compare in the Services tab or Compare with Another Scheme inside any Scheme Details page to view benefits, eligibility, required documents, and application steps side by side.',
      answerTa:
          'சேவைகள் பகுதியில் உள்ள "ஒப்பிடு" பொத்தானையோ அல்லது திட்ட விவரத்தில் உள்ள "மற்றொரு திட்டத்துடன் ஒப்பிடு" பொத்தானையோ தட்டி நன்மைகள், தகுதி மற்றும் ஆவணங்களை அருகருகே ஒப்பிடலாம்.',
    ),
    FaqItem(
      id: 'faq_notifications',
      category: FaqCategory.applications,
      questionEn: 'Do reminders work even when the Savevia app is closed?',
      questionTa: 'சேவியா செயலி மூடியிருந்தாலும் நினைவூட்டல்கள் வருமா?',
      answerEn:
          'On Android, once notification permission is granted and Enable Notifications is turned on, scheduled daily scheme reminders, pending document alerts, and verified deadline notifications can fire even when the app is closed (subject to device battery settings).',
      answerTa:
          'Android-ல் அறிவிப்பு அனுமதி வழங்கப்பட்ட பின், செயலி மூடியிருந்தாலும் தினசரி திட்ட நினைவூட்டல்கள், நிலுவை ஆவண எச்சரிக்கைகள் மற்றும் காலக்கெடு அறிவிப்புகள் திட்டமிட்ட நேரத்தில் வரும்.',
    ),
    FaqItem(
      id: 'faq_missing_docs',
      category: FaqCategory.documents,
      questionEn: 'What should I do if I do not have a required certificate yet?',
      questionTa: 'தேவையான சான்றிதழ் என்னிடம் இல்லையென்றால் என்ன செய்வது?',
      answerEn:
          'Check the Identity or Land & Revenue categories in Savevia first—you can review steps and documents to obtain Community, Income, Birth, or Patta certificates via e-Sevai before applying for welfare schemes.',
      answerTa:
          'முதலில் அடையாளம் அல்லது வருவாய் & நிலம் பிரிவில் உள்ள சாதி, வருமானம், பிறப்பு அல்லது பட்டா சான்றிதழ் பெறுவதற்கான வழிகாட்டியைப் பார்த்து இ-சேவை மூலம் பெற்றுக்கொள்ளலாம்.',
    ),
  ];
}
