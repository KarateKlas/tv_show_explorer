import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tv_show_explorer/core/navigation/fade_slide_route.dart';
import 'package:tv_show_explorer/features/shows/data/repositories/shows_repository.dart';
import 'package:tv_show_explorer/features/shows/presentation/cubit/shows_cubit.dart';
import 'package:tv_show_explorer/features/shows/presentation/cubit/shows_state.dart';
import 'package:tv_show_explorer/features/shows/presentation/pages/show_detail_page.dart';
import 'package:tv_show_explorer/features/shows/presentation/widgets/show_card.dart';

class ShowsPage extends StatelessWidget {
  const ShowsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ShowsCubit(
        repository: context.read<ShowsRepository>(),
      )..loadShows(),
      child: const _ShowsView(),
    );
  }
}

class _ShowsView extends StatefulWidget {
  const _ShowsView();

  @override
  State<_ShowsView> createState() => _ShowsViewState();
}

class _ShowsViewState extends State<_ShowsView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<ShowsCubit>().onSearchChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TV Show Explorer'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) {
                  setState(() {});
                  context.read<ShowsCubit>().onSearchChanged(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search TV shows...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: _clearSearch,
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<ShowsCubit, ShowsState>(
                builder: (context, state) {
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _buildBody(context, state),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ShowsState state) {
    switch (state.status) {
      case ShowsStatus.initial:
      case ShowsStatus.loading:
        return const Center(
          key: ValueKey('loading'),
          child: CircularProgressIndicator(),
        );

      case ShowsStatus.failure:
        return Center(
          key: const ValueKey('error'),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(
                  state.errorMessage ?? 'Something went wrong.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.read<ShowsCubit>().retry(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ],
            ),
          ),
        );

      case ShowsStatus.success:
        if (state.shows.isEmpty) {
          return Center(
            key: const ValueKey('empty'),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.query.isEmpty
                        ? 'No TV shows available.'
                        : 'No shows found for "${state.query}".',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          key: const ValueKey('list'),
          onRefresh: () => context.read<ShowsCubit>().retry(),
          child: ListView.separated(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: state.shows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final show = state.shows[index];
              return ShowCard(
                show: show,
                onTap: () {
                  Navigator.of(context).push(
                    FadeSlideRoute(page: ShowDetailPage(show: show)),
                  );
                },
              );
            },
          ),
        );
    }
  }
}
