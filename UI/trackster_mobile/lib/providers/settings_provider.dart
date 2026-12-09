import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' as phone_location;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

// serviceOff: the app may use location, but the phone's location (GPS) is off
enum PermissionOutcome { granted, denied, blocked, serviceOff }

// The phone's permission prompts, separate so tests can run without a phone
class DevicePermissions {
  Future<PermissionOutcome> requestLocation() =>
      _request(Permission.locationWhenInUse);

  Future<PermissionOutcome> requestNotifications() =>
      _request(Permission.notification);

  Future<bool> hasLocation() => _isGranted(Permission.locationWhenInUse);

  Future<bool> hasNotifications() => _isGranted(Permission.notification);

  Future<void> openSettings() => openAppSettings();

  // Apps can't switch the phone's location on themselves
  Future<bool> turnOnLocationService() async {
    try {
      if (await Geolocator.isLocationServiceEnabled()) return true;
      return await phone_location.Location().requestService();
    } catch (error) {
      return false;
    }
  }

  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  Future<PermissionOutcome> _request(Permission permission) async {
    final status = await permission.request();
    if (status.isGranted || status.isLimited) return PermissionOutcome.granted;
    return status.isPermanentlyDenied || status.isRestricted
        ? PermissionOutcome.blocked
        : PermissionOutcome.denied;
  }

  Future<bool> _isGranted(Permission permission) async {
    final status = await permission.status;
    return status.isGranted || status.isLimited;
  }
}

class SettingsProvider with ChangeNotifier {
  static const supportedLanguages = {'en': 'English', 'bs': 'Bosanski'};

  static const _languageKey = 'language';
  static const _locationKey = 'location_enabled';
  static const _notificationsKey = 'notifications_enabled';

  final DevicePermissions _permissions;

  String _language = 'en';
  bool _locationEnabled = false;
  bool _notificationsEnabled = false;

  SettingsProvider({DevicePermissions? permissions})
    : _permissions = permissions ?? DevicePermissions();

  String get language => _language;
  Locale get locale => Locale(_language);
  bool get locationEnabled => _locationEnabled;
  bool get notificationsEnabled => _notificationsEnabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final language = prefs.getString(_languageKey);
    if (supportedLanguages.containsKey(language)) {
      _language = language!;
    }
    _locationEnabled = prefs.getBool(_locationKey) ?? false;
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? false;
    notifyListeners();
  }

  Future<void> refreshPermissions() async {
    if (_locationEnabled && !await _permissions.hasLocation()) {
      await _saveLocation(false);
    }
    if (_notificationsEnabled && !await _permissions.hasNotifications()) {
      await _saveNotifications(false);
    }
  }

  Future<void> setLanguage(String language) async {
    if (!supportedLanguages.containsKey(language)) return;

    _language = language;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
  }

  Future<PermissionOutcome> setLocationEnabled(bool enabled) async {
    var outcome = PermissionOutcome.granted;
    if (enabled) {
      outcome = await _permissions.requestLocation();
      if (outcome == PermissionOutcome.granted &&
          !await _permissions.turnOnLocationService()) {
        outcome = PermissionOutcome.serviceOff;
      }
    }
    await _saveLocation(enabled && outcome == PermissionOutcome.granted);
    return outcome;
  }

  // For features that use location while it's already allowed
  Future<bool> turnOnLocationService() => _permissions.turnOnLocationService();

  Future<void> openLocationSettings() => _permissions.openLocationSettings();

  Future<PermissionOutcome> setNotificationsEnabled(bool enabled) async {
    final outcome = enabled
        ? await _permissions.requestNotifications()
        : PermissionOutcome.granted;
    await _saveNotifications(enabled && outcome == PermissionOutcome.granted);
    return outcome;
  }

  Future<void> openPhoneSettings() => _permissions.openSettings();

  Future<void> _saveLocation(bool enabled) async {
    _locationEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_locationKey, enabled);
  }

  Future<void> _saveNotifications(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
  }
}
