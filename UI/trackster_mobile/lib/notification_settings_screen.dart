import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/models/notification.dart';
import 'package:trackster_mobile/providers/notification_provider.dart';
import 'package:trackster_mobile/providers/settings_provider.dart';
import 'package:trackster_mobile/push_notifications.dart';

const _headerColor = Color(0xFF81689D);
const _sectionColor = Color(0xFFAE90CF);
const _spacerColor = Color(0xFFB4A7C6);
const _labelColor = Color(0xFF2A3580);
final _dividerColor = Colors.white.withValues(alpha: 0.6);

class NotificationSettingsScreen extends StatefulWidget {
  final void Function(PermissionOutcome outcome, String message) onDenied;

  const NotificationSettingsScreen({super.key, required this.onDenied});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  List<NotificationSetting> _settings = [];
  bool _isLoading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _failed = false;
    });

    try {
      final settings = await context.read<NotificationProvider>().getSettings();
      if (!mounted) return;
      setState(() {
        _settings = settings;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _failed = true;
      });
    }
  }

  Future<void> _setPhoneEnabled(bool enabled) async {
    final settings = context.read<SettingsProvider>();
    final notifications = context.read<NotificationProvider>();
    final message = context.l10n.notificationsDenied;

    final outcome = await settings.setNotificationsEnabled(enabled);
    await PushNotifications.sync(notifications, settings.notificationsEnabled);
    widget.onDenied(outcome, message);
  }

  Future<void> _update(
    NotificationSetting setting, {
    bool? push,
    bool? email,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final failedMessage = context.l10n.errorSaveFailed;
    final previous = NotificationSetting.fromJson(setting.toJson());

    setState(() {
      if (push != null) setting.push_enabled = push;
      if (email != null) setting.email_enabled = email;
    });

    try {
      final saved = await context.read<NotificationProvider>().updateSettings([
        setting,
      ]);
      if (!mounted) return;
      setState(() {
        _settings = saved;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        setting.push_enabled = previous.push_enabled;
        setting.email_enabled = previous.email_enabled;
      });
      messenger.showSnackBar(SnackBar(content: Text(failedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phoneEnabled = context.watch<SettingsProvider>().notificationsEnabled;

    return Scaffold(
      backgroundColor: _sectionColor,
      appBar: AppBar(
        backgroundColor: _headerColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          l10n.notifications,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: _dividerColor)),
            ),
            child: SwitchListTile(
              title: Text(
                l10n.allowNotifications,
                style: const TextStyle(color: _labelColor, fontSize: 15),
              ),
              subtitle: Text(
                l10n.notificationsHint,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              value: phoneEnabled,
              onChanged: _setPhoneEnabled,
              activeThumbColor: Colors.white,
              activeTrackColor: Colors.white54,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: Colors.white24,
            ),
          ),
          if (!phoneEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                l10n.phoneNotificationsOff,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          const SizedBox(height: 16),
          Container(height: 28, color: _spacerColor),
          ..._buildTypes(),
        ],
      ),
    );
  }

  List<Widget> _buildTypes() {
    final l10n = context.l10n;

    if (_isLoading) {
      return const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        ),
      ];
    }

    if (_failed) {
      return [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                l10n.notificationSettingsFailed,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              TextButton(
                onPressed: _fetchData,
                child: Text(
                  l10n.tryAgain,
                  style: const TextStyle(color: _labelColor),
                ),
              ),
            ],
          ),
        ),
      ];
    }

    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.notificationTypesHint,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            _columnHeader(l10n.push),
            _columnHeader(l10n.email),
          ],
        ),
      ),
      for (final setting in _settings) _buildTypeRow(setting),
    ];
  }

  Widget _columnHeader(String text) {
    return SizedBox(
      width: 60,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: _labelColor,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTypeRow(NotificationSetting setting) {
    final (label, hint) = notificationTypeLabel(context.l10n, setting.code);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _dividerColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: _labelColor, fontSize: 15),
                ),
                if (hint.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          _switch(
            value: setting.push_enabled,
            onChanged: (value) => _update(setting, push: value),
          ),
          // Password changes are always emailed, so that switch stays on
          _switch(
            value: setting.email_enabled || setting.email_required,
            onChanged: setting.email_required
                ? null
                : (value) => _update(setting, email: value),
            tooltip: setting.email_required ? context.l10n.alwaysEmailed : null,
          ),
        ],
      ),
    );
  }

  Widget _switch({
    required bool value,
    required ValueChanged<bool>? onChanged,
    String? tooltip,
  }) {
    final control = SizedBox(
      width: 60,
      child: Transform.scale(
        scale: 0.7,
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: Colors.white54,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: Colors.white24,
        ),
      ),
    );
    return tooltip == null
        ? control
        : Tooltip(message: tooltip, child: control);
  }
}
