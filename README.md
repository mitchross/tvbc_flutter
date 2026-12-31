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

## Plan your evenings

Open a TV show and select all seasons or one season. Set your usual viewing time.

- **Stop at the credits** keeps episodes whole. If an episode cannot fit on any night, the planner shows the time it needs.
- **Stop at the clock** uses the full budget and shows where to pause and resume.
- **Edit week** sets nights off, longer evenings and an optional finish goal.
- **Schedule** lists the episodes for each viewing night, starting from today.

The planner needs complete episode runtimes for the selection. Fine-tuning adjusts each episode before scheduling.
Settings last until you leave the show's details. The app does not track playback.

## Architecture

- `lib/home` — search, TV/Movies selector, result grid.
- `lib/details` — show/movie details, season selection, fine-tuning.
- `packages/tvbc_repository` — TMDB client, models, search.

Streaming providers come from TMDB's official `watch/providers` endpoints (US, by TMDB ID), not the retired JustWatch endpoint. Season runtimes are fetched per season because TMDB often returns an empty `episode_run_time` array for TV details.
