import '../../data/models/gov_service.dart';

/// Shared search helper matching schemes by name, category, department, and keywords.
abstract final class SchemeSearchEngine {
  static List<GovService> search({
    required List<GovService> services,
    required String query,
    ServiceCategory? category,
  }) {
    final normalized = query.trim().toLowerCase();
    final tokens = normalized
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();

    final filtered = services.where((service) {
      if (category != null && service.category != category) {
        return false;
      }
      if (tokens.isEmpty) return true;

      final searchableText = _buildSearchableText(service);
      return tokens.every(searchableText.contains);
    }).toList();

    if (tokens.isEmpty) return filtered;

    filtered.sort((a, b) {
      final scoreA = _relevanceScore(a, normalized);
      final scoreB = _relevanceScore(b, normalized);
      return scoreB.compareTo(scoreA);
    });
    return filtered;
  }

  static String _buildSearchableText(GovService service) {
    return [
      service.titleEn,
      service.titleTa,
      service.subtitleEn,
      service.subtitleTa,
      service.departmentEn,
      service.departmentTa,
      service.eligibilityEn,
      service.eligibilityTa,
      service.category.name,
      service.category.label(false),
      service.category.label(true),
      ...service.keywordsEn,
      ...service.keywordsTa,
    ].join(' ').toLowerCase();
  }

  static int _relevanceScore(GovService service, String query) {
    var score = 0;
    if (service.titleEn.toLowerCase().contains(query) ||
        service.titleTa.toLowerCase().contains(query)) {
      score += 4;
    }
    if (service.category.label(false).toLowerCase().contains(query) ||
        service.category.label(true).toLowerCase().contains(query)) {
      score += 3;
    }
    if (service.departmentEn.toLowerCase().contains(query) ||
        service.departmentTa.toLowerCase().contains(query)) {
      score += 2;
    }
    if (service.keywordsEn.any((k) => k.toLowerCase().contains(query)) ||
        service.keywordsTa.any((k) => k.toLowerCase().contains(query))) {
      score += 1;
    }
    return score;
  }
}
