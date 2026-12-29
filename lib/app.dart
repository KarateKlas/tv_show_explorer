import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tv_show_explorer/features/shows/data/repositories/shows_repository.dart';
import 'package:tv_show_explorer/features/shows/presentation/pages/shows_page.dart';

class TvShowExplorerApp extends StatelessWidget {
  const TvShowExplorerApp({super.key, this.showsRepository});

  final ShowsRepository? showsRepository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ShowsRepository>(
      create: (_) => showsRepository ?? TvMazeShowsRepository(),
      child: MaterialApp(
        title: 'TV Show Explorer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const ShowsPage(),
      ),
    );
  }
}
