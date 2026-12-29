import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tv_show_explorer/core/network/app_exception.dart';
import 'package:tv_show_explorer/features/shows/data/models/show.dart';
import 'package:tv_show_explorer/features/shows/data/repositories/shows_repository.dart';
import 'package:tv_show_explorer/features/shows/presentation/cubit/shows_cubit.dart';
import 'package:tv_show_explorer/features/shows/presentation/cubit/shows_state.dart';

class MockShowsRepository extends Mock implements ShowsRepository {}

void main() {
  late MockShowsRepository mockRepository;

  const sampleShows = [
    Show(id: 1, name: 'Dark', rating: 8.8, genres: ['Thriller']),
    Show(id: 2, name: 'Breaking Bad', rating: 9.2, genres: ['Drama', 'Crime']),
    Show(id: 3, name: 'Arcane', genres: ['Drama']),
  ];

  setUp(() {
    mockRepository = MockShowsRepository();
  });

  group('ShowsCubit', () {
    blocTest<ShowsCubit, ShowsState>(
      'emits [loading, success] when loadShows succeeds',
      build: () {
        when(() => mockRepository.getShows())
            .thenAnswer((_) async => sampleShows);
        return ShowsCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadShows(),
      expect: () => const [
        ShowsState(status: ShowsStatus.loading),
        ShowsState(status: ShowsStatus.success, shows: sampleShows),
      ],
    );

    blocTest<ShowsCubit, ShowsState>(
      'emits [loading, failure] when loadShows throws AppException',
      build: () {
        when(() => mockRepository.getShows()).thenThrow(
          const AppException('No internet connection.'),
        );
        return ShowsCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadShows(),
      expect: () => const [
        ShowsState(status: ShowsStatus.loading),
        ShowsState(
          status: ShowsStatus.failure,
          errorMessage: 'No internet connection.',
        ),
      ],
    );

    blocTest<ShowsCubit, ShowsState>(
      'debounces search and emits [loading, success] for searchShows',
      build: () {
        when(() => mockRepository.searchShows('breaking'))
            .thenAnswer((_) async => [sampleShows.first]);
        return ShowsCubit(
          repository: mockRepository,
          debounceDuration: const Duration(milliseconds: 50),
        );
      },
      act: (cubit) => cubit.onSearchChanged('breaking'),
      wait: const Duration(milliseconds: 100),
      expect: () => [
        const ShowsState(status: ShowsStatus.loading, query: 'breaking'),
        ShowsState(
          status: ShowsStatus.success,
          shows: [sampleShows.first],
          query: 'breaking',
        ),
      ],
    );

    blocTest<ShowsCubit, ShowsState>(
      'restores default list when search query is cleared',
      build: () {
        when(() => mockRepository.getShows())
            .thenAnswer((_) async => sampleShows);
        return ShowsCubit(repository: mockRepository);
      },
      seed: () => ShowsState(
        status: ShowsStatus.success,
        shows: [sampleShows.first],
        query: 'breaking',
      ),
      act: (cubit) => cubit.onSearchChanged(''),
      expect: () => [
        ShowsState(
          status: ShowsStatus.loading,
          shows: [sampleShows.first],
          query: '',
        ),
        const ShowsState(
          status: ShowsStatus.success,
          shows: sampleShows,
          query: '',
        ),
      ],
    );

    blocTest<ShowsCubit, ShowsState>(
      'ignores cancelled search without emitting failure',
      build: () {
        when(() => mockRepository.searchShows('br')).thenThrow(
          const AppException('Cancelled', isCancelled: true),
        );
        return ShowsCubit(
          repository: mockRepository,
          debounceDuration: const Duration(milliseconds: 20),
        );
      },
      act: (cubit) => cubit.onSearchChanged('br'),
      wait: const Duration(milliseconds: 60),
      expect: () => const [
        ShowsState(status: ShowsStatus.loading, query: 'br'),
      ],
    );

    blocTest<ShowsCubit, ShowsState>(
      'retry re-runs the failed search query',
      build: () {
        when(() => mockRepository.searchShows('dark'))
            .thenAnswer((_) async => [sampleShows.last]);
        return ShowsCubit(repository: mockRepository);
      },
      seed: () => const ShowsState(
        status: ShowsStatus.failure,
        query: 'dark',
        errorMessage: 'Network error',
      ),
      act: (cubit) => cubit.retry(),
      expect: () => [
        const ShowsState(status: ShowsStatus.loading, query: 'dark'),
        ShowsState(
          status: ShowsStatus.success,
          shows: [sampleShows.last],
          query: 'dark',
        ),
      ],
    );

    test('visibleShows sorts by rating (null last) and name A-Z', () {
      const state = ShowsState(
        status: ShowsStatus.success,
        shows: sampleShows,
        sortOrder: ShowSortOrder.highestRated,
      );

      expect(
        state.visibleShows.map((s) => s.name).toList(),
        ['Breaking Bad', 'Dark', 'Arcane'],
      );

      final byName = state.copyWith(sortOrder: ShowSortOrder.nameAsc);
      expect(
        byName.visibleShows.map((s) => s.name).toList(),
        ['Arcane', 'Breaking Bad', 'Dark'],
      );
    });

    blocTest<ShowsCubit, ShowsState>(
      'selectGenre filters shows and toggles off when selected again',
      build: () => ShowsCubit(repository: mockRepository),
      seed: () => const ShowsState(
        status: ShowsStatus.success,
        shows: sampleShows,
      ),
      act: (cubit) {
        cubit.selectGenre('Crime');
        cubit.selectGenre('Crime');
      },
      expect: () => const [
        ShowsState(
          status: ShowsStatus.success,
          shows: sampleShows,
          selectedGenre: 'Crime',
        ),
        ShowsState(
          status: ShowsStatus.success,
          shows: sampleShows,
          selectedGenre: null,
        ),
      ],
    );
  });
}
