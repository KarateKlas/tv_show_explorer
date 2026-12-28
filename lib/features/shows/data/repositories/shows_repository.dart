import 'package:dio/dio.dart';
import 'package:tv_show_explorer/core/network/app_exception.dart';
import 'package:tv_show_explorer/features/shows/data/models/show.dart';

abstract interface class ShowsRepository {
  Future<List<Show>> getShows({int page = 0});
  Future<List<Show>> searchShows(String query);
}

class TvMazeShowsRepository implements ShowsRepository {
  TvMazeShowsRepository({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.tvmaze.com',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio _dio;
  CancelToken? _searchCancelToken;

  @override
  Future<List<Show>> getShows({int page = 0}) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/shows',
        queryParameters: {'page': page},
      );

      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(Show.fromJson)
          .toList();
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (_) {
      throw const AppException('Something went wrong. Please try again.');
    }
  }

  @override
  Future<List<Show>> searchShows(String query) async {
    _searchCancelToken?.cancel('Superseded by a newer search');
    final cancelToken = CancelToken();
    _searchCancelToken = cancelToken;

    try {
      final response = await _dio.get<List<dynamic>>(
        '/search/shows',
        queryParameters: {'q': query},
        cancelToken: cancelToken,
      );

      final data = response.data ?? const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map((item) => item['show'])
          .whereType<Map<String, dynamic>>()
          .map(Show.fromJson)
          .toList();
    } on DioException catch (e) {
      throw _mapDioException(e);
    } catch (_) {
      throw const AppException('Something went wrong. Please try again.');
    }
  }

  AppException _mapDioException(DioException e) {
    return switch (e.type) {
      DioExceptionType.cancel => const AppException(
          'Request was cancelled.',
          isCancelled: true,
        ),
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout =>
        const AppException('The request timed out. Please try again.'),
      DioExceptionType.connectionError => const AppException(
          'No internet connection. Please check your network.',
        ),
      DioExceptionType.badResponse => const AppException(
          'The server returned an unexpected error.',
        ),
      DioExceptionType.badCertificate ||
      DioExceptionType.unknown =>
        const AppException('Something went wrong. Please try again.'),
    };
  }
}
