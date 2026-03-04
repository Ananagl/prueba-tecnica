import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/summary_entity.dart';

/// Talks to Gemini AI to produce article summaries.
/// Only class in the codebase that touches the AI SDK for summarization.
class SummaryRemoteDataSource {
  final GenerativeModel _model;
  const SummaryRemoteDataSource(this._model);

  /// Sends a structured prompt and parses the response into a [SummaryEntity].
  Future<SummaryEntity> summarize({
    required String title,
    required String content,
  }) async {
    final prompt = '''
Summarize the following news article in 2-3 concise sentences.
Then list 3-5 key points as bullet items, each starting with "• ".

Title: $title

Content:
$content
''';

    final response = await _model.generateContent([Content.text(prompt)]);
    final raw = response.text ?? '';

    // Parse: split on bullet markers to extract key points
    final lines = raw.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    final keyPoints = <String>[];
    final summaryLines = <String>[];

    for (final line in lines) {
      if (line.startsWith('•') || line.startsWith('-') || line.startsWith('*')) {
        // Strip bullet marker and leading whitespace
        keyPoints.add(line.replaceFirst(RegExp(r'^[•\-\*]\s*'), ''));
      } else {
        summaryLines.add(line);
      }
    }

    return SummaryEntity(
      text: summaryLines.join(' '),
      keyPoints: keyPoints,
    );
  }
}
