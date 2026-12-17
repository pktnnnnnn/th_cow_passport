import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String bucketName = String.fromEnvironment(
    'SUPABASE_BUCKET_NAME',
    defaultValue: 'cow',
  );
  static const String cowVerifyApiUrl = String.fromEnvironment(
    'COW_VERIFY_API_URL',
    defaultValue: 'https://sp2025-cow-ai-api.ngrok.app/verify',
  );

  static void validate() {
    if (url.isEmpty || anonKey.isEmpty) {
      throw StateError(
        'Missing Supabase configuration. Run with: '
        'flutter run --dart-define-from-file=env.json',
      );
    }
  }
}

// In-memory flag to mark that the app has recognized the session during this runtime.
// This is intentionally not persisted so a hot restart will require re-login.
bool sessionRecognized = false;
