import 'package:tvbc_repository/tvbc_repository.dart';

/// Dart port of Kotlin `CalculatorUtils`.
///
/// All functions are pure and take the already-parsed models.
class CalculatorUtils {
  static const String baseImagePath = 'https://image.tmdb.org/t/p/w500';
  static const String baseImagePathLarge = 'https://image.tmdb.org/t/p/w1280';

  static String posterUrl(String? path, {bool large = false}) {
    if (path == null || path.isEmpty) return '';
    return (large ? baseImagePathLarge : baseImagePath) + path;
  }

  static int averageRuntime(List<int>? episodeRunTime) {
    if (episodeRunTime == null || episodeRunTime.isEmpty) return 0;
    final sum = episodeRunTime.fold<int>(0, (a, b) => a + b);
    return sum ~/ episodeRunTime.length;
  }

  static int episodeCountForSeason(TvShowDetails details, int seasonNumber) {
    for (final s in details.seasons ?? []) {
      if (s.seasonNumber == seasonNumber) return s.episodeCount ?? 0;
    }
    return 0;
  }

  static int totalEpisodeCount(TvShowDetails details) {
    var total = 0;
    for (final s in details.seasons ?? []) {
      if ((s.seasonNumber ?? 0) != 0) {
        total = (total + (s.episodeCount ?? 0)).toInt();
      }
    }
    return total;
  }

  /// Kotlin `numberOfSeasons()`: drop a leading "Specials" season (season 0).
  static int numberOfSeasons(TvShowDetails details) {
    final seasons = details.seasons;
    if (seasons == null || seasons.isEmpty) return 0;
    if (seasons.length == 1) return 1;
    final first = seasons.first;
    if (first.name?.toLowerCase().contains('special') == true) {
      return seasons.length - 1;
    }
    return seasons.length;
  }

  static String convertToDaysHoursMins(int totalMinutes) {
    final days = totalMinutes ~/ 1440;
    final rem = totalMinutes - days * 1440;
    final hours = rem ~/ 60;
    final mins = rem - hours * 60;
    return '${days}d ${hours}h ${mins}m';
  }

  static String totalBingeTime(TvShowDetails details) {
    final avg = averageRuntime(details.episodeRunTime);
    return convertToDaysHoursMins(avg * totalEpisodeCount(details));
  }

  static String seasonBingeTime(TvShowDetails details, int seasonNumber) {
    final avg = averageRuntime(details.episodeRunTime);
    return convertToDaysHoursMins(
        avg * episodeCountForSeason(details, seasonNumber));
  }

  static String movieBingeTime(MovieDetails details) =>
      convertToDaysHoursMins(details.runtime ?? 0);

  static String yearFrom(String? date) {
    if (date == null || date.length < 4) return '';
    return date.substring(0, 4);
  }

  static String firstGenre(TvShowDetails details) =>
      details.genres?.isNotEmpty == true
          ? details.genres!.first.name ?? ''
          : '';

  static String firstGenreForMovie(MovieDetails details) =>
      details.genres?.isNotEmpty == true
          ? details.genres!.first.name ?? ''
          : '';

  /// Kotlin `calcFineTuneTime`: commercial presets (30->22, 60->45),
  /// then subtract opening+closing credits per episode, floor at 0.
  static String fineTuneBingeTime({
    required int totalEpisodes,
    required int runtime,
    required int openingCreditTime,
    required int closingCreditTime,
    required bool hasCommercials,
  }) {
    var perEpisode = runtime;
    if (hasCommercials) {
      if (perEpisode == 30) perEpisode = 22;
      if (perEpisode == 60) perEpisode = 45;
    }
    final adjusted = perEpisode - (openingCreditTime + closingCreditTime);
    return convertToDaysHoursMins(
        adjusted.clamp(0, 1 << 30) * totalEpisodes.clamp(0, 1 << 30));
  }

  /// Fine-tune from exact minute totals, preserving commercial presets
  /// (average 30 -> 22, 60 -> 45 per episode) and subtracting credits.
  static String fineTuneFromMinutes({
    required int totalMinutes,
    required int episodeCount,
    required int openingCreditTime,
    required int closingCreditTime,
    required bool hasCommercials,
  }) {
    if (hasCommercials && episodeCount > 0) {
      final avg = totalMinutes ~/ episodeCount;
      if (avg == 30 || avg == 60) {
        final target = avg == 30 ? 22 : 45;
        return convertToDaysHoursMins(
            (target - openingCreditTime - closingCreditTime).clamp(0, 1 << 30) *
                episodeCount);
      }
    }
    final adjusted =
        totalMinutes - (openingCreditTime + closingCreditTime) * episodeCount;
    return convertToDaysHoursMins(adjusted.clamp(0, 1 << 30));
  }

  /// Regular (non-specials) seasons only, preserving actual season numbers.
  static List<Season> regularSeasons(TvShowDetails details) =>
      (details.seasons ?? []).where((s) => (s.seasonNumber ?? 0) != 0).toList();

  /// Sum of episode runtimes for one season, ignoring missing runtimes.
  static int seasonMinutes(SeasonDetails season) => season.episodes
      .where((e) => (e.runtime ?? 0) > 0)
      .fold(0, (sum, e) => sum + (e.runtime ?? 0));

  /// All regular seasons combined from season details.
  static int totalMinutesFromSeasons(List<SeasonDetails> seasons) => seasons
      .where((s) => (s.seasonNumber ?? 0) != 0)
      .fold(0, (sum, s) => sum + seasonMinutes(s));

  static String totalBingeTimeFromMinutes(int minutes) =>
      convertToDaysHoursMins(minutes);

  static int fineTuneMinutesFromMinutes({
    required int totalMinutes,
    required int episodeCount,
    required int openingCreditTime,
    required int closingCreditTime,
    required bool hasCommercials,
  }) {
    if (hasCommercials && episodeCount > 0) {
      final avg = totalMinutes ~/ episodeCount;
      if (avg == 30 || avg == 60) {
        final target = avg == 30 ? 22 : 45;
        return ((target - openingCreditTime - closingCreditTime)
                .clamp(0, 1 << 30) *
            episodeCount);
      }
    }
    return (totalMinutes -
            (openingCreditTime + closingCreditTime) * episodeCount)
        .clamp(0, 1 << 30);
  }

  static int viewingDaysForMinutes(int minutes, int minutesPerDay) {
    if (minutes <= 0 || minutesPerDay <= 0) return 0;
    return (minutes + minutesPerDay - 1) ~/ minutesPerDay;
  }

  static int adjustedMinutesFromState(int? minutes, int? fineTuneMinutes) =>
      fineTuneMinutes ?? minutes ?? 0;

  static int averageFromSeasons(List<SeasonDetails> seasons) {
    var episodes = 0;
    var minutes = 0;
    for (final s in seasons.where((s) => (s.seasonNumber ?? 0) != 0)) {
      for (final e in s.episodes) {
        if ((e.runtime ?? 0) > 0) {
          episodes++;
          minutes += e.runtime!;
        }
      }
    }
    if (episodes == 0) return 0;
    return minutes ~/ episodes;
  }
}
