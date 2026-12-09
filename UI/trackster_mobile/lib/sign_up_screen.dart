import 'package:trackster_mobile/providers/api_errors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:trackster_mobile/login_screen.dart';
import 'package:trackster_mobile/providers/auth_provider.dart';
import 'package:trackster_mobile/validation.dart';
import 'package:trackster_mobile/providers/user_provider.dart'
    show UserInputException;

class SignUpScreen extends StatefulWidget {
  final AuthProvider? authProvider;

  const SignUpScreen({super.key, this.authProvider});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatController = TextEditingController();
  late final AuthProvider _authProvider = widget.authProvider ?? AuthProvider();

  bool _isLoading = false;
  String? _usernameError;
  String? _emailError;
  String? _passwordError;
  String? _repeatError;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  bool _validate() {
    final l10n = context.l10n;
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _usernameError = validateUsername(l10n, username);
      _emailError = validateEmail(l10n, email);
      _passwordError = validatePassword(l10n, password);
      _repeatError = validateRepeat(l10n, password, _repeatController.text);
      _errorMessage = null;
    });

    return _usernameError == null &&
        _emailError == null &&
        _passwordError == null &&
        _repeatError == null;
  }

  Future<void> _signUp() async {
    if (!_validate()) return;

    setState(() => _isLoading = true);
    final l10n = context.l10n;

    try {
      await _authProvider.register(
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        passwordRepeat: _repeatController.text,
      );
      if (mounted) completeLogin(context);
    } on UserInputException catch (e) {
      // The server's messages are in English; put them by the right field
      setState(() {
        switch (e.message) {
          case 'Username is already taken':
            _usernameError = l10n.errorUsernameTaken;
          case 'Username must be 3-30 letters, numbers, dots, dashes or underscores':
            _usernameError = l10n.errorUsernameFormat;
          case 'Email is already in use':
            _emailError = l10n.errorEmailTaken;
          case 'Enter an email address in the format name@example.com':
            _emailError = l10n.errorEmailInvalid;
          case 'Password must be at least 8 characters':
            _passwordError = l10n.errorPasswordShort;
          case "Passwords don't match":
            _repeatError = l10n.errorPasswordMatch;
          default:
            _errorMessage = l10n.signUpFailed;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = errorText(context, e, l10n.cannotConnect));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignUp() async {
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

  Widget _field(
    TextEditingController controller,
    String hint,
    String? error, {
    Key? key,
    bool obscure = false,
    TextInputType? keyboardType,
    TextInputAction action = TextInputAction.next,
    ValueChanged<String>? onSubmitted,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        key: key,
        controller: controller,
        decoration: authFieldDecoration(hint, errorText: error),
        obscureText: obscure,
        autocorrect: false,
        enableSuggestions: !obscure,
        keyboardType: keyboardType,
        textInputAction: action,
        onSubmitted: onSubmitted,
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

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
                l10n.signUp,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              _field(
                _usernameController,
                l10n.username,
                _usernameError,
                key: const Key('sign-up-username'),
              ),
              _field(
                _emailController,
                l10n.email,
                _emailError,
                key: const Key('sign-up-email'),
                keyboardType: TextInputType.emailAddress,
              ),
              _field(
                _passwordController,
                l10n.password,
                _passwordError,
                key: const Key('sign-up-password'),
                obscure: true,
              ),
              _field(
                _repeatController,
                l10n.repeatPasswordSignUp,
                _repeatError,
                key: const Key('sign-up-repeat'),
                obscure: true,
                action: TextInputAction.done,
                onSubmitted: (_) => _isLoading ? null : _signUp(),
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
                  key: const Key('sign-up-button'),
                  onPressed: _signUp,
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
                  child: Text(l10n.createAccount),
                ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: 12),
              const OrDivider(),
              const SizedBox(height: 12),
              GoogleSignInButton(onPressed: _isLoading ? null : _googleSignUp),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                child: Text(
                  l10n.haveAccountLogIn,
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
