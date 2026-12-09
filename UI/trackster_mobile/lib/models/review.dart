import 'package:json_annotation/json_annotation.dart';
import 'package:trackster_mobile/models/media.dart';
import 'package:trackster_mobile/models/user.dart';

part 'review.g.dart';

// ReviewStatuses ids: a review is Pending until an admin approves or rejects it
class ReviewStatus {
  static const pending = 1;
  static const approved = 2;
  static const rejected = 3;
}

@JsonSerializable()
class Review {
  int? review_id;
  User? user;
  Media? media;
  int? rating;
  String? review_text;
  int? review_status_id;
  String? rejection_reason;
  DateTime? created_at;
  int? like_count;
  int? dislike_count;
  bool? user_reaction;

  Review({
    this.review_id,
    this.user,
    this.media,
    this.rating,
    this.review_text,
    this.review_status_id,
    this.rejection_reason,
    this.created_at,
    this.like_count,
    this.dislike_count,
    this.user_reaction,
  });

  bool get isPending => review_status_id == ReviewStatus.pending;
  bool get isRejected => review_status_id == ReviewStatus.rejected;

  factory Review.fromJson(Map<String, dynamic> json) => _$ReviewFromJson(json);
  Map<String, dynamic> toJson() => _$ReviewToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Review &&
          runtimeType == other.runtimeType &&
          review_id == other.review_id;

  @override
  int get hashCode => review_id.hashCode;
}
