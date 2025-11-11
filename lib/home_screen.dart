import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('You are logged in',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(user?.email ?? 'Unknown'),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () async {
                  await AuthService.I.signOut();
                  // AuthGate will show AuthScreen (login) automatically
                },
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
