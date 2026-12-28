import 'package:flutter_test/flutter_test.dart';
import 'package:tv_show_explorer/features/shows/data/models/show.dart';

void main() {
  group('Show.fromJson', () {
    test('parses a complete TVMaze show and strips HTML from summary', () {
      final json = <String, dynamic>{
        'id': 169,
        'name': 'Breaking Bad',
        'summary': '<p>A <b>chemistry</b> teacher &amp; crime drama.</p>',
        'genres': ['Drama', 'Crime', 'Thriller'],
        'rating': {'average': 9.2},
        'premiered': '2008-01-20',
        'status': 'Ended',
        'image': {
          'medium': 'https://example.com/medium.jpg',
          'original': 'https://example.com/original.jpg',
        },
      };

      final show = Show.fromJson(json);

      expect(
        show,
        const Show(
          id: 169,
          name: 'Breaking Bad',
          summary: 'A chemistry teacher & crime drama.',
          genres: ['Drama', 'Crime', 'Thriller'],
          rating: 9.2,
          premiered: '2008-01-20',
          status: 'Ended',
          mediumImageUrl: 'https://example.com/medium.jpg',
          originalImageUrl: 'https://example.com/original.jpg',
        ),
      );
    });

    test('handles integer ratings and missing nullable fields safely', () {
      final json = <String, dynamic>{
        'id': 42,
        'name': 'Minimal Show',
        'summary': null,
        'genres': null,
        'rating': {'average': 8},
        'premiered': null,
        'status': null,
        'image': null,
      };

      final show = Show.fromJson(json);

      expect(show.id, 42);
      expect(show.name, 'Minimal Show');
      expect(show.summary, isNull);
      expect(show.genres, isEmpty);
      expect(show.rating, 8.0);
      expect(show.premiered, isNull);
      expect(show.mediumImageUrl, isNull);
      expect(show.originalImageUrl, isNull);
    });
  });
}
