class CastMember {
  const CastMember({this.name, this.profilePath, this.character});
  final String? name;
  final String? profilePath;
  final String? character;

  factory CastMember.fromJson(Map<String, dynamic> json) => CastMember(
        name: json['name'] as String?,
        profilePath: json['profile_path'] as String?,
        character: json['character'] as String?,
      );
}

class CastResponse {
  const CastResponse({this.id, this.castList});
  final int? id;
  final List<CastMember>? castList;

  factory CastResponse.fromJson(Map<String, dynamic> json) => CastResponse(
        id: json['id'] as int?,
        castList: (json['cast'] as List?)
            ?.map((e) => CastMember.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
