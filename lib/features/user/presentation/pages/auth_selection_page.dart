import 'package:flutter/material.dart';
import 'email_auth_page.dart';
import '../providers/user_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dashboard_page.dart';

class AuthSelectionPage extends ConsumerWidget {
  const AuthSelectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(userNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Sign up / Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.email),
              label: const Text('Email & Password'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EmailAuthPage()),
                );
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: ImageIcon(
                AssetImage('assets/google_logo.png'),
              ), // optional asset
              label: const Text('Continue with Google'),
              onPressed: () async {
                await notifier.signInGoogle();
                // after sign in, navigate to dashboard
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardPage()),
                );
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.facebook),
              label: const Text('Continue with Facebook'),
              onPressed: () async {
                await notifier.signInFacebook();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
