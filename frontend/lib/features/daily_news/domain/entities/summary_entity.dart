import 'package:equatable/equatable.dart';

/// Represents an AI-generated summary of a news article.
/// Pure Dart — no Flutter dependencies (domain layer rule).
class SummaryEntity extends Equatable {
  /// The full summarized text (2-3 sentences).
  final String text;

  /// Extracted key points as bullet items.
  final List<String> keyPoints;

  const SummaryEntity({
    required this.text,
    this.keyPoints = const [],
  });

  @override
  List<Object?> get props => [text, keyPoints];
}
