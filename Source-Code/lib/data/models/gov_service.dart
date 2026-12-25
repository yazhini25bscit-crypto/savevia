import 'package:material_ui/material_ui.dart';

/// Categories of citizen government services and schemes in Savevia.
enum ServiceCategory {
  education,
  agriculture,
  healthcare,
  women,
  employment,
  housing,
  seniorCitizen,
  identity,
  revenue,
  welfare,
  transport;

  String label(bool isTamil) {
    switch (this) {
      case ServiceCategory.education:
        return isTamil ? 'கல்வி' : 'Education';
      case ServiceCategory.agriculture:
        return isTamil ? 'விவசாயம்' : 'Agriculture';
      case ServiceCategory.healthcare:
        return isTamil ? 'மருத்துவம்' : 'Healthcare';
      case ServiceCategory.women:
        return isTamil ? 'மகளிர்' : 'Women';
      case ServiceCategory.employment:
        return isTamil ? 'வேலைவாய்ப்பு' : 'Employment';
      case ServiceCategory.housing:
        return isTamil ? 'வீட்டுவசதி' : 'Housing';
      case ServiceCategory.seniorCitizen:
        return isTamil ? 'மூத்த குடிமக்கள்' : 'Senior Citizen';
      case ServiceCategory.identity:
        return isTamil ? 'அடையாளம்' : 'Identity';
      case ServiceCategory.revenue:
        return isTamil ? 'வருவாய் & நிலம்' : 'Land & Revenue';
      case ServiceCategory.welfare:
        return isTamil ? 'நலத்திட்டங்கள்' : 'Welfare';
      case ServiceCategory.transport:
        return isTamil ? 'போக்குவரத்து' : 'Transport';
    }
  }

  IconData get icon {
    switch (this) {
      case ServiceCategory.education:
        return Icons.school_rounded;
      case ServiceCategory.agriculture:
        return Icons.agriculture_rounded;
      case ServiceCategory.healthcare:
        return Icons.local_hospital_rounded;
      case ServiceCategory.women:
        return Icons.woman_rounded;
      case ServiceCategory.employment:
        return Icons.work_rounded;
      case ServiceCategory.housing:
        return Icons.home_work_rounded;
      case ServiceCategory.seniorCitizen:
        return Icons.elderly_rounded;
      case ServiceCategory.identity:
        return Icons.badge_rounded;
      case ServiceCategory.revenue:
        return Icons.landscape_rounded;
      case ServiceCategory.welfare:
        return Icons.volunteer_activism_rounded;
      case ServiceCategory.transport:
        return Icons.directions_car_filled_rounded;
    }
  }

  bool get usesGreenAccent => index.isOdd;
}

/// Represents a government service offering in English and Tamil.
class GovService {
  const GovService({
    required this.id,
    required this.category,
    required this.icon,
    required this.titleEn,
    required this.titleTa,
    required this.subtitleEn,
    required this.subtitleTa,
    required this.departmentEn,
    required this.departmentTa,
    required this.eligibilityEn,
    required this.eligibilityTa,
    required this.feeEn,
    required this.feeTa,
    required this.durationEn,
    required this.durationTa,
    required this.documentsEn,
    required this.documentsTa,
    this.benefitsEn = const [],
    this.benefitsTa = const [],
    this.stepsEn = const [],
    this.stepsTa = const [],
    this.officialPortalEn = 'TN e-Sevai Portal',
    this.officialPortalTa = 'தமிழ்நாடு இ-சேவை தளம்',
    this.officialUrl = 'https://www.tnesevai.tn.gov.in/',
    this.verifiedDateEn = '15 Dec 2026',
    this.verifiedDateTa = '15 டிச 2026',
    this.keywordsEn = const [],
    this.keywordsTa = const [],
    this.isPopular = false,
    this.usesGreenAccent = false,
  });

