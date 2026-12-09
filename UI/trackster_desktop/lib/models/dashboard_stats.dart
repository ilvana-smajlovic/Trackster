import 'package:trackster_desktop/models/admin_user.dart';

class NamedCount {
  final String name;
  final int count;

  NamedCount(this.name, this.count);

  factory NamedCount.fromJson(Map<String, dynamic> json) =>
      NamedCount(json['name'] as String? ?? "", json['count'] as int? ?? 0);
}

class PopularMedia {
  final int mediaId;
  final String title;
  final String? picture;
  final int userCount;

  PopularMedia(this.mediaId, this.title, this.picture, this.userCount);
}

class AgeGroupStat {
  final String ageGroup;
  final int userCount;
  final int moviesWatched;
  final int tvShowsWatched;

  AgeGroupStat(
    this.ageGroup,
    this.userCount,
    this.moviesWatched,
    this.tvShowsWatched,
  );

  int get totalWatched => moviesWatched + tvShowsWatched;
}

// App-wide numbers for the admin dashboard; users never include admins
class DashboardStats {
  final int userCount;
  final int newUsersLast30Days;
  final int movieCount;
  final int tvShowCount;
  final int reviewCount;
  final int pendingReviewCount;
  final double? averageRating;
  final List<GenreStat> topGenres;
  final List<PopularMedia> popularMedia;
  final List<AgeGroupStat> ageGroups;
  final int usersWithoutBirthDate;
  final List<NamedCount> genders;
  final int usersWithoutGender;
  final int usersWithReviews;
  final List<NamedCount> newUsersByMonth;

  DashboardStats({
    required this.userCount,
    required this.newUsersLast30Days,
    required this.movieCount,
    required this.tvShowCount,
    required this.reviewCount,
    required this.pendingReviewCount,
    required this.averageRating,
    required this.topGenres,
    required this.popularMedia,
    required this.ageGroups,
    required this.usersWithoutBirthDate,
    required this.genders,
    required this.usersWithoutGender,
    required this.usersWithReviews,
    required this.newUsersByMonth,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String key) =>
        (json[key] as List? ?? []).cast<Map<String, dynamic>>();
    int count(String key) => json[key] as int? ?? 0;

    return DashboardStats(
      userCount: count('user_count'),
      newUsersLast30Days: count('new_users_last_30_days'),
      movieCount: count('movie_count'),
      tvShowCount: count('tvshow_count'),
      reviewCount: count('review_count'),
      pendingReviewCount: count('pending_review_count'),
      averageRating: (json['average_rating'] as num?)?.toDouble(),
      topGenres: list('top_genres')
          .map(
            (g) => GenreStat(
              g['genre_name'] as String? ?? "",
              g['title_count'] as int? ?? 0,
            ),
          )
          .toList(),
      popularMedia: list('popular_media')
          .map(
            (m) => PopularMedia(
              m['media_id'] as int,
              m['title'] as String? ?? "",
              m['picture'] as String?,
              m['user_count'] as int? ?? 0,
            ),
          )
          .toList(),
      ageGroups: list('age_groups')
          .map(
            (a) => AgeGroupStat(
              a['age_group'] as String? ?? "",
              a['user_count'] as int? ?? 0,
              a['movies_watched'] as int? ?? 0,
              a['tvshows_watched'] as int? ?? 0,
            ),
          )
          .toList(),
      usersWithoutBirthDate: count('users_without_birth_date'),
      genders: list('genders').map(NamedCount.fromJson).toList(),
      usersWithoutGender: count('users_without_gender'),
      usersWithReviews: count('users_with_reviews'),
      newUsersByMonth: list('new_users_by_month')
          .map(NamedCount.fromJson)
          .toList(),
    );
  }
}
