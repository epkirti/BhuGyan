import 'package:flutter/material.dart';

import '../../models/entitlements.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import 'login_screen.dart';

/// Maps a chosen plan (stakeholder type) to the persona the rest of the app
/// uses, and whether a class must be picked.
Persona personaForPlan(Plan plan) {
  switch (plan) {
    case Plan.free:
    case Plan.student:
      return Persona.student;
    case Plan.aspirantPro:
      return Persona.aspirant;
    case Plan.educator:
    case Plan.institutional:
      return Persona.teacher;
  }
}

bool planNeedsGrade(Plan plan) =>
    plan == Plan.free || plan == Plan.student;

/// Register and pick a stakeholder type. Creates an account via [AuthService]
/// (local dev backend by default) and drops the user straight into the app.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  Plan _plan = Plan.student;
  int _grade = 6;
  bool _busy = false;
  String? _error;

  static const _grades = [4, 5, 6, 7, 8, 9, 10, 11, 12];

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AuthService.instance.signUp(
        email: _email.text,
        password: _password.text,
        name: _name.text,
        plan: _plan,
        persona: personaForPlan(_plan),
        grade: planNeedsGrade(_plan) ? _grade : null,
      );
      if (!mounted) return;
      // Root rebuilds to the shell once a profile is saved; clear the stack.
      Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Could not create the account. Please retry.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final needsGrade = planNeedsGrade(_plan);
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text('I am a…',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            for (final p in Plan.values) _planTile(p),
            if (needsGrade) ...[
              const SizedBox(height: 16),
              const Text('My class',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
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
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name (optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password (min 6 characters)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(_error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _submit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Create account'),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _busy
                    ? null
                    : () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen())),
                child: const Text('I already have an account'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _planTile(Plan p) {
    final scheme = Theme.of(context).colorScheme;
    final selected = _plan == p;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _plan = p),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withOpacity(0.5)
                : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? scheme.primary : const Color(0xFFD4DAE3),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.label,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(p.blurb,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54, height: 1.3)),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: scheme.primary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
