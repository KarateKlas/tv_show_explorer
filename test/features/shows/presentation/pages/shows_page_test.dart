import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tv_show_explorer/app.dart';
import 'package:tv_show_explorer/core/network/app_exception.dart';
import 'package:tv_show_explorer/features/shows/data/models/show.dart';
import 'package:tv_show_explorer/features/shows/data/repositories/shows_repository.dart';

class MockShowsRepository extends Mock implements ShowsRepository {}

void main() {
  late MockShowsRepository mockRepository;

  const sampleShows = [
    Show(
      id: 1,
      name: 'Breaking Bad',
      rating: 9.2,
      genres: ['Drama', 'Crime'],
    ),
    Show(
      id: 2,
      name: 'Dark',
      rating: 8.8,
      genres: ['Science-Fiction', 'Thriller'],
    ),
  ];

  setUp(() {
    mockRepository = MockShowsRepository();
  });

  testWidgets('displays list of TV shows when loaded', (tester) async {
    when(() => mockRepository.getShows()).thenAnswer((_) async => sampleShows);

    await tester.pumpWidget(
      TvShowExplorerApp(showsRepository: mockRepository),
    );
    await tester.pumpAndSettle();

    expect(find.text('TV Show Explorer'), findsOneWidget);
    expect(find.text('Breaking Bad'), findsOneWidget);
    expect(find.text('9.2'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
  });

  testWidgets('shows error state and recovers when tapping Try again',
      (tester) async {
    var attempts = 0;
    when(() => mockRepository.getShows()).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) {
        throw const AppException('No internet connection.');
      }
      return sampleShows;
    });

    await tester.pumpWidget(
      TvShowExplorerApp(showsRepository: mockRepository),
    );
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Breaking Bad'), findsOneWidget);
  });

  testWidgets('shows empty state when search returns no matches',
      (tester) async {
    when(() => mockRepository.getShows()).thenAnswer((_) async => sampleShows);
    when(() => mockRepository.searchShows('zzzz'))
        .thenAnswer((_) async => const []);

    await tester.pumpWidget(
      TvShowExplorerApp(showsRepository: mockRepository),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('No shows found for "zzzz".'), findsOneWidget);
  });
}
