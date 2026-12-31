# Television Binge Calculator

Flutter rewrite of the Kotlin app. Search TMDB for TV shows and movies, view cast, streaming providers and estimated binge time.

## Setup

The TMDB API key is supplied at build time, never hard-coded:

```sh
flutter run --dart-define=TMDB_API_KEY=your_key
flutter build apk --debug --dart-define=TMDB_API_KEY=your_key
```

Or export it for a single shell:

```sh
export TMDB_API_KEY=your_key
```

## Architecture

- `lib/home` — search, TV/Movies selector, result grid.
- `lib/details` — show/movie details, season selection, fine-tuning.
- `packages/tvbc_repository` — TMDB client, models, search.

Streaming providers come from TMDB's official `watch/providers` endpoints (US, by TMDB ID), not the retired JustWatch endpoint. Season runtimes are fetched per season because TMDB often returns an empty `episode_run_time` array for TV details.
