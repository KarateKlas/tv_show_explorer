# TV Show Explorer

A small Flutter app built against the public [TVMaze API](https://www.tvmaze.com/api).

## Features

- Browse TV shows with poster, title, rating, and genres
- Live search with 350 ms debounce and cancellation of outdated requests
- Sort shows (default, highest rated, A-Z) and filter by genre from the AppBar
- Detail view with description, genres, rating, premiere date, and broadcast status info
- `FadeSlideRoute` page transition combined with a `Hero` poster animation
- Error handling with retry support

## Running the App

```bash
flutter pub get
flutter run          # or: flutter run -d web-server
flutter analyze
flutter test
```

## Notes on Architecture

The code is organized feature-first (`lib/features/shows/` and `lib/core/`) following a simple `UI -> Cubit -> Repository -> API` setup:

- **State management (`flutter_bloc` / `Cubit` + `equatable`):** Keeps the data flow predictable and easy to test without needing event classes like full BLoC. Riverpod or `ChangeNotifier` would also work fine here.
- **Networking (`dio` + `AppException`):** Used `dio` over `http` mainly for timeouts and `CancelToken` on search requests. Network errors are mapped to `AppException` inside `ShowsRepository` so the UI doesn't depend on `dio`.
- **Model (`Show.fromJson`):** Written manually with null checks and HTML stripping for summaries to skip `build_runner` setup for a single model. For a larger app I'd look at `freezed` and `json_serializable`.
- **Navigation:** Built-in `Navigator` with a small custom `PageRouteBuilder` (`FadeSlideRoute`) felt cleaner than bringing in `go_router` for two screens.
- **Tests (`mocktail` + `bloc_test`):** 19 unit, Cubit, and widget tests covering parsing, repository error mapping, search/sort/filter behavior, and UI navigation.

## Ideas for Next Steps

- Pagination using `/shows?page=N`
- Persisted favorites with `shared_preferences` or `drift`
- Episodes or cast in the detail view, plus disk caching for posters (`cached_network_image`)
