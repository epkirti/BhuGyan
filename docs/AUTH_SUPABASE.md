# Authentication & Supabase

Login is **optional**. Out of the box the app runs on `LocalAuthBackend`
(accounts stored on-device via `shared_preferences`), so the whole
register / log-in / sign-out flow works offline with no server. Guests can skip
auth entirely via **Continue as guest** on the welcome screen.

The code is structured behind an `AuthBackend` interface so switching to real
Supabase is a small, contained change.

## Architecture

| Piece | File | Role |
|------|------|------|
| Config | `lib/config/supabase_config.dart` | Reads `SUPABASE_URL` / `SUPABASE_ANON_KEY` from `--dart-define`. |
| Service | `lib/services/auth_service.dart` | `AuthService` (singleton) + `AuthBackend` interface + `LocalAuthBackend`. Applies the signed-in user's plan + profile to the app. |
| Screens | `lib/screens/auth/` | `welcome_screen`, `register_screen` (stakeholder picker), `login_screen`. |

A user's **stakeholder type** is chosen at registration and maps to a `Plan`
(Free / Student / Aspirant Pro / Educator / Institutional). The demo plan
switcher (Profile → Plan & upgrade) still works for previewing any experience.

## Going live with Supabase — 3 steps

1. **Add the package**

   ```yaml
   # pubspec.yaml
   dependencies:
     supabase_flutter: ^2.5.0
   ```
   then `flutter pub get`.

2. **Implement a `SupabaseAuthBackend`** (implements `AuthBackend`) — map
   `signUp` → `auth.signUp`, `signIn` → `auth.signInWithPassword`,
   `signOut` → `auth.signOut`, and store the extra profile fields
   (name / plan / persona / grade) in a `profiles` table keyed by the user id.
   Initialise Supabase in `main()` and assign the backend **before**
   `AuthService.instance.load()`:

   ```dart
   if (SupabaseConfig.isConfigured) {
     await Supabase.initialize(
       url: SupabaseConfig.url,
       anonKey: SupabaseConfig.anonKey,
     );
     AuthService.instance.backend = SupabaseAuthBackend();
   }
   ```

3. **Run with credentials**

   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://<project>.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=<anon-key>
   ```

### Suggested `profiles` table

| column | type | notes |
|--------|------|-------|
| `id` | uuid (PK) | = `auth.users.id` |
| `email` | text | |
| `name` | text | |
| `plan` | text | enum name, e.g. `institutional` |
| `persona` | text | `student` / `aspirant` / `teacher` |
| `grade` | int | nullable (students only) |

Enable Row Level Security so each row is readable/writable only by its owner.

> Until step 1–3 are done, `SupabaseConfig.isConfigured` is `false` and the app
> keeps using `LocalAuthBackend` — no code change needed to keep developing.
