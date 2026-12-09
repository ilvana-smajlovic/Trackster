import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:trackster_mobile/providers/base_provider.dart';

class ActivityItem {
  static const watchlist = 'watchlist';
  static const review = 'review';
  static const favorite = 'favorite';

  final String kind;
  final int recordId;
  final int mediaId;
  final String title;
  final String? picture;
  final String mediaType;
  final int releaseYear;
  final DateTime date;
  final String? watchState;
  final int? rating;
  final String? reviewText;
  final String? reviewStatus;
  final String? rejectionReason;
  final int likeCount;
  final int dislikeCount;

  ActivityItem({
    required this.kind,
    required this.recordId,
    required this.mediaId,
    required this.title,
    this.picture,
    required this.mediaType,
    required this.releaseYear,
    required this.date,
    this.watchState,
    this.rating,
    this.reviewText,
    this.reviewStatus,
    this.rejectionReason,
    this.likeCount = 0,
    this.dislikeCount = 0,
  });

  bool get isMovie => mediaType == 'movie';

  factory ActivityItem.fromJson(Map<String, dynamic> json) => ActivityItem(
    kind: json['kind'] as String,
    recordId: json['record_id'] as int,
    mediaId: json['media_id'] as int,
    title: json['title'] as String? ?? '',
    picture: json['picture'] as String?,
    mediaType: json['media_type'] as String? ?? 'movie',
    releaseYear: json['release_year'] as int? ?? 0,
    // Sent in UTC; shown in the phone's time zone
    date: DateTime.parse(json['date'] as String).toLocal(),
    watchState: json['watch_state'] as String?,
    rating: json['rating'] as int?,
    reviewText: json['review_text'] as String?,
    reviewStatus: json['review_status'] as String?,
    rejectionReason: json['rejection_reason'] as String?,
    likeCount: json['like_count'] as int? ?? 0,
    dislikeCount: json['dislike_count'] as int? ?? 0,
  );
}

class ActivityPage {
  final List<ActivityItem> items;
  final int total;

  ActivityPage(this.items, this.total);
}

class ActivityProvider extends BaseProvider<ActivityItem> {
  static const pageSize = 20;

  ActivityProvider() : super("Activity");

  @override
  ActivityItem fromJson(data) => ActivityItem.fromJson(data);

  // [kind] null means everything
  Future<ActivityPage> getMine({
    String? kind,
    String search = '',
    int page = 0,
  }) async {
    final uri = Uri.parse("${baseUrl}Activity/GetMine").replace(
      queryParameters: {
        'kind': ?kind,
        if (search.trim().isNotEmpty) 'search': search.trim(),
        'page': '$page',
        'page_size': '$pageSize',
      },
    );
    final response = await http.get(uri, headers: createHeaders());
    checkResponse(response);
    final data = jsonDecode(response.body);
    return ActivityPage(
      (data['resultList'] as List).map((item) => fromJson(item)).toList(),
      data['count'] as int? ?? 0,
    );
  }

  // The record as it is now, e.g. a review that was approved since
  Future<ActivityItem> getMineById(String kind, int recordId) async {
    final response = await http.get(
      Uri.parse("${baseUrl}Activity/GetMineById/$kind/$recordId"),
      headers: createHeaders(),
    );
    checkResponse(response);
    return fromJson(jsonDecode(response.body));
  }
}
