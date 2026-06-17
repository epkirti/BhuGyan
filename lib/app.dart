import 'package:flutter/material.dart';

import 'screens/auth/welcome_screen.dart';
import 'screens/shell_screen.dart';
import 'services/app_settings_service.dart';
import 'services/profile_service.dart';
import 'theme/app_theme.dart';

class BhuGyanApp extends StatelessWidget {
  const BhuGyanApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild on profile (onboarding/reset) and on settings (dark mode / text
    // scale) changes.
    return AnimatedBuilder(
      animation: Listenable.merge(
          [ProfileService.instance, AppSettingsService.instance]),
      builder: (context, _) {
        final settings = AppSettingsService.instance;
        return MaterialApp(
          title: 'BhuGyan',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            // Apply the global text-scale setting across every screen.
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                  textScaler: TextScaler.linear(settings.textScale)),
              child: child!,
            );
          },
          home: ProfileService.instance.hasProfile
              ? const ShellScreen()
              : const WelcomeScreen(),
        );
      },
    );
  }
}
