import 'package:trackster_mobile/validation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/login_screen.dart';
import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/providers/user_provider.dart'
    show UserInputException;

const _codeLength = 6;

class ResetPasswordScreen extends StatefulWidget {
  final String account;
  final AuthProvider authProvider;

  const ResetPasswordScreen({
    super.key,
    required this.account,
    required this.authProvider,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatController = TextEditingController();

  bool _isLoading = false;
  bool _isResending = false;
  String? _codeError;
  String? _passwordError;
  String? _repeatError;
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  bool _validate() {
    final l10n = context.l10n;
    final code = _codeController.text.replaceAll(RegExp(r'\D'), '');
    final password = _passwordController.text;
    setState(() {
      _codeError = code.length == _codeLength
          ? null
          : l10n.errorResetCodeFormat;
      _passwordError = validatePassword(l10n, password);
      _repeatError = validateRepeat(l10n, password, _repeatController.text);
      _errorMessage = null;
    });
    return _codeError == null && _passwordError == null && _repeatError == null;
  }

  Future<void> _reset() async {
    if (!_validate()) return;
    final l10n = context.l10n;
    setState(() => _isLoading = true);

    try {
      await widget.authProvider.resetPassword(
        usernameOrEmail: widget.account,
        code: _codeController.text,
        password: _passwordController.text,
        passwordRepeat: _repeatController.text,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(l10n.passwordResetDone)));
    } on UserInputException catch (e) {
      // The server's messages are in English; put them by the right field
      setState(() {
        switch (e.message) {
          case 'The code is wrong or has expired':
            _codeError = l10n.errorResetCodeInvalid;
          case 'Too many wrong codes. Ask for a new one.':
            _codeError = l10n.errorResetCodeTooManyTries;
          case "Passwords don't match":
            _repeatError = l10n.errorPasswordMatch;
          case 'Password must be at least 8 characters':
            _passwordError = l10n.errorPasswordShort;
          default:
            _errorMessage = e.message ?? l10n.cannotConnect;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = errorText(context, e, l10n.cannotConnect));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resend() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });
    try {
      await widget.authProvider.forgotPassword(widget.account);
      _codeController.clear();
      setState(() => _codeError = null);
      messenger.showSnackBar(SnackBar(content: Text(l10n.resetCodeSent)));
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorMessage = errorText(context, e, l10n.cannotConnect),
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = _isLoading || _isResending;

    return Scaffold(
      backgroundColor: const Color(0xFF81689D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Text(
                l10n.resetPasswordTitle,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.resetCodeHint(widget.account),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: TextField(
                  key: const Key('reset-code'),
                  controller: _codeController,
                  decoration: authFieldDecoration(
                    l10n.resetCode,
                    errorText: _codeError,
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(_codeLength),
                  ],
                  autofillHints: const [AutofillHints.oneTimeCode],
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(
                    color: Colors.white,
                    letterSpacing: 4,
                    fontSize: 18,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: TextField(
                  key: const Key('reset-password'),
                  controller: _passwordController,
                  decoration: authFieldDecoration(
                    l10n.newPassword,
                    errorText: _passwordError,
                  ),
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: TextField(
                  key: const Key('reset-repeat'),
                  controller: _repeatController,
                  decoration: authFieldDecoration(
                    l10n.repeatPassword,
                    errorText: _repeatError,
                  ),
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => busy ? null : _reset(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Text(
                  l10n.passwordRule,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
              if (_isLoading)
                const CircularProgressIndicator(color: Colors.white)
              else
                ElevatedButton(
                  key: const Key('reset-button'),
                  onPressed: busy ? null : _reset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF81689D),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(l10n.setNewPassword),
                ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                key: const Key('reset-resend'),
                onPressed: busy ? null : _resend,
                child: Text(
                  l10n.sendNewCode,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
