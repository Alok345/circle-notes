import 'dart:convert';

/// Structured AI summary result from Gemini
class SummaryResult {
  final String title;
  final String summary;
  final List<String> keyPoints;
  final List<String> importantTerms;
  final String category;
  final String language;

  const SummaryResult({
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.importantTerms,
    required this.category,
    this.language = 'hi',
  });

  factory SummaryResult.fromJson(Map<String, dynamic> json) {
    return SummaryResult(
      title: json['title'] as String? ?? 'अनामांकित नोट',
      summary: json['summary'] as String? ?? '',
      keyPoints: (json['key_points'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      importantTerms: (json['important_terms'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      category: json['category'] as String? ?? 'General',
      language: json['language'] as String? ?? 'hi',
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'summary': summary,
        'key_points': keyPoints,
        'important_terms': importantTerms,
        'category': category,
        'language': language,
      };

  String get keyPointsJson => jsonEncode(keyPoints);
  String get importantTermsJson => jsonEncode(importantTerms);

  static List<String> decodeJsonList(String json) {
    try {
      return (jsonDecode(json) as List<dynamic>)
          .map((e) => e.toString())
          .toList();
    } catch (_) {
      return [];
    }
  }
}
