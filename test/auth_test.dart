// Verifies the optional auth flow on the local (offline) backend: register
// applies the chosen plan, login restores it, duplicate/bad input is rejected,
// and sign-out clears the session + profile.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ncert_geo_explorer/models/entitlements.dart';
import 'package:ncert_geo_explorer/models/user_profile.dart';
import 'package:ncert_geo_explorer/services/auth_service.dart';
import 'package:ncert_geo_explorer/services/entitlement_service.dart';
import 'package:ncert_geo_explorer/services/profile_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AuthService.instance.backend = LocalAuthBackend();
    await ProfileService.instance.clear();
    await AuthService.instance.signOut();
  });

  test('registering as Institutional applies the plan + profile', () async {
    final user = await AuthService.instance.signUp(
      email: 'admin@school.edu',
      password: 'secret123',
      name: 'Admin',
      plan: Plan.institutional,
      persona: Persona.teacher,
    );
    expect(user.plan, Plan.institutional);
    expect(AuthService.instance.isSignedIn, isTrue);
    expect(EntitlementService.instance.plan, Plan.institutional);
    expect(EntitlementService.instance.can(Feature.adminDashboard), isTrue);
    expect(ProfileService.instance.profile?.persona, Persona.teacher);
  });

  test('short passwords and duplicate emails are rejected', () async {
    await expectLater(
      AuthService.instance.signUp(
        email: 'a@b.com',
        password: '123',
        name: '',
        plan: Plan.student,
        persona: Persona.student,
        grade: 6,
      ),
      throwsA(isA<AuthException>()),
    );
    await AuthService.instance.signUp(
      email: 'dupe@b.com',
      password: 'secret123',
      name: '',
      plan: Plan.student,
      persona: Persona.student,
      grade: 6,
    );
    await expectLater(
      AuthService.instance.signUp(
        email: 'dupe@b.com',
        password: 'secret123',
        name: '',
        plan: Plan.student,
        persona: Persona.student,
        grade: 6,
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test('sign out then sign back in restores the saved plan', () async {
    await AuthService.instance.signUp(
      email: 'aspirant@x.com',
      password: 'secret123',
      name: 'Asp',
      plan: Plan.aspirantPro,
      persona: Persona.aspirant,
    );
    await AuthService.instance.signOut();
    expect(AuthService.instance.isSignedIn, isFalse);
    expect(ProfileService.instance.hasProfile, isFalse);

    final user = await AuthService.instance
        .signIn(email: 'aspirant@x.com', password: 'secret123');
    expect(user.plan, Plan.aspirantPro);
    expect(EntitlementService.instance.plan, Plan.aspirantPro);
    expect(EntitlementService.instance.can(Feature.flashcards), isTrue);
  });

  test('wrong password is rejected', () async {
    await AuthService.instance.signUp(
      email: 'who@x.com',
      password: 'secret123',
      name: '',
      plan: Plan.student,
      persona: Persona.student,
      grade: 7,
    );
    await AuthService.instance.signOut();
    await expectLater(
      AuthService.instance.signIn(email: 'who@x.com', password: 'wrongpass'),
      throwsA(isA<AuthException>()),
    );
  });
}
