import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import 'signed_up_screen.dart';

class AuthScreen extends StatefulWidget {
  /// Set startInLogin=false to open directly on the Register tab.
  const AuthScreen({super.key, this.startInLogin = true});
  final bool startInLogin;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late bool _isLogin;
  bool _busy = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.startInLogin;
  }

  String? _emailRule(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email required';
    if (!v.contains('@')) return 'Enter a valid email';
    return null;
  }

  String? _pwRule(String? v) {
    if (v == null || v.isEmpty) return 'Password required';
    if (v.length < 6) return 'Min 6 characters';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final email = _email.text.trim();
    final pw = _password.text;

    try {
      if (_isLogin) {
        // LOGIN
        await AuthService.I.signIn(email, pw);
        // AuthGate will automatically show HomeScreen.
      } else {
        // REGISTER
        await AuthService.I.register(email, pw);

        // Immediately sign out so we return to pre-auth state,
        // then show a confirmation screen.
        await AuthService.I.signOut();

        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => SignedUpScreen(email: email)),
        );
        // After pop from SignedUpScreen, ensure we’re on Login mode
        if (mounted) setState(() => _isLogin = true);
      }
    } on FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'operation-not-allowed' =>
            'Enable Email/Password in Firebase → Authentication → Sign-in method.',
        'email-already-in-use' => 'Email already in use',
        'invalid-email' => 'Invalid email address',
        'wrong-password' => 'Wrong password',
        'user-not-found' => 'No user for that email',
        'weak-password' => 'Password too weak (min 6 chars)',
        'too-many-requests' => 'Too many attempts. Try again later.',
        _ => 'Auth error: ${e.code}',
      };
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isLogin ? 'Sign In' : 'Register')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: _email,
                  validator: _emailRule,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  validator: _pwRule,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_isLogin ? 'Sign In' : 'Create Account'),
                  ),
                ),
                TextButton(
                  onPressed: _busy ? null : () => setState(() => _isLogin = !_isLogin),
                  child: Text(_isLogin
                      ? 'No account? Register'
                      : 'Have an account? Sign in'),
                ),
                if (_isLogin)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            final email = _email.text.trim();
                            if (email.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Enter email first')),
                              );
                              return;
                            }
                            await AuthService.I.sendReset(email);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Password reset email sent')),
                              );
                            }
                          },
                    child: const Text('Forgot password?'),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
