import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tv_show_explorer/core/network/app_exception.dart';
import 'package:tv_show_explorer/features/shows/data/repositories/shows_repository.dart';

class MockDio extends Mock implements Dio {}

void main() {
  late MockDio mockDio;
  late TvMazeShowsRepository repository;

  setUp(() {
    mockDio = MockDio();
    repository = TvMazeShowsRepository(dio: mockDio);
  });

  group('TvMazeShowsRepository', () {
    test('getShows returns parsed list of shows', () async {
      when(
        () => mockDio.get<List<dynamic>>(
          '/shows',
          queryParameters: {'page': 0},
        ),
      ).thenAnswer(
        (_) async => Response<List<dynamic>>(
          requestOptions: RequestOptions(path: '/shows'),
          data: [
            {
              'id': 1,
              'name': 'Under the Dome',
              'genres': ['Drama'],
              'rating': {'average': 6.5},
            },
          ],
        ),
      );

      final shows = await repository.getShows();

      expect(shows, hasLength(1));
      expect(shows.first.name, 'Under the Dome');
      expect(shows.first.rating, 6.5);
    });

    test('searchShows extracts nested show objects from search response',
        () async {
      when(
        () => mockDio.get<List<dynamic>>(
          '/search/shows',
          queryParameters: {'q': 'girls'},
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => Response<List<dynamic>>(
          requestOptions: RequestOptions(path: '/search/shows'),
          data: [
            {
              'score': 0.9,
              'show': {
                'id': 139,
                'name': 'Girls',
                'genres': ['Drama', 'Romance'],
              },
            },
          ],
        ),
      );

      final shows = await repository.searchShows('girls');

      expect(shows, hasLength(1));
      expect(shows.first.id, 139);
      expect(shows.first.name, 'Girls');
    });

    test('maps network error to AppException with friendly message', () async {
      when(
        () => mockDio.get<List<dynamic>>(
          '/shows',
          queryParameters: {'page': 0},
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/shows'),
          type: DioExceptionType.connectionError,
        ),
      );

      expect(
        () => repository.getShows(),
        throwsA(
          isA<AppException>()
              .having((e) => e.isCancelled, 'isCancelled', false)
              .having((e) => e.message, 'message', contains('internet')),
        ),
      );
    });

    test('marks cancelled search as isCancelled = true', () async {
      when(
        () => mockDio.get<List<dynamic>>(
          '/search/shows',
          queryParameters: {'q': 'test'},
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/search/shows'),
          type: DioExceptionType.cancel,
        ),
      );

      expect(
        () => repository.searchShows('test'),
        throwsA(
          isA<AppException>().having((e) => e.isCancelled, 'isCancelled', true),
        ),
      );
    });
  });
}
