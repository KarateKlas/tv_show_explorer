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
  static const _allGenresValue = '';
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
        actions: [
          BlocBuilder<ShowsCubit, ShowsState>(
            builder: (context, state) {
              final genres = state.availableGenres;
              if (genres.isEmpty) return const SizedBox.shrink();

              return PopupMenuButton<String>(
                tooltip: 'Filter by genre',
                icon: Icon(
                  Icons.filter_list_rounded,
                  color: state.selectedGenre != null
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                onSelected: (value) {
                  context
                      .read<ShowsCubit>()
                      .selectGenre(value == _allGenresValue ? null : value);
                },
                itemBuilder: (context) => [
                  _checkMenuItem(
                    value: _allGenresValue,
                    label: 'All genres',
                    selected: state.selectedGenre == null,
                  ),
                  for (final genre in genres)
                    _checkMenuItem(
                      value: genre,
                      label: genre,
                      selected: state.selectedGenre == genre,
                    ),
                ],
              );
            },
          ),
          BlocBuilder<ShowsCubit, ShowsState>(
            buildWhen: (prev, curr) => prev.sortOrder != curr.sortOrder,
            builder: (context, state) {
              return PopupMenuButton<ShowSortOrder>(
                tooltip: 'Sort shows',
                icon: Icon(
                  Icons.sort_rounded,
                  color: state.sortOrder != ShowSortOrder.defaultOrder
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                onSelected: (order) =>
                    context.read<ShowsCubit>().setSortOrder(order),
                itemBuilder: (context) => [
                  _checkMenuItem(
                    value: ShowSortOrder.defaultOrder,
                    label: 'Default order',
                    selected: state.sortOrder == ShowSortOrder.defaultOrder,
                  ),
                  _checkMenuItem(
                    value: ShowSortOrder.highestRated,
                    label: 'Highest rated',
                    selected: state.sortOrder == ShowSortOrder.highestRated,
                  ),
                  _checkMenuItem(
                    value: ShowSortOrder.nameAsc,
                    label: 'Name (A–Z)',
                    selected: state.sortOrder == ShowSortOrder.nameAsc,
                  ),
                ],
              );
            },
          ),
        ],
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
            BlocBuilder<ShowsCubit, ShowsState>(
              buildWhen: (prev, curr) =>
                  prev.selectedGenre != curr.selectedGenre,
              builder: (context, state) {
                if (state.selectedGenre == null) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      label: Text('Genre: ${state.selectedGenre}'),
                      deleteButtonTooltipMessage: 'Clear genre filter',
                      onDeleted: () =>
                          context.read<ShowsCubit>().selectGenre(null),
                    ),
                  ),
                );
              },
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

  PopupMenuItem<T> _checkMenuItem<T>({
    required T value,
    required String label,
    required bool selected,
  }) {
    return PopupMenuItem<T>(
      value: value,
      child: Row(
        children: [
          Icon(
            selected ? Icons.check_rounded : Icons.circle_outlined,
            size: 18,
          ),
          const SizedBox(width: 10),
          Text(label),
        ],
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
        final visibleShows = state.visibleShows;
        if (visibleShows.isEmpty) {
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
                    state.selectedGenre != null
                        ? 'No shows found in "${state.selectedGenre}".'
                        : state.query.isEmpty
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
            itemCount: visibleShows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final show = visibleShows[index];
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
