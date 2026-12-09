import 'package:json_annotation/json_annotation.dart';

part 'notification.g.dart';

class NotificationTypes {
  static const news = 'news';
  static const newFollower = 'new_follower';
  static const reviewLiked = 'review_liked';
  static const reviewApproved = 'review_approved';
  static const reviewRejected = 'review_rejected';
  static const watchlistRelease = 'watchlist_release';
  static const passwordChanged = 'password_changed';
}

Object? _typeCode(Map json, String key) {
  final type = json[key];
  return type is Map ? type['code'] : type;
}

@JsonSerializable()
class AppNotification {
  int notification_id;
  String title;
  String message;
  // The type's code (one of NotificationTypes), read from the type row the
  // API sends: {"notification_type_id": 2, "code": "new_follower"}
  @JsonKey(readValue: _typeCode)
  String notification_type;
  bool is_read;
  int? media_id;
  int? from_user_id;
  DateTime? scheduled_time;

  AppNotification({
    this.notification_id = 0,
    this.title = '',
    this.message = '',
    this.notification_type = '',
    this.is_read = false,
    this.media_id,
    this.from_user_id,
    this.scheduled_time,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);
  Map<String, dynamic> toJson() => _$AppNotificationToJson(this);
}

// One row of the notification settings: push (which also means the Notifications screen) and email
@JsonSerializable()
class NotificationSetting {
  int notification_type_id;
  String code;
  bool push_enabled;
  bool email_enabled;
  // Password changes are always emailed
  bool email_required;

  NotificationSetting({
    this.notification_type_id = 0,
    this.code = '',
    this.push_enabled = true,
    this.email_enabled = false,
    this.email_required = false,
  });

  factory NotificationSetting.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationSettingToJson(this);
}
