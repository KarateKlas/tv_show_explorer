import 'package:equatable/equatable.dart';
import 'package:tv_show_explorer/features/shows/data/models/show.dart';

enum ShowsStatus { initial, loading, success, failure }

enum ShowSortOrder { defaultOrder, highestRated, nameAsc }

class ShowsState extends Equatable {
  const ShowsState({
    this.status = ShowsStatus.initial,
    this.shows = const [],
    this.query = '',
    this.sortOrder = ShowSortOrder.defaultOrder,
    this.selectedGenre,
    this.errorMessage,
  });

  final ShowsStatus status;
  final List<Show> shows;
  final String query;
  final ShowSortOrder sortOrder;
  final String? selectedGenre;
  final String? errorMessage;

  List<String> get availableGenres {
    final genres = <String>{};
    for (final show in shows) {
      genres.addAll(show.genres);
    }
    return genres.toList()..sort();
  }

  List<Show> get visibleShows {
    final filtered = selectedGenre == null
        ? List<Show>.of(shows)
        : shows.where((show) => show.genres.contains(selectedGenre)).toList();

    switch (sortOrder) {
      case ShowSortOrder.defaultOrder:
        return filtered;
      case ShowSortOrder.highestRated:
        filtered.sort(
          (a, b) => (b.rating ?? -1).compareTo(a.rating ?? -1),
        );
        return filtered;
      case ShowSortOrder.nameAsc:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        return filtered;
    }
  }

  ShowsState copyWith({
    ShowsStatus? status,
    List<Show>? shows,
    String? query,
    ShowSortOrder? sortOrder,
    String? selectedGenre,
    bool clearGenre = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ShowsState(
      status: status ?? this.status,
      shows: shows ?? this.shows,
      query: query ?? this.query,
      sortOrder: sortOrder ?? this.sortOrder,
      selectedGenre: clearGenre ? null : (selectedGenre ?? this.selectedGenre),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        shows,
        query,
        sortOrder,
        selectedGenre,
        errorMessage,
      ];
}
