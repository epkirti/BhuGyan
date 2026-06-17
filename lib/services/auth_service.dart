import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/entitlements.dart';
import '../models/user_profile.dart';
import 'entitlement_service.dart';
import 'profile_service.dart';

/// A signed-in account. The chosen [plan] and [persona] decide what the user
/// sees once they're in the app (the same entitlement model used by the demo
/// plan switcher).
@immutable
class AuthUser {
  final String id;
  final String email;
  final String name;
  final Plan plan;
  final Persona persona;
  final int? grade;

  const AuthUser({
    required this.id,
    required this.email,
    required this.name,
    required this.plan,
    required this.persona,
    this.grade,
  });

  /// The app profile this account resolves to.
  UserProfile toProfile() =>
      UserProfile(persona: persona, grade: grade, name: name);

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'plan': plan.name,
        'persona': persona.name,
        'grade': grade,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: (json['id'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        plan: Plan.values.firstWhere((p) => p.name == json['plan'],
            orElse: () => Plan.free),
        persona: Persona.values.firstWhere((p) => p.name == json['persona'],
            orElse: () => Persona.student),
        grade: (json['grade'] as num?)?.toInt(),
      );
}

/// Thrown by a backend when sign-up / sign-in fails, with a user-readable
/// [message] the screens can show directly.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}

/// The contract every auth backend implements. Swap [LocalAuthBackend] for a
/// Supabase-backed implementation to go live — see docs/AUTH_SUPABASE.md.
abstract class AuthBackend {
  Future<AuthUser?> currentUser();
  Future<AuthUser> signUp({
    required String email,
    required String password,
    required AuthUser profile,
  });
  Future<AuthUser> signIn({required String email, required String password});
  Future<void> signOut();
}

/// Single source of truth for the signed-in user. Login is optional — the app
/// is fully usable as a guest — but when a user signs in/up this also applies
/// their plan + profile so the rest of the app reacts immediately.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  /// The active backend. Defaults to the offline local backend; assign a
  /// Supabase-backed backend at startup once credentials are configured.
  AuthBackend backend = LocalAuthBackend();

  AuthUser? _user;
  AuthUser? get user => _user;
  bool get isSignedIn => _user != null;

  Future<void> load() async {
    _user = await backend.currentUser();
    notifyListeners();
  }

  Future<AuthUser> signUp({
    required String email,
    required String password,
    required String name,
    required Plan plan,
    required Persona persona,
    int? grade,
  }) async {
    final profile = AuthUser(
      id: '',
      email: email.trim(),
      name: name.trim(),
      plan: plan,
      persona: persona,
      grade: grade,
    );
    final user = await backend.signUp(
      email: email.trim(),
      password: password,
      profile: profile,
    );
    await _apply(user);
    return user;
  }

  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final user =
        await backend.signIn(email: email.trim(), password: password);
    await _apply(user);
    return user;
  }

  /// Signs out and returns to the guest/welcome state by clearing the profile.
  Future<void> signOut() async {
    await backend.signOut();
    _user = null;
    await ProfileService.instance.clear();
    notifyListeners();
  }

  /// Pushes the signed-in account's plan + profile into the app so every
  /// entitlement-aware screen updates.
  Future<void> _apply(AuthUser user) async {
    _user = user;
    await ProfileService.instance.save(user.toProfile());
    await EntitlementService.instance.setPlan(user.plan);
    notifyListeners();
  }
}

/// Offline development backend: stores accounts in shared_preferences so the
/// full register/login flow works without a server. Passwords are stored only
/// as a non-reversible hash — this is a dev convenience, not production
/// security. Real security comes from the Supabase backend.
class LocalAuthBackend implements AuthBackend {
  static const _accountsKey = 'bhugyan.auth.accounts.v1';
  static const _sessionKey = 'bhugyan.auth.session.v1';

  String _hash(String password) => password.isEmpty
      ? ''
      : base64Url.encode(utf8.encode('bg::${password.hashCode}'));

  Future<Map<String, dynamic>> _accounts(SharedPreferences prefs) {
    final raw = prefs.getString(_accountsKey);
    if (raw == null) return Future.value(<String, dynamic>{});
    try {
      return Future.value(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return Future.value(<String, dynamic>{});
    }
  }

  @override
  Future<AuthUser?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionKey);
    if (email == null) return null;
    final accounts = await _accounts(prefs);
    final record = accounts[email];
    if (record is! Map) return null;
    return AuthUser.fromJson(
        (record['user'] as Map).cast<String, dynamic>());
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
    required AuthUser profile,
  }) async {
    final key = email.toLowerCase();
    if (key.isEmpty || !key.contains('@')) {
      throw const AuthException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters.');
    }
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _accounts(prefs);
    if (accounts.containsKey(key)) {
      throw const AuthException('An account with this email already exists.');
    }
    final user = AuthUser(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      email: email,
      name: profile.name,
      plan: profile.plan,
      persona: profile.persona,
      grade: profile.grade,
    );
    accounts[key] = {'pw': _hash(password), 'user': user.toJson()};
    await prefs.setString(_accountsKey, jsonEncode(accounts));
    await prefs.setString(_sessionKey, key);
    return user;
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final key = email.toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    final accounts = await _accounts(prefs);
    final record = accounts[key];
    if (record is! Map || record['pw'] != _hash(password)) {
      throw const AuthException('Incorrect email or password.');
    }
    await prefs.setString(_sessionKey, key);
    return AuthUser.fromJson((record['user'] as Map).cast<String, dynamic>());
  }

  @override
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
