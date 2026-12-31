import 'dart:math' as math;

typedef Episode = ({int season, int number, String? name, int minutes});
typedef Segment = ({Episode episode, int from, int to});
typedef Evening = ({DateTime date, int minutes, List<Segment> segments});

class EveningPlan {
  const EveningPlan(this.nights, {this.blockedBy});

  final List<Evening> nights;
  final Episode? blockedBy;

  DateTime? get finish =>
      blockedBy == null && nights.isNotEmpty ? nights.last.date : null;

  /// The cursor never skips an episode. A week with no progress cannot recover.
  static EveningPlan build(
    List<Episode> episodes, {
    required DateTime start,
    required int dailyMinutes,
    Map<int, int> overrides = const {},
    required bool whole,
  }) {
    final nights = <Evening>[];
    var index = 0;
    var offset = 0;
    var idle = 0;
    var date = DateTime(start.year, start.month, start.day);
    while (index < episodes.length) {
      final budget = overrides[date.weekday] ?? dailyMinutes;
      var used = 0;
      final segments = <Segment>[];
      while (index < episodes.length && used < budget) {
        final episode = episodes[index];
        final left = episode.minutes - offset;
        if (whole && left > budget - used) break;
        final take = math.min(left, budget - used);
        if (take > 0) {
          segments.add((episode: episode, from: offset, to: offset + take));
          used += take;
          offset += take;
        }
        if (offset >= episode.minutes) {
          offset = 0;
          index++;
        }
      }
      if (used > 0) {
        nights.add((date: date, minutes: used, segments: segments));
        idle = 0;
      } else if (++idle == 7 && index < episodes.length) {
        return EveningPlan(nights, blockedBy: episodes[index]);
      }
      date = DateTime(date.year, date.month, date.day + 1);
    }
    return EveningPlan(nights);
  }
}
