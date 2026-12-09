import 'package:trackster_mobile/validation.dart';

import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/favourite_genres_screen.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/dialog_title.dart';
import 'package:trackster_mobile/models/gender.dart';
import 'package:trackster_mobile/models/user.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/settings_provider.dart';
import 'package:trackster_mobile/providers/user_provider.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/menu.dart';
import 'package:trackster_mobile/notification_settings_screen.dart';
import 'package:trackster_mobile/providers/notification_provider.dart';
import 'package:trackster_mobile/push_notifications.dart';

const _noGender = -1;

const _headerColor = Color(0xFF81689D);
const _sectionColor = Color(0xFFAE90CF);
const _spacerColor = Color(0xFFB4A7C6);
const _labelColor = Color(0xFF2A3580);
final _dividerColor = Colors.white.withValues(alpha: 0.6);

// The server's messages are in English, so show them in the app's language
String _errorText(AppLocalizations l10n, Object error) {
  final message = error is UserInputException ? error.message : null;
  switch (message) {
    case 'Username must be 3-30 letters, numbers, dots, dashes or underscores':
      return l10n.errorUsernameFormat;
    case 'Username is already taken':
      return l10n.errorUsernameTaken;
    case 'Enter an email address in the format name@example.com':
      return l10n.errorEmailInvalid;
    case 'Email is already in use':
      return l10n.errorEmailTaken;
    case 'Status can be at most 150 characters':
      return l10n.errorStatusLong;
    case 'Current password is incorrect':
      return l10n.errorCurrentPassword;
    case "Passwords don't match":
      return l10n.errorPasswordMatch;
    case 'Password must be at least 8 characters':
      return l10n.errorPasswordShort;
    case 'Picture is too large':
      return l10n.errorPictureLarge;
    case 'Picture must be a JPEG or PNG':
      return l10n.errorPictureType;
    default:
      return l10n.errorSaveFailed;
  }
}

Future<Uint8List?> _pickFromGallery() async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 800,
    maxHeight: 800,
    imageQuality: 85,
  );
  return picked?.readAsBytes();
}

class ProfileScreen extends StatefulWidget {
  final int? user_id;

  // Lets tests supply a picture, since there's no gallery to pick from
  @visibleForTesting
  final Future<Uint8List?> Function()? picturePicker;

  const ProfileScreen([this.user_id, this.picturePicker]);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  bool _isUploadingPicture = false;
  User? user;

  @override
  void initState() {
    super.initState();
    // After this build, as loading notifies the providers' listeners
    Future.microtask(() {
      if (mounted) _fetchData();
    });
    context.read<SettingsProvider>().refreshPermissions();
  }

  void _fetchData() async {
    // Get user from AuthProvider if no user_id is provided
    final userId = widget.user_id ?? AuthProvider.user?.user_id;

    if (userId == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final userProvider = context.read<UserProvider>();
    try {
      final fetchedUser = await userProvider.getUserById(userId);

      setState(() {
        user = fetchedUser;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.failedToLoad('$error'))),
      );
    }
  }

  Future<void> _saveProfile({
    String? username,
    String? email,
    String? bio,
    (DateTime?,)? birthDate,
    (int?,)? genderId,
  }) async {
    final updated = await context.read<UserProvider>().updateMyProfile(
      username: username ?? user!.username ?? '',
      email: email ?? user!.email ?? '',
      bio: bio ?? user!.bio ?? '',
      birthDate: birthDate != null ? birthDate.$1 : user!.birth_date,
      genderId: genderId != null ? genderId.$1 : user!.gender_id,
    );
    if (!mounted) return;
    setState(() {
      user = updated;
    });
  }

  // Shows the error instead of losing the change silently, and what was saved when it worked
  Future<void> _saveOrReport(
    Future<void> Function() save, {
    required String field,
  }) async {
    final l10n = context.l10n;
    try {
      await save();
      if (mounted) _showMessage(l10n.fieldSaved(field));
    } catch (error) {
      if (mounted) {
        _showMessage(l10n.profileSaveFailed(_errorText(l10n, error)));
      }
    }
  }

