import 'package:equatable/equatable.dart';

abstract class RemoteArticlesEvent extends Equatable {
  const RemoteArticlesEvent();
  @override
  List<Object?> get props => [];
}

/// Fetch a single category — used when the user manually taps a category chip.
class GetArticles extends RemoteArticlesEvent {
  final String category;
  const GetArticles({this.category = 'general'});
  @override
  List<Object?> get props => [category];
}

/// Fetch the personalized feed — used on home screen init.
/// Loads all preferred categories in parallel, scores, and sorts.
class GetPersonalizedFeed extends RemoteArticlesEvent {
  const GetPersonalizedFeed();
}