import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class SupabaseConfig {
  static const String url = 'https://pccmojwhombigramsnvl.supabase.co';
  static const String anonKey =
      'sb_publishable_yXb5XCUOJoQ2V040aKvezA_sWbWDdM9';
  static const String bucketName = 'cow';
}

// In-memory flag to mark that the app has recognized the session during this runtime.
// This is intentionally not persisted so a hot restart will require re-login.
bool sessionRecognized = false;
