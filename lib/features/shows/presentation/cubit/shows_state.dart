import 'package:equatable/equatable.dart';
import 'package:tv_show_explorer/features/shows/data/models/show.dart';

enum ShowsStatus { initial, loading, success, failure }

class ShowsState extends Equatable {
  const ShowsState({
    this.status = ShowsStatus.initial,
    this.shows = const [],
    this.query = '',
    this.errorMessage,
  });

  final ShowsStatus status;
  final List<Show> shows;
  final String query;
  final String? errorMessage;

  ShowsState copyWith({
    ShowsStatus? status,
    List<Show>? shows,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ShowsState(
      status: status ?? this.status,
      shows: shows ?? this.shows,
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, shows, query, errorMessage];
}
