import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/dialog_title.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/notification_provider.dart';
import 'package:trackster_mobile/providers/settings_provider.dart';
import 'package:trackster_mobile/push_notifications.dart';
import 'package:trackster_mobile/reset_password_screen.dart';
import 'package:trackster_mobile/sign_up_screen.dart';

// After any kind of login: tells the server the app's language and this phone's push token
void completeLogin(BuildContext context, {bool navigate = true}) {
  final settings = context.read<SettingsProvider>();
  final notifications = context.read<NotificationProvider>();

  notifications
      .setLanguage(settings.language)
      .catchError((error) => debugPrint("Couldn't save the language: $error"));
  PushNotifications.sync(notifications, settings.notificationsEnabled);
  notifications.refreshUnreadCount().catchError((error) => 0);
  notifications.startPolling();

  if (navigate) {
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }
  PushNotifications.openLaunchNotification();
}

InputDecoration authFieldDecoration(String hint, {String? errorText}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Colors.white54),
    errorText: errorText,
    errorMaxLines: 3,
    errorStyle: TextStyle(color: Color(0xFFFFCDD2)),
    filled: true,
    fillColor: Color(0xFF51376C),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 12),
  );
}

class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const GoogleSignInButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: const Key('google-sign-in-button'),
      onPressed: onPressed,
      icon: Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Text(
          'G',
          style: TextStyle(
            color: Color(0xFF4285F4),
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
      label: Text(context.l10n.continueWithGoogle),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: BorderSide(color: Colors.white70),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

Future<String?> signInWithGoogle(
  BuildContext context,
  AuthProvider authProvider,
) async {
  final l10n = context.l10n;
  try {
    final user = await authProvider.googleLogin();
    if (user != null && context.mounted) {
      completeLogin(context);
    }
    return null;
  } on AccountBannedException {
    return l10n.accountBanned;
  } on GoogleSignInNotConfiguredException {
    return l10n.googleNotConfigured;
  } catch (e) {
    if (!context.mounted) return l10n.googleSignInFailed;
    return errorText(context, e, l10n.googleSignInFailed);
  }
}

class LoginScreen extends StatefulWidget {
  final AuthProvider? authProvider;

  LoginScreen({super.key, this.authProvider});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  String? _usernameError;
  String? _passwordError;

  late final AuthProvider _authProvider = widget.authProvider ?? AuthProvider();

  Future<void> login() async {
    // The keyboard's Done while a login is already running does nothing
    if (_isLoading) return;
    final username = _usernameController.text;
    final password = _passwordController.text;

    // Each missing field is named under it, without asking the server
    setState(() {
      _usernameError = username.trim().isEmpty
          ? context.l10n.errorUsernameRequired
          : null;
      _passwordError = password.isEmpty
          ? context.l10n.errorPasswordRequired
          : null;
      _errorMessage = null;
    });
    if (_usernameError != null || _passwordError != null) return;

    setState(() => _isLoading = true);

    try {
      final user = await _authProvider.login(username, password);

      if (user != null) {
        if (mounted) completeLogin(context);
      } else {
        setState(() {
          _errorMessage = context.l10n.invalidLogin;
        });
      }
    } on AccountBannedException {
      setState(() => _errorMessage = context.l10n.accountBanned);
    } catch (e) {
      if (!mounted) return;
      // "Can't connect" only when that's what happened; a server error says so
      setState(() {
        _errorMessage = errorText(context, e, context.l10n.cannotConnect);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _googleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = await signInWithGoogle(context, _authProvider);

    if (mounted) {
      setState(() {
        _isLoading = false;
        _errorMessage = error;
      });
    }
  }

  void _openSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SignUpScreen(authProvider: _authProvider),
      ),
    );
  }

  Future<void> _forgotPassword() async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<ForgotPasswordResult>(
      context: context,
      builder: (context) => ForgotPasswordDialog(
        initialValue: _usernameController.text.trim(),
        authProvider: _authProvider,
      ),
    );
    if (result == null || !mounted) return;

    if (result.sent) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.resetCodeSent)),
      );
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(
          account: result.account,
          authProvider: _authProvider,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Color(0xFF81689D),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.login,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: _usernameController,
                    textInputAction: TextInputAction.next,
                    decoration: authFieldDecoration(
                      context.l10n.username,
                      errorText: _usernameError,
                    ),
                    style: TextStyle(color: Colors.white),
                  ),
                  SizedBox(height: 15),
                  TextField(
                    controller: _passwordController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => login(),
                    decoration: authFieldDecoration(
                      context.l10n.password,
                      errorText: _passwordError,
                    ),
                    obscureText: true,
                    style: TextStyle(color: Colors.white),
                  ),
                  SizedBox(height: 20),
                  if (_isLoading)
                    CircularProgressIndicator(color: Colors.white)
                  else
                    ElevatedButton(
                      onPressed: login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Color(0xFF81689D),
                        padding: EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(context.l10n.login),
                    ),
                  SizedBox(height: 8),
                  TextButton(
                    onPressed: _isLoading ? null : _forgotPassword,
                    child: Text(
                      context.l10n.forgotPassword,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    SizedBox(height: 12),
                    Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                  SizedBox(height: 12),
                  OrDivider(),
                  SizedBox(height: 12),
                  GoogleSignInButton(
                    onPressed: _isLoading ? null : _googleLogin,
                  ),
                  SizedBox(height: 8),
                  TextButton(
                    key: const Key('sign-up-link'),
                    onPressed: _isLoading ? null : _openSignUp,
                    child: Text(
                      context.l10n.noAccountSignUp,
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordResult {
  final String account;
  final bool sent;

  const ForgotPasswordResult(this.account, {required this.sent});
}

// Stays open with the error if sending fails, so nothing typed is lost
class ForgotPasswordDialog extends StatefulWidget {
  final String initialValue;
  final AuthProvider authProvider;

  const ForgotPasswordDialog({
    super.key,
    required this.initialValue,
    required this.authProvider,
  });

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  bool _isSending = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _account() {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _error = context.l10n.errorUsernameOrEmailRequired);
      return null;
    }
    return value;
  }

  Future<void> _send() async {
    final value = _account();
    if (value == null) return;

    setState(() {
      _isSending = true;
      _error = null;
    });

    try {
      await widget.authProvider.forgotPassword(value);
      if (mounted) {
        Navigator.pop(context, ForgotPasswordResult(value, sent: true));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _error = errorText(context, error, context.l10n.cannotConnect);
      });
    }
  }

  // Straight to entering a code that was already emailed
  void _haveCode() {
    final value = _account();
    if (value != null) {
      Navigator.pop(context, ForgotPasswordResult(value, sent: false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: DialogTitle(l10n.forgotPassword),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.forgotPasswordHint),
            SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: true,
              autocorrect: false,
              keyboardType: TextInputType.emailAddress,
              onSubmitted: (_) => _isSending ? null : _send(),
              decoration: InputDecoration(
                labelText: l10n.usernameOrEmail,
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSending ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('have-reset-code'),
          onPressed: _isSending ? null : _haveCode,
          child: Text(l10n.haveResetCode),
        ),
        TextButton(
          key: const Key('send-reset-code'),
          onPressed: _isSending ? null : _send,
          child: _isSending
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.send),
        ),
      ],
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.white54)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            context.l10n.orSeparator,
            style: TextStyle(color: Colors.white70),
          ),
        ),
        Expanded(child: Divider(color: Colors.white54)),
      ],
    );
  }
}
