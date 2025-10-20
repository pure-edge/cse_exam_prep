import 'package:flutter/material.dart';
import 'auth_selection_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Welcome to CSE Exam Prep',
                style: TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthSelectionPage()),
                ),
                child: const Text('Sign up / Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
