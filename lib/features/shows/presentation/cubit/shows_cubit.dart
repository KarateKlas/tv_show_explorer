import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tv_show_explorer/core/network/app_exception.dart';
import 'package:tv_show_explorer/features/shows/data/repositories/shows_repository.dart';
import 'package:tv_show_explorer/features/shows/presentation/cubit/shows_state.dart';

class ShowsCubit extends Cubit<ShowsState> {
  ShowsCubit({
    required this._repository,
    this._debounceDuration = const Duration(milliseconds: 350),
  }) : super(const ShowsState());

  final ShowsRepository _repository;
  final Duration _debounceDuration;
  Timer? _debounceTimer;

  Future<void> loadShows() async {
    _debounceTimer?.cancel();
    emit(
      state.copyWith(
        status: ShowsStatus.loading,
        query: '',
        clearGenre: true,
        clearError: true,
      ),
    );

    try {
      final shows = await _repository.getShows();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ShowsStatus.success,
          shows: shows,
          query: '',
        ),
      );
    } on AppException catch (e) {
      if (isClosed || e.isCancelled) return;
      emit(
        state.copyWith(
          status: ShowsStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ShowsStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  void onSearchChanged(String rawQuery) {
    final query = rawQuery.trim();
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      if (state.query.isNotEmpty) {
        loadShows();
      }
      return;
    }

    _debounceTimer = Timer(_debounceDuration, () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    emit(
      state.copyWith(
        status: ShowsStatus.loading,
        query: query,
        clearGenre: true,
        clearError: true,
      ),
    );

    try {
      final shows = await _repository.searchShows(query);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ShowsStatus.success,
          shows: shows,
          query: query,
        ),
      );
    } on AppException catch (e) {
      if (isClosed || e.isCancelled) return;
      emit(
        state.copyWith(
          status: ShowsStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ShowsStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  void setSortOrder(ShowSortOrder sortOrder) {
    emit(state.copyWith(sortOrder: sortOrder));
  }

  void selectGenre(String? genre) {
    if (genre == null || genre == state.selectedGenre) {
      emit(state.copyWith(clearGenre: true));
    } else {
      emit(state.copyWith(selectedGenre: genre));
    }
  }

  Future<void> retry() {
    if (state.query.isEmpty) {
      return loadShows();
    }
    return _performSearch(state.query);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
