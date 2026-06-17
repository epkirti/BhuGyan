import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/profile_service.dart';

/// First-run screen: pick who you are. The choice drives every personalization
/// in the app (content depth, visible classes, quiz difficulty).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Persona _persona = Persona.student;
  int _grade = 6;
  final _nameController = TextEditingController();

  static const _grades = [4, 5, 6, 7, 8, 9, 10, 11, 12];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final profile = UserProfile(
      persona: _persona,
      grade: _persona == Persona.student ? _grade : null,
      name: _nameController.text.trim(),
    );
    await ProfileService.instance.save(profile);
    // The root AnimatedBuilder swaps home to the shell once a profile is saved.
    // When reached as a pushed route (from the welcome screen), unwind the
    // stack so the shell — not this screen — is what's shown.
    if (mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 32, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.public, color: scheme.primary, size: 34),
                  const SizedBox(width: 10),
                  Text('BhuGyan',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold, color: scheme.primary)),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Maps that teach. Tell us who you are and we\'ll tailor the '
                'content, points to remember and quizzes to you.',
                style: TextStyle(color: Colors.black54, height: 1.35),
              ),
              const SizedBox(height: 26),
              Text('I am a…',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...Persona.values.map(_personaTile),
              if (_persona == Persona.student) ...[
                const SizedBox(height: 18),
                Text('My class',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final g in _grades)
                      ChoiceChip(
                        label: Text('Class $g'),
                        selected: _grade == g,
                        onSelected: (_) => setState(() => _grade = g),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Your name (optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _continue,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Start exploring'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _personaTile(Persona p) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _persona == p;
    final icon = switch (p) {
      Persona.student => Icons.school_outlined,
      Persona.aspirant => Icons.workspace_premium_outlined,
      Persona.teacher => Icons.co_present_outlined,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _persona = p),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? scheme.primaryContainer.withOpacity(0.5) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? scheme.primary : const Color(0xFFD4DAE3),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: scheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.label,
                        style: const TextStyle(
                            fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(p.tagline,
                        style: const TextStyle(
                            fontSize: 12.5, color: Colors.black54)),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
