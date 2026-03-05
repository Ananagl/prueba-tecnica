import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:news_app_clean_architecture/core/constants/constants.dart';
import 'package:news_app_clean_architecture/features/daily_news/domain/entities/summary_entity.dart';

/// Talks to OpenAI (ChatGPT) to produce article summaries.
/// Uses the REST Chat Completions API directly via http.
class SummaryRemoteDataSource {
  final http.Client _client;
  const SummaryRemoteDataSource(this._client);

  /// Sends a structured prompt and parses the response into a [SummaryEntity].
  Future<SummaryEntity> summarize({
    required String title,
    required String content,
  }) async {
    final prompt =
        '''
Summarize the following news article in 2-3 concise sentences.
Then list 3-5 key points as bullet items, each starting with "• ".

Title: $title

Content:
$content
''';

    final url = Uri.parse(openAiBaseUrl);

    final response = await _client.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $openAiApiKey',
      },
      body: jsonEncode({
        'model': openAiModel,
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a helpful assistant that summarizes news articles concisely.',
          },
          {'role': 'user', 'content': prompt},
        ],
        'temperature': 0.3,
        'max_tokens': 500,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'OpenAI API error ${response.statusCode}: ${response.body}',
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = json['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw Exception('OpenAI returned no choices');
    }

    final raw = choices[0]['message']['content'] as String;

    return _parseResponse(raw);
  }

  SummaryEntity _parseResponse(String raw) {
    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final keyPoints = <String>[];
    final summaryLines = <String>[];

    for (final line in lines) {
      if (line.startsWith('•') ||
          line.startsWith('-') ||
          line.startsWith('*')) {
        keyPoints.add(line.replaceFirst(RegExp(r'^[•\-\*]\s*'), ''));
      } else {
        summaryLines.add(line);
      }
    }

    return SummaryEntity(text: summaryLines.join(' '), keyPoints: keyPoints);
  }
}
