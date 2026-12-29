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
      summary: 'A chemistry teacher turns to making meth.',
      rating: 9.2,
      genres: ['Drama', 'Crime'],
      premiered: '2008-01-20',
      status: 'Ended',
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

  testWidgets('navigates to ShowDetailPage when tapping a show card',
      (tester) async {
    when(() => mockRepository.getShows()).thenAnswer((_) async => sampleShows);

    await tester.pumpWidget(
      TvShowExplorerApp(showsRepository: mockRepository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Breaking Bad'));
    await tester.pumpAndSettle();

    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('A chemistry teacher turns to making meth.'), findsOneWidget);
    expect(find.text('9.2 / 10'), findsOneWidget);
    expect(find.text('Premiered 2008-01-20'), findsOneWidget);
    expect(find.text('Drama'), findsOneWidget);
    expect(find.text('Crime'), findsOneWidget);

    await tester.tap(find.text('Ended'));
    await tester.pumpAndSettle();

    expect(
      find.text('This show has concluded and no new episodes are planned.'),
      findsOneWidget,
    );

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(
      find.text('This show has concluded and no new episodes are planned.'),
      findsNothing,
    );
  });

  testWidgets('filters by genre menu and sorts via sort menu', (tester) async {
    when(() => mockRepository.getShows()).thenAnswer((_) async => sampleShows);

    await tester.pumpWidget(
      TvShowExplorerApp(showsRepository: mockRepository),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter by genre'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crime'));
    await tester.pumpAndSettle();

    expect(find.text('Genre: Crime'), findsOneWidget);
    expect(find.text('Breaking Bad'), findsOneWidget);
    expect(find.text('Dark'), findsNothing);

    await tester.tap(find.byTooltip('Clear genre filter'));
    await tester.pumpAndSettle();

    expect(find.text('Genre: Crime'), findsNothing);
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.byTooltip('Sort shows'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Highest rated'));
    await tester.pumpAndSettle();

    final breakingBadTop = tester.getTopLeft(find.text('Breaking Bad')).dy;
    final darkTop = tester.getTopLeft(find.text('Dark')).dy;
    expect(breakingBadTop, lessThan(darkTop));
  });
}
