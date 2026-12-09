import 'package:material_ui/material_ui.dart';
import 'package:trackster_desktop/providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  String? _usernameError;
  String? _passwordError;

  final AuthProvider _authProvider = AuthProvider();

  Future<void> login() async {
    // Enter while a login is already running does nothing
    if (_isLoading) return;
    final username = _usernameController.text;
    final password = _passwordController.text;

    // Each missing field is named under it, without asking the server
    setState(() {
      _usernameError = username.trim().isEmpty ? "Enter your username" : null;
      _passwordError = password.isEmpty ? "Enter your password" : null;
      _errorMessage = null;
    });
    if (_usernameError != null || _passwordError != null) return;

    setState(() => _isLoading = true);
    try {
      final user = await _authProvider.login(username, password);
      if (!mounted) return;
      if (user != null) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        setState(() => _errorMessage = "Invalid username or password.");
      }
    } on LoginException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Set the entire background color to purple
      backgroundColor: Color(0xFF81689D),
      body: Center(
        child: Container(
          width: 500,
          padding: EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Admin Login",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _usernameController,
                autofocus: true,
                onSubmitted: (_) => login(),
                decoration: InputDecoration(
                  hintText: 'Username',
                  errorText: _usernameError,
                  hintStyle: TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Color(0xFF51376C),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12),
                ),
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                onSubmitted: (_) => login(),
                decoration: InputDecoration(
                  hintText: 'Password',
                  errorText: _passwordError,
                  hintStyle: TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Color(0xFF51376C),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12),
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
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text("Login"),
                ),
              if (_errorMessage != null) ...[
                SizedBox(height: 20),
                Text(_errorMessage!, style: TextStyle(color: Colors.red)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
