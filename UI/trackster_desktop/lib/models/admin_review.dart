import 'package:trackster_desktop/models/admin_user.dart';
import 'package:trackster_desktop/models/media.dart';

// ReviewStatuses ids: a review is Pending until an admin approves or rejects it
class ReviewStatus {
  static const pending = 1;
  static const approved = 2;
  static const rejected = 3;

  static const names = ["Pending", "Approved", "Rejected"];
}

class AdminReview {
  final int id;
  final int rating;
  final String text;
  final DateTime? createdAt;
  final AdminUser? user;
  final Media? media;
  final int statusId;
  final String? moderator;
  final DateTime? reviewedAt;
  final String? rejectionReason;

  AdminReview({
    required this.id,
    required this.rating,
    this.text = "",
    this.createdAt,
    this.user,
    this.media,
    this.statusId = ReviewStatus.pending,
    this.moderator,
    this.reviewedAt,
    this.rejectionReason,
  });

  bool get isPending => statusId == ReviewStatus.pending;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  factory AdminReview.fromJson(Map<String, dynamic> json) => AdminReview(
    id: json['review_id'] as int,
    rating: json['rating'] as int? ?? 0,
    text: json['review_text'] as String? ?? "",
    createdAt: _date(json['created_at']),
    user: json['user'] is Map<String, dynamic>
        ? AdminUser.fromJson(json['user'])
        : null,
    media: json['media'] is Map<String, dynamic>
        ? Media.fromJson(json['media'])
        : null,
    statusId: json['review_status_id'] as int? ?? ReviewStatus.pending,
    moderator: json['moderator_username'] as String?,
    reviewedAt: _date(json['reviewed_at']),
    rejectionReason: json['rejection_reason'] as String?,
  );
}
