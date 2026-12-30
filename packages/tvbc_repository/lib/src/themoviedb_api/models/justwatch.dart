class JustWatchOffer {
  const JustWatchOffer({this.providerId, this.providerName});
  final int? providerId;
  final String? providerName;
}

class JustWatchItem {
  const JustWatchItem({this.title, this.offers, this.scoring});
  final String? title;
  final List<JustWatchOffer>? offers;
  final List<Scoring>? scoring;
}

class Scoring {
  const Scoring({this.providerType, this.value});
  final String? providerType;
  final String? value;
}

class JustWatchResponse {
  const JustWatchResponse({this.items});
  final List<JustWatchItem>? items;

  factory JustWatchResponse.fromJson(Map<String, dynamic> json) =>
      JustWatchResponse(
        items: (json['items'] as List?)?.map((e) {
          final m = e as Map<String, dynamic>;
          return JustWatchItem(
            title: m['title'] as String?,
            offers: (m['offers'] as List?)?.map((o) {
              final om = o as Map<String, dynamic>;
              return JustWatchOffer(
                providerId: om['provider_id'] as int?,
                providerName: om['provider_name'] as String?,
              );
            }).toList(),
            scoring: (m['scoring'] as List?)?.map((s) {
              final sm = s as Map<String, dynamic>;
              return Scoring(
                providerType: sm['provider_type'] as String?,
                value: sm['value']?.toString(),
              );
            }).toList(),
          );
        }).toList(),
      );
}
