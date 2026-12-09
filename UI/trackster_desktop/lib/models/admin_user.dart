class AdminUser {
  final int id;
  final String username;
  final String? email;
  final String? bio;
  final String? picture;
  final DateTime? createdAt;
  final DateTime? birthDate;
  final String? gender;
  final bool banned;

  AdminUser({
    required this.id,
    required this.username,
    this.email,
    this.bio,
    this.picture,
    this.createdAt,
    this.birthDate,
    this.gender,
    this.banned = false,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) => AdminUser(
    id: json['user_id'] as int,
    username: json['username'] as String? ?? "",
    email: json['email'] as String?,
    bio: json['bio'] as String?,
    picture: json['profile_picture'] as String?,
    createdAt: _date(json['created_at'])?.toLocal(),
    birthDate: _date(json['birth_date']),
    gender:
        (json['gender'] as Map<String, dynamic>?)?['gender_name'] as String?,
    // status is false for banned accounts
    banned: json['status'] == false,
  );

  AdminUser copyWith({bool? banned}) => AdminUser(
    id: id,
    username: username,
    email: email,
    bio: bio,
    picture: picture,
    createdAt: createdAt,
    birthDate: birthDate,
    gender: gender,
    banned: banned ?? this.banned,
  );

  static DateTime? _date(dynamic value) =>
      value is String ? DateTime.tryParse(value) : null;
}

class GenreStat {
  final String name;
  final int titleCount;

  GenreStat(this.name, this.titleCount);
}

class UserStats {
  final int totalMinutes;
  final int movieCount;
  final int tvShowCount;
  final int reviewCount;
  final List<GenreStat> topGenres;

  UserStats({
    required this.totalMinutes,
    required this.movieCount,
    required this.tvShowCount,
    required this.reviewCount,
    required this.topGenres,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) => UserStats(
    totalMinutes: json['total_minutes'] as int? ?? 0,
    movieCount: json['movie_count'] as int? ?? 0,
    tvShowCount: json['tvshow_count'] as int? ?? 0,
    reviewCount: json['review_count'] as int? ?? 0,
    topGenres: (json['top_genres'] as List? ?? [])
        .map(
          (g) => GenreStat(
            g['genre_name'] as String? ?? "",
            g['title_count'] as int? ?? 0,
          ),
        )
        .toList(),
  );
}
