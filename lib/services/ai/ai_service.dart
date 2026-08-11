import '../../models/summary_result.dart';

/// Abstract AI service interface
abstract class AiService {
  /// Summarize extracted text into a structured SummaryResult
  Future<SummaryResult> summarize(String text);

  /// Check if the service is properly configured
  bool get isConfigured;
}
