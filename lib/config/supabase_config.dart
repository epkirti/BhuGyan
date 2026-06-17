/// Supabase connection config.
///
/// Credentials are supplied at build time via --dart-define so secrets never
/// live in source control, e.g.:
///
///   flutter run --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=eyJhbGci...
///
/// When both values are present [isConfigured] is true and the app can use a
/// Supabase-backed auth implementation. Until then auth runs on the local
/// development backend (see [AuthService]) so the whole flow works offline.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String anonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  /// True once real Supabase credentials have been provided at build time.
  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
