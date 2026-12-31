class WatchProviderOffer {
  const WatchProviderOffer({
    this.providerId,
    this.providerName,
    this.logoPath,
    this.displayPriority,
  });
  final int? providerId;
  final String? providerName;
  final String? logoPath;
  final int? displayPriority;
}

class WatchProviders {
  const WatchProviders({
    this.id,
    this.link,
    this.flatrate = const [],
    this.free = const [],
    this.ads = const [],
    this.rent = const [],
    this.buy = const [],
  });
  final int? id;
  final String? link;
  final List<WatchProviderOffer> flatrate;
  final List<WatchProviderOffer> free;
  final List<WatchProviderOffer> ads;
  final List<WatchProviderOffer> rent;
  final List<WatchProviderOffer> buy;

  bool get isEmpty =>
      flatrate.isEmpty && free.isEmpty && ads.isEmpty && rent.isEmpty && buy.isEmpty;

  factory WatchProviders.fromJson(Map<String, dynamic> json) {
    final results = json['results'] as Map<String, dynamic>?;
    final us = results?['US'] as Map<String, dynamic>?;
    List<WatchProviderOffer> parse(String key) {
      final list = us?[key] as List?;
      if (list == null) return const [];
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        return WatchProviderOffer(
          providerId: m['provider_id'] as int?,
          providerName: m['provider_name'] as String?,
          logoPath: m['logo_path'] as String?,
          displayPriority: m['display_priority'] as int?,
        );
      }).toList();
    }
    return WatchProviders(
      id: json['id'] as int?,
      link: us?['link'] as String?,
      flatrate: parse('flatrate'),
      free: parse('free'),
      ads: parse('ads'),
      rent: parse('rent'),
      buy: parse('buy'),
    );
  }
}

class EpisodeRuntime {
  const EpisodeRuntime({this.episodeNumber, this.runtime, this.name});
  final String? name;
  final int? episodeNumber;
  final int? runtime;
}

class SeasonDetails {
  const SeasonDetails({this.seasonNumber, this.episodes = const []});
  final int? seasonNumber;
  final List<EpisodeRuntime> episodes;

  factory SeasonDetails.fromJson(Map<String, dynamic> json) {
    final episodes = (json['episodes'] as List? ?? []).map((e) {
      final m = e as Map<String, dynamic>;
      return EpisodeRuntime(
        episodeNumber: m['episode_number'] as int?,
        name: m['name'] as String?,
        runtime: (m['runtime'] as num?)?.toInt(),
      );
    }).toList();
    return SeasonDetails(
      seasonNumber: json['season_number'] as int?,
      episodes: episodes,
    );
  }
}
