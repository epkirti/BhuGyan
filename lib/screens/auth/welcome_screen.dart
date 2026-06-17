import 'package:flutter/material.dart';

import '../onboarding_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// First-run entry point. Login is optional: a user can create an account, sign
/// in, or simply continue as a guest (the original offline-first onboarding).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(Icons.public, color: scheme.primary, size: 64),
              const SizedBox(height: 16),
              Text(
                'BhuGyan',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold, color: scheme.primary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Maps that teach — India\'s geography on a living, offline map.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, height: 1.4),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const RegisterScreen())),
                icon: const Icon(Icons.person_add_alt),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Create an account'),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const LoginScreen())),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Log in'),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const OnboardingScreen())),
                child: const Text('Continue as guest'),
              ),
              const SizedBox(height: 4),
              const Text(
                'You can create an account later from Profile. '
                'Everything except the leaderboard works offline.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
