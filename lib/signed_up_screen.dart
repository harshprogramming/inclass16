import 'package:flutter/material.dart';
import 'auth_screen.dart';

class SignedUpScreen extends StatelessWidget {
  const SignedUpScreen({super.key, required this.email});
  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signed up')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle, size: 72),
              const SizedBox(height: 16),
              Text('Account created!',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('You signed up with: $email',
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    // Go back to AuthGate root (shows AuthScreen in Login)
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                  child: const Text('Go to Log in'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  // Replace stack with AuthScreen opened on Register mode
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => const AuthScreen(startInLogin: false),
                    ),
                    (r) => false,
                  );
                },
                child: const Text('Create another account'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
