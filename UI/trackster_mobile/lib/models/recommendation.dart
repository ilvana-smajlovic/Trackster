import 'package:trackster_mobile/l10n/app_localizations.dart';
import 'package:trackster_mobile/models/media.dart';

class Recommendation {
  final Media media;
  final String reason;
  final int? anchorMediaId;
  final String? anchorTitle;
  final int? anchorRating;
  final String? genre;
  final int similarUsers;

  const Recommendation({
    required this.media,
    required this.reason,
    this.anchorMediaId,
    this.anchorTitle,
    this.anchorRating,
    this.genre,
    this.similarUsers = 0,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) => Recommendation(
    media: Media.fromJson(json['media'] as Map<String, dynamic>),
    reason: json['reason'] as String? ?? 'popular',
    anchorMediaId: json['anchor_media_id'] as int?,
    anchorTitle: json['anchor_title'] as String?,
    anchorRating: json['anchor_rating'] as int?,
    genre: json['genre'] as String?,
    similarUsers: json['similar_users'] as int? ?? 0,
  );

  String explain(AppLocalizations l10n) {
    final title = anchorTitle;
    switch (reason) {
      case 'because_favorited':
        if (title != null) return l10n.reasonBecauseFavorited(title);
      case 'because_watched':
        if (title != null) return l10n.reasonBecauseWatched(title);
      case 'because_rated':
        if (title != null && anchorRating != null) {
          return l10n.reasonBecauseRated(title, anchorRating!);
        }
      case 'because_watchlisted':
        if (title != null) return l10n.reasonBecauseWatchlisted(title);
      case 'top_genre':
        if (genre != null) return l10n.reasonTopGenre(genre!);
      case 'preferred_genre':
        if (genre != null) return l10n.reasonPreferredGenre(genre!);
      case 'similar_users':
        if (similarUsers > 0) return l10n.reasonSimilarUsers(similarUsers);
    }
    // Anything missing its details, or a reason this version doesn't know
    return similarUsers > 0 && reason != 'popular'
        ? l10n.reasonSimilarUsers(similarUsers)
        : l10n.reasonPopular;
  }
}

class SimilarMedia {
  final Media media;
  final List<String> sharedGenres;
  final List<String> sharedTags;
  final int popularity;

  const SimilarMedia({
    required this.media,
    this.sharedGenres = const [],
    this.sharedTags = const [],
    this.popularity = 0,
  });

  factory SimilarMedia.fromJson(Map<String, dynamic> json) => SimilarMedia(
    media: Media.fromJson(json['media'] as Map<String, dynamic>),
    sharedGenres: (json['shared_genres'] as List? ?? []).cast<String>(),
    sharedTags: (json['shared_tags'] as List? ?? []).cast<String>(),
    popularity: json['popularity'] as int? ?? 0,
  );

  // e.g. "Shares Action, Sci-Fi, time travel": tags first, as they say more
  String explain(AppLocalizations l10n) =>
      l10n.similarReasonShares([...sharedTags, ...sharedGenres].join(', '));
}
