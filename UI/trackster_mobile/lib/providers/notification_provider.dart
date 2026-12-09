import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:http/http.dart' as http;
import 'package:trackster_mobile/models/notification.dart';
import 'package:trackster_mobile/models/search_result.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/base_provider.dart';

class NotificationProvider extends BaseProvider<AppNotification> {
  NotificationProvider() : super("Notification");

  static const pollEvery = Duration(seconds: 30);

  int _unreadCount = 0;
  Timer? _poll;

  int get unreadCount => _unreadCount;

  @override
  AppNotification fromJson(data) {
    return AppNotification.fromJson(data);
  }

  Future<SearchResult<AppNotification>> getMine({
    int page = 0,
    int pageSize = 20,
  }) => getPage("Notification/GetMine", page: page, pageSize: pageSize);

  // Keeps the badge and an open Notifications screen up to date, even without push notifications
  void startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(pollEvery, (_) => _pollOnce());
  }

  Future<void> _pollOnce() async {
    // Logged out: nothing to check until the next login starts it again
    if (AuthProvider.token == null) {
      _poll?.cancel();
      _poll = null;
      return;
    }
    try {
      await refreshUnreadCount();
    } on Exception catch (e) {
      // Offline or the API is down: the badge keeps its last count and the next check tries again
      debugPrint("Couldn't check notifications: $e");
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<int> refreshUnreadCount() async {
    final response = await http.get(
      Uri.parse("${baseUrl}Notification/GetUnreadCount"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    _setUnread(jsonDecode(response.body) as int);
    return _unreadCount;
  }

  Future<void> markRead(int notificationId) async {
    final response = await http.post(
      Uri.parse("${baseUrl}Notification/MarkRead/$notificationId"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    if (_unreadCount > 0) _setUnread(_unreadCount - 1);
  }

  Future<void> markUnread(int notificationId) async {
    final response = await http.post(
      Uri.parse("${baseUrl}Notification/MarkUnread/$notificationId"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    _setUnread(_unreadCount + 1);
  }

  Future<void> markAllRead() async {
    final response = await http.post(
      Uri.parse("${baseUrl}Notification/MarkAllRead"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    _setUnread(0);
  }

  Future<List<NotificationSetting>> getSettings() async {
    final response = await http.get(
      Uri.parse("${baseUrl}Notification/GetSettings"),
      headers: createHeaders(),
    );
    isValidResponse(response);
    return (jsonDecode(response.body) as List)
        .map((item) => NotificationSetting.fromJson(item))
        .toList();
  }

  // Returns the settings as saved, since the API keeps required emails on
  Future<List<NotificationSetting>> updateSettings(
    List<NotificationSetting> settings,
  ) async {
    final response = await http.put(
      Uri.parse("${baseUrl}Notification/UpdateSettings"),
      headers: createHeaders(),
      body: jsonEncode(settings.map((s) => s.toJson()).toList()),
    );
    isValidResponse(response);
    return (jsonDecode(response.body) as List)
        .map((item) => NotificationSetting.fromJson(item))
        .toList();
  }

  Future<void> registerDevice(String token) async {
    final response = await http.post(
      Uri.parse("${baseUrl}Notification/RegisterDevice"),
      headers: createHeaders(),
      body: jsonEncode({'token': token}),
    );
    isValidResponse(response);
  }

  Future<void> unregisterDevice(String token) async {
    final response = await http.post(
      Uri.parse("${baseUrl}Notification/UnregisterDevice"),
      headers: createHeaders(),
      body: jsonEncode({'token': token}),
    );
    isValidResponse(response);
  }

  Future<void> setLanguage(String language) async {
    final uri = Uri.parse("${baseUrl}Notification/SetLanguage")
        .replace(queryParameters: {'language': language});
    final response = await http.put(uri, headers: createHeaders());
    isValidResponse(response);
  }

  void _setUnread(int count) {
    if (count == _unreadCount) return;
    _unreadCount = count;
    notifyListeners();
  }
}
