import 'package:flutter/material.dart';

import 'app.dart';
import 'services/app_settings_service.dart';
import 'services/auth_service.dart';
import 'services/entitlement_service.dart';
import 'services/game_service.dart';
import 'services/library_service.dart';
import 'services/profile_service.dart';
import 'services/quiz_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load persisted state before the first frame so we can route straight to
  // onboarding or the home shell without a flash. Profile loads first because
  // the entitlement defaults derive from the persona.
  await ProfileService.instance.load();
  await Future.wait([
    LibraryService.instance.load(),
    QuizService.instance.load(),
    GameService.instance.load(),
    EntitlementService.instance.load(),
    AppSettingsService.instance.load(),
    AuthService.instance.load(),
  ]);
  runApp(const BhuGyanApp());
}
