// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    AppNotification(
      notification_id: (json['notification_id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      notification_type: _typeCode(json, 'notification_type') as String? ?? '',
      is_read: json['is_read'] as bool? ?? false,
      media_id: (json['media_id'] as num?)?.toInt(),
      from_user_id: (json['from_user_id'] as num?)?.toInt(),
      scheduled_time: json['scheduled_time'] == null
          ? null
          : DateTime.parse(json['scheduled_time'] as String),
    );

Map<String, dynamic> _$AppNotificationToJson(AppNotification instance) =>
    <String, dynamic>{
      'notification_id': instance.notification_id,
      'title': instance.title,
      'message': instance.message,
      'notification_type': instance.notification_type,
      'is_read': instance.is_read,
      'media_id': instance.media_id,
      'from_user_id': instance.from_user_id,
      'scheduled_time': instance.scheduled_time?.toIso8601String(),
    };

NotificationSetting _$NotificationSettingFromJson(Map<String, dynamic> json) =>
    NotificationSetting(
      notification_type_id:
          (json['notification_type_id'] as num?)?.toInt() ?? 0,
      code: json['code'] as String? ?? '',
      push_enabled: json['push_enabled'] as bool? ?? true,
      email_enabled: json['email_enabled'] as bool? ?? false,
      email_required: json['email_required'] as bool? ?? false,
    );

Map<String, dynamic> _$NotificationSettingToJson(
  NotificationSetting instance,
) => <String, dynamic>{
  'notification_type_id': instance.notification_type_id,
  'code': instance.code,
  'push_enabled': instance.push_enabled,
  'email_enabled': instance.email_enabled,
  'email_required': instance.email_required,
};
