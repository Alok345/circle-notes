import 'dart:convert';
import 'package:dio/dio.dart';
import '../../models/summary_result.dart';
import 'ai_service.dart';

class GeminiAiService implements AiService {
  final String _apiKey;
  late final Dio _dio;

  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  static const String _systemPrompt = '''
You are CircleNote AI, a note-taking assistant. The user has captured text from their screen.
Your task: Summarize the text in HINDI (Devanagari script).

Respond ONLY with valid JSON (no markdown, no explanation):
{
  "title": "Short title in Hindi (max 8 words)",
  "summary": "Detailed summary in Hindi (3-5 sentences)",
  "key_points": ["Point 1 in Hindi", "Point 2 in Hindi", "Point 3 in Hindi"],
  "important_terms": ["Term 1", "Term 2", "Term 3"],
  "category": "One of: Technology, Finance, Health, Education, News, Legal, General",
  "language": "hi"
}

Rules:
- All text fields must be in Hindi (Devanagari)
- important_terms can be English technical terms
- category must be exactly one of the listed options
- Return ONLY the JSON object, nothing else
''';

  GeminiAiService({required String apiKey}) : _apiKey = apiKey {
    _dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
    ));
  }

  @override
  bool get isConfigured => _apiKey.isNotEmpty;

  @override
  Future<SummaryResult> summarize(String text) async {
    if (!isConfigured) {
      throw Exception('Gemini API key not configured');
    }

    if (text.trim().isEmpty) {
      throw Exception('No text to summarize');
    }

    final requestBody = {
      'contents': [
        {
          'parts': [
            {'text': '$_systemPrompt\n\nText to summarize:\n$text'},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.3,
        'maxOutputTokens': 1024,
        'responseMimeType': 'application/json',
      },
    };

    try {
      final response = await _dio.post(
        '$_baseUrl?key=$_apiKey',
        data: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final candidates = data['candidates'] as List<dynamic>;
        if (candidates.isEmpty) {
          throw Exception('No response from Gemini');
        }

        final content = candidates[0]['content']['parts'][0]['text'] as String;
        final jsonStr = _extractJson(content);
        final jsonMap = jsonDecode(jsonStr) as Map<String, dynamic>;
        return SummaryResult.fromJson(jsonMap);
      } else {
        throw Exception('Gemini API error: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout — check your internet');
      } else if (e.response?.statusCode == 400) {
        throw Exception('Invalid API key');
      } else if (e.response?.statusCode == 429) {
        throw Exception('Rate limit exceeded — try again later');
      }
      throw Exception('Network error: ${e.message}');
    } on FormatException {
      throw Exception('Invalid response format from Gemini');
    }
  }

  /// Extract JSON from response (handles markdown code blocks if any)
  String _extractJson(String text) {
    final trimmed = text.trim();
    if (trimmed.startsWith('{')) return trimmed;

    final jsonRegex = RegExp(r'\{[\s\S]*\}');
    final match = jsonRegex.firstMatch(trimmed);
    if (match != null) return match.group(0)!;

    throw FormatException('No JSON found in response: $text');
  }
}