  Future<void> _editBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: user!.birth_date ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: context.l10n.birthDate,
    );
    if (picked == null || !mounted) return;
    await _saveOrReport(
      () => _saveProfile(birthDate: (picked,)),
      field: context.l10n.birthDate,
    );
  }

  Future<void> _editGender() async {
    final l10n = context.l10n;
    List<Gender> genders;
    try {
      genders = await context.read<UserProvider>().getGenders();
    } catch (error) {
      if (mounted) _showMessage(l10n.gendersLoadFailed);
      return;
    }
    if (!mounted) return;

    // _noGender is "prefer not to say", which clears it
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: DialogTitle(l10n.gender),
        children: [
          for (final g in genders)
            SimpleDialogOption(
              key: Key('gender-${g.gender_id}'),
              onPressed: () => Navigator.pop(context, g.gender_id),
              child: Text(_genderLabel(l10n, g.gender_name)),
            ),
          SimpleDialogOption(
            key: const Key('gender-none'),
            onPressed: () => Navigator.pop(context, _noGender),
            child: Text(l10n.preferNotToSay),
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    await _saveOrReport(
      () => _saveProfile(genderId: (picked == _noGender ? null : picked,)),
      field: l10n.gender,
    );
  }

  static String _genderLabel(AppLocalizations l10n, String? name) {
    switch (name?.toLowerCase()) {
      case 'female':
        return l10n.genderFemale;
      case 'male':
        return l10n.genderMale;
      case 'other':
        return l10n.genderOther;
      default:
        return name ?? '';
    }
  }

  Future<void> _editField({
    required String title,
    required String label,
    required String? value,
    required Future<void> Function(String value) onSave,
    int? maxLength,
    TextInputType? keyboardType,
    String? Function(String value)? validate,
  }) async {
    final l10n = context.l10n;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _EditFieldDialog(
        title: title,
        label: label,
        initialValue: value ?? '',
        maxLength: maxLength,
        keyboardType: keyboardType,
        onSave: onSave,
        validate: validate,
      ),
    );
    if (saved == true && mounted) _showMessage(l10n.fieldSaved(label));
  }

  void _showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: action,
        // Since Flutter 3.29 a snackbar with an action stays until dismissed
        persist: false,
      ),
    );
  }

  // Tells the user why a permission didn't turn on, and where to fix it if the phone won't ask again
  void _reportPermission(PermissionOutcome outcome, String deniedMessage) {
    if (outcome == PermissionOutcome.granted) return;

    final settings = context.read<SettingsProvider>();
    if (outcome == PermissionOutcome.serviceOff) {
      _showMessage(
        context.l10n.locationServiceOff,
        action: SnackBarAction(
          label: context.l10n.openSettings,
          onPressed: settings.openLocationSettings,
        ),
      );
      return;
    }
    _showMessage(
      deniedMessage,
      action: outcome == PermissionOutcome.blocked
          ? SnackBarAction(
              label: context.l10n.openSettings,
              onPressed: settings.openPhoneSettings,
            )
          : null,
    );
  }

  Future<void> _setLocation(bool enabled) async {
    final message = context.l10n.locationDenied;
    final outcome = await context.read<SettingsProvider>().setLocationEnabled(
      enabled,
    );
    if (mounted) _reportPermission(outcome, message);
  }

  Future<void> _changePicture() async {
    final l10n = context.l10n;
    final provider = context.read<UserProvider>();

    final bytes = await (widget.picturePicker ?? _pickFromGallery)();
    if (bytes == null || !mounted) return;

    setState(() {
      _isUploadingPicture = true;
    });

    try {
      final updated = await provider.updateMyPicture(bytes);
      if (!mounted) return;
      setState(() {
        user = updated;
        _isUploadingPicture = false;
      });
      _showMessage(l10n.pictureChanged);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isUploadingPicture = false;
      });
      _showMessage(_errorText(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _headerColor,
      drawer: Menu(),
      appBar: AppBar(
        backgroundColor: _headerColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {
            _scaffoldKey.currentState!.openDrawer();
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : user == null
          ? Center(
              child: Text(
                context.l10n.userNotFound,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 24),
                  Divider(height: 1, thickness: 1, color: _dividerColor),
                  _buildProfileOptions(),
                  const SizedBox(height: 28),
                  _buildSignOut(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildSignOut() {
    final l10n = context.l10n;
    return TextButton.icon(
      key: const Key('sign-out-button'),
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: _signOut,
      icon: const Icon(Icons.logout, size: 20),
      label: Text(l10n.signOut, style: const TextStyle(fontSize: 15)),
    );
  }

  Future<void> _signOut() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutTitle),
        content: Text(l10n.signOutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('confirm-sign-out'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final notifications = context.read<NotificationProvider>();
    final navigator = Navigator.of(context);
    // Stop push notifications to this phone while still signed in
    await PushNotifications.sync(notifications, false);
    await AuthProvider.logout();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  Widget _buildProfileHeader() {
    final picture = profilePictureUrl(user!.profile_picture);
    // Sent in UTC; shown in the phone's time zone
    final joined = user!.created_at?.toLocal();

    return Column(
      children: [
        const SizedBox(height: 8),
        CircleAvatar(
          radius: 50,
          backgroundColor: Colors.white,
          child: CircleAvatar(
            radius: 46,
            backgroundColor: Colors.white,
            backgroundImage: picture != null
                ? NetworkImage(picture, headers: imageHeaders(picture))
                : null,
            child: _isUploadingPicture
                ? const CircularProgressIndicator(color: _headerColor)
                : picture == null
                ? const Icon(Icons.person, size: 60, color: _headerColor)
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user!.username ?? context.l10n.unknown,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        if (joined != null)
          Text(
            context.l10n.joined(DateFormat('dd-MM-yyyy').format(joined)),
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
      ],
    );
  }

  Widget _buildProfileOptions() {
    final l10n = context.l10n;
    final settings = context.watch<SettingsProvider>();

    return Material(
      color: _sectionColor,
      child: Column(
        children: [
          _buildRow(
            _buildLabel(l10n.usernameValue(user!.username ?? '')),
            trailing: _editIcon(),
            onTap: () => _editField(
              title: l10n.changeUsername,
              label: l10n.username,
              value: user!.username,
              validate: (value) => validateUsername(l10n, value),
              onSave: (value) => _saveProfile(username: value),
            ),
          ),
          _buildRow(
            _buildLabel(l10n.emailValue(user!.email ?? '')),
            trailing: _editIcon(),
            onTap: () => _editField(
              title: l10n.changeEmail,
              label: l10n.email,
              value: user!.email,
              keyboardType: TextInputType.emailAddress,
              validate: (value) => validateEmail(l10n, value),
              onSave: (value) => _saveProfile(email: value),
            ),
          ),
          _buildRow(
            _buildStatus(),
            trailing: _editIcon(),
            onTap: () => _editField(
              title: l10n.changeStatus,
              label: l10n.status,
              value: user!.bio,
              maxLength: maxStatusLength,
              onSave: (value) => _saveProfile(bio: value),
            ),
          ),
          _buildRow(
            _buildLabel(
              l10n.birthDateValue(
                user!.birth_date == null
                    ? l10n.notSet
                    : MaterialLocalizations.of(context)
                          .formatMediumDate(user!.birth_date!),
              ),
            ),
            trailing: user!.birth_date == null
                ? _editIcon()
                : IconButton(
                    key: const Key('clear-birth-date'),
                    tooltip: l10n.clearBirthDate,
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => _saveOrReport(
                      () => _saveProfile(birthDate: (null,)),
                      field: l10n.birthDate,
                    ),
                  ),
            onTap: _editBirthDate,
          ),
          _buildRow(
            _buildLabel(
              l10n.genderValue(
                user!.gender == null
                    ? l10n.notSet
                    : _genderLabel(l10n, user!.gender!.gender_name),
              ),
            ),
            trailing: _editIcon(),
            onTap: _editGender,
          ),
          Container(height: 28, color: _spacerColor),
          _buildRow(
            _buildLabel(l10n.location),
            trailing: Transform.scale(
              scale: 0.7,
              child: Switch(
                value: settings.locationEnabled,
                onChanged: _setLocation,
                activeThumbColor: Colors.white,
                activeTrackColor: Colors.white54,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Colors.white24,
              ),
            ),
          ),
          _buildRow(
            _buildLabel(l10n.notifications),
            trailing: _arrowIcon(),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NotificationSettingsScreen(
                  onDenied: (outcome, message) {
                    if (mounted) _reportPermission(outcome, message);
                  },
                ),
              ),
            ),
          ),
          _buildRow(
            _buildLabel(l10n.language),
            trailing: _arrowIcon(),
            onTap: () => showDialog(
              context: context,
              builder: (context) => const _LanguageDialog(),
            ),
          ),
          _buildRow(
            _buildLabel(l10n.favouriteGenres),
            trailing: _arrowIcon(),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavouriteGenresScreen()),
            ),
          ),
          _buildRow(
            _buildLabel(l10n.changePassword),
            trailing: _arrowIcon(),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final changed = await showDialog<bool>(
                context: context,
                builder: (context) => const _ChangePasswordDialog(),
              );
              if (changed == true) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.passwordChanged)),
                );
              }
            },
          ),
          _buildRow(
            _buildLabel(l10n.changeProfilePicture),
            trailing: _arrowIcon(),
            showDivider: false,
            onTap: _isUploadingPicture ? null : _changePicture,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    Widget content, {
    required Widget trailing,
    VoidCallback? onTap,
    bool showDivider = true,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: _dividerColor))
              : null,
        ),
        child: Row(
          children: [
            Expanded(child: content),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: _labelColor, fontSize: 15),
    );
  }

  Widget _editIcon() {
    return const Icon(Icons.edit, color: Colors.white, size: 20);
  }

  Widget _arrowIcon() {
    return const Icon(Icons.chevron_right, color: Colors.white, size: 28);
  }

  Widget _buildStatus() {
    final status = user!.bio ?? '';

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white70),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          status.isEmpty ? context.l10n.addStatus : status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: status.isEmpty ? Colors.white70 : Colors.white,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

// Stays open with the error if saving fails, so nothing typed is lost
class _EditFieldDialog extends StatefulWidget {
  final String title;
  final String label;
  final String initialValue;
  final int? maxLength;
  final TextInputType? keyboardType;
  final Future<void> Function(String value) onSave;
  // Checked before saving; a message stops it and is shown under the field
  final String? Function(String value)? validate;

  const _EditFieldDialog({
    required this.title,
    required this.label,
    required this.initialValue,
    required this.onSave,
    this.maxLength,
    this.keyboardType,
    this.validate,
  });

  @override
  _EditFieldDialogState createState() => _EditFieldDialogState();
}

class _EditFieldDialogState extends State<_EditFieldDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final invalid = widget.validate?.call(_controller.text);
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await widget.onSave(_controller.text);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = _errorText(context.l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: DialogTitle(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: widget.keyboardType,
        maxLength: widget.maxLength,
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: _error,
          errorMaxLines: 3,
        ),
      ),
      actions: _dialogActions(context, _isSaving, _save),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  _ChangePasswordDialogState createState() => _ChangePasswordDialogState();
}

// Two steps: the current password is checked first
class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _repeatController = TextEditingController();
  bool _isVerified = false;
  bool _isSaving = false;
  String? _error;
  String? _newError;
  String? _repeatError;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_currentController.text.isEmpty) {
      setState(() => _error = context.l10n.errorCurrentPasswordRequired);
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await context.read<UserProvider>().verifyMyPassword(
        _currentController.text,
      );
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _isVerified = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = _errorText(context.l10n, error);
      });
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final password = _newController.text;
    setState(() {
      _newError = validatePassword(l10n, password);
      _repeatError = validateRepeat(l10n, password, _repeatController.text);
    });
    if (_newError != null || _repeatError != null) return;

    setState(() => _isSaving = true);
    try {
      // Sent again so the server also checks it on the change itself
      await context.read<UserProvider>().changeMyPassword(
        currentPassword: _currentController.text,
        password: password,
        passwordRepeat: _repeatController.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      final message = _errorText(l10n, error);
      setState(() {
        _isSaving = false;
        // A mismatch belongs under the repeat field, anything else under the new password
        if (message == l10n.errorPasswordMatch) {
          _repeatError = message;
        } else {
          _newError = message;
        }
      });
    }
  }

  Widget _buildField(
    TextEditingController controller,
    String label, {
    String? helperText,
    String? errorText,
  }) {
    return TextField(
      controller: controller,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      autofocus: true,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        errorText: errorText,
        errorMaxLines: 3,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: DialogTitle(l10n.changePassword),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _isVerified
              ? [
                  _buildField(
                    _newController,
                    l10n.newPassword,
                    helperText: l10n.passwordRule,
                    errorText: _newError,
                  ),
                  _buildField(
                    _repeatController,
                    l10n.repeatPassword,
                    errorText: _repeatError,
                  ),
                ]
              : [
                  _buildField(
                    _currentController,
                    l10n.currentPassword,
                    errorText: _error,
                  ),
                ],
        ),
      ),
      actions: _isVerified
          ? _dialogActions(context, _isSaving, _save)
          : _dialogActions(context, _isSaving, _verify, actionLabel: l10n.next),
    );
  }
}

List<Widget> _dialogActions(
  BuildContext context,
  bool isSaving,
  VoidCallback onSave, {
  String? actionLabel,
}) {
  final l10n = context.l10n;

  return [
    TextButton(
      onPressed: isSaving ? null : () => Navigator.pop(context),
      child: Text(l10n.cancel),
    ),
    TextButton(
      onPressed: isSaving ? null : onSave,
      child: isSaving
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(actionLabel ?? l10n.save),
    ),
  ];
}

class _LanguageDialog extends StatelessWidget {
  const _LanguageDialog();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return SimpleDialog(
      title: DialogTitle(context.l10n.language),
      children: [
        RadioGroup<String>(
          groupValue: settings.language,
          onChanged: (value) {
            settings.setLanguage(value!);
            // So pushes and emails come in the new language too
            context
                .read<NotificationProvider>()
                .setLanguage(value)
                .catchError(
                  (error) => debugPrint("Error saving language: $error"),
                );
            Navigator.pop(context);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final language
                  in SettingsProvider.supportedLanguages.entries)
                RadioListTile<String>(
                  title: Text(language.value),
                  value: language.key,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