  final String id;
  final ServiceCategory category;
  final IconData icon;
  final String titleEn;
  final String titleTa;
  final String subtitleEn;
  final String subtitleTa;
  final String departmentEn;
  final String departmentTa;
  final String eligibilityEn;
  final String eligibilityTa;
  final String feeEn;
  final String feeTa;
  final String durationEn;
  final String durationTa;
  final List<String> documentsEn;
  final List<String> documentsTa;
  final List<String> benefitsEn;
  final List<String> benefitsTa;
  final List<String> stepsEn;
  final List<String> stepsTa;
  final String officialPortalEn;
  final String officialPortalTa;
  final String officialUrl;
  final String verifiedDateEn;
  final String verifiedDateTa;
  final List<String> keywordsEn;
  final List<String> keywordsTa;
  final bool isPopular;
  final bool usesGreenAccent;

  String title(bool isTamil) => isTamil ? titleTa : titleEn;
  String subtitle(bool isTamil) => isTamil ? subtitleTa : subtitleEn;
  String department(bool isTamil) => isTamil ? departmentTa : departmentEn;
  String eligibility(bool isTamil) => isTamil ? eligibilityTa : eligibilityEn;
  String fee(bool isTamil) => isTamil ? feeTa : feeEn;
  String duration(bool isTamil) => isTamil ? durationTa : durationEn;
  List<String> documents(bool isTamil) => isTamil ? documentsTa : documentsEn;
  List<String> benefits(bool isTamil) => isTamil ? benefitsTa : benefitsEn;
  List<String> steps(bool isTamil) => isTamil ? stepsTa : stepsEn;
  String officialPortal(bool isTamil) =>
      isTamil ? officialPortalTa : officialPortalEn;
  String verifiedDate(bool isTamil) =>
      isTamil ? verifiedDateTa : verifiedDateEn;
}

enum ApplicationStatus {
  approved,
  inReview,
  submitted;

  String label(bool isTamil) {
    switch (this) {
      case ApplicationStatus.approved:
        return isTamil ? 'அங்கீகரிக்கப்பட்டது' : 'Approved';
      case ApplicationStatus.inReview:
        return isTamil ? 'பரிசீலனையில்' : 'In Review';
      case ApplicationStatus.submitted:
        return isTamil ? 'சமர்ப்பிக்கப்பட்டது' : 'Submitted';
    }
  }
}

/// Represents a tracked citizen service application.
class ServiceApplication {
  const ServiceApplication({
    required this.referenceId,
    required this.serviceId,
    required this.titleEn,
    required this.titleTa,
    required this.status,
    required this.progress,
    required this.updatedEn,
    required this.updatedTa,
    required this.icon,
  });

  final String referenceId;
  final String serviceId;
  final String titleEn;
  final String titleTa;
  final ApplicationStatus status;
  final double progress;
  final String updatedEn;
  final String updatedTa;
  final IconData icon;

  String title(bool isTamil) => isTamil ? titleTa : titleEn;
  String updated(bool isTamil) => isTamil ? updatedTa : updatedEn;

  ServiceApplication copyWith({
    ApplicationStatus? status,
    double? progress,
    String? updatedEn,
    String? updatedTa,
  }) {
    return ServiceApplication(
      referenceId: referenceId,
      serviceId: serviceId,
      titleEn: titleEn,
      titleTa: titleTa,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      updatedEn: updatedEn ?? this.updatedEn,
      updatedTa: updatedTa ?? this.updatedTa,
      icon: icon,
    );
  }

  Map<String, dynamic> toJson() => {
        'referenceId': referenceId,
        'serviceId': serviceId,
        'titleEn': titleEn,
        'titleTa': titleTa,
        'status': status.name,
        'progress': progress,
        'updatedEn': updatedEn,
        'updatedTa': updatedTa,
      };

  static ServiceApplication fromJson(
    Map<String, dynamic> json, {
    required IconData icon,
  }) {
    final statusName = json['status'] as String? ?? 'submitted';
    final status = ApplicationStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => ApplicationStatus.submitted,
    );
    return ServiceApplication(
      referenceId: json['referenceId'] as String? ?? '',
      serviceId: json['serviceId'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? '',
      titleTa: json['titleTa'] as String? ?? '',
      status: status,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.2,
      updatedEn: json['updatedEn'] as String? ?? '',
      updatedTa: json['updatedTa'] as String? ?? '',
      icon: icon,
    );
  }
}
