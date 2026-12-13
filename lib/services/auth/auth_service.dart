import 'dart:io';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:th_cow_passport/supabase_config.dart';
import 'package:th_cow_passport/services/profile/models/user_model.dart';

final logger = Logger();

class AuthService {
  static const String _profileColumns =
      'id, role, title, first_name, last_name, birth_date, mobile_phone, address, province, is_dld_verified, dld_verified_at, created_at, updated_at';
  static const String _minimalProfileColumns =
      'id, first_name, last_name, is_dld_verified';

  SupabaseClient get supabaseClient => supabase;

  // Sign up with email, password, and user metadata
  // The Supabase auth trigger will automatically create the user record in the 'users' table
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    try {
      logger.i(
          '[AuthService] Signing up user: $email, name: $firstName $lastName, phone: $phone');
      final response = await supabaseClient.auth.signUp(
        email: email,
        password: password,
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'mobile_phone': phone,
        },
      );

      logger.i(
          '[AuthService.signUp] Sign up returned session: ${supabaseClient.auth.currentSession != null}');
      logger.i('[AuthService.signUp] [SUCCESS] Sign up successful for: $email');

      // Mark session recognized for this runtime so router allows navigation
      if (response.session != null) {
        sessionRecognized = true;
      }

      return response;
    } catch (e) {
      logger.e('[AuthService] Sign up error', error: e);
      rethrow;
    }
  }

  // [DEPRECATED] User record is now created automatically by Supabase trigger
  // This method is kept for backward compatibility but does nothing.
  Future<void> createUserInDatabase({
    String? userId,
    required String firstName,
    required String lastName,
    required String email,
    required UserRole role,
  }) async {
    logger.i(
        '[AuthService.createUserInDatabase] User record is created automatically by trigger. No manual insert needed.');
  }

  // Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      logger.i('[AuthService] Signing in user: $email');
      final response = await supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );
      logger.i('[AuthService.signIn] [SUCCESS] Sign in successful for: $email');
      // Mark session recognized for this runtime so router allows navigation
      sessionRecognized = true;
      return response;
    } catch (e) {
      logger.e('[AuthService] Sign in error', error: e);
      rethrow;
    }
  }

  // Sign in with citizen ID and password
  Future<AuthResponse> signInWithPhone({
    required String phone,
    required String password,
  }) async {
    try {
      logger.i('[AuthService] Attempting lookup for phone: $phone');

      // 1. Lookup email from users table using phone number
      final data = await supabaseClient
          .from('users')
          .select('email')
          .eq('mobile_phone', phone)
          .maybeSingle();

      if (data == null || data['email'] == null) {
        logger.w('[AuthService] No user found with phone: $phone');
        throw 'invalid_credentials';
      }

      final email = data['email'] as String;
      logger.i('[AuthService] Found email for phone: $email');

      // 2. Sign in with the found email
      return await signIn(email: email, password: password);
    } catch (e) {
      if (e is PostgrestException) {
        logger.e('[AuthService] Database error during lookup', error: e);
        throw 'database_error';
      }
      rethrow;
    }
  }
  
  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      logger.i('[AuthService] Requesting password reset for: $email');
      
      // เรียกใช้คำสั่งของ Supabase เพื่อส่งอีเมลรีเซ็ตรหัสผ่าน
      await supabaseClient.auth.resetPasswordForEmail(email);
      
      logger.i('[AuthService.resetPassword] [SUCCESS] Password reset email sent to: $email');
    } catch (e) {
      logger.e('[AuthService] Reset password error', error: e);
      rethrow;
    }
  }

  // Update password
  Future<void> updatePassword(String newPassword) async {
    try {
      logger.i('[AuthService] Updating to new password');
      await supabaseClient.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      logger.i('[AuthService.updatePassword] [SUCCESS] Password updated successfully');
    } catch (e) {
      logger.e('[AuthService] Update password error', error: e);
      rethrow;
    }
  }

  bool _isNetworkError(Object error) {
    if (error is AuthRetryableFetchException || error is SocketException) {
      return true;
    }
    final text = error.toString();
    return text.contains('SocketException') ||
        text.contains('ClientException') ||
        text.contains('Failed host lookup');
  }

  bool isInvalidAuthError(Object error) {
    if (_isNetworkError(error)) return false;
    if (error is AuthException) return true;
    if (error is PostgrestException) {
      return error.code == 'PGRST301' ||
          error.code == 'PGRST302' ||
          error.code == '401' ||
          error.message.toLowerCase().contains('jwt');
    }
    return false;
  }

  Future<void> _clearLocalUserCache({String? userId}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keysToRemove = prefs.getKeys().where((key) {
        if (userId != null && key == 'cached_cows_$userId') return true;
        return key.startsWith('cached_cows_') ||
            key.startsWith('cached_cow_detail_');
      }).toList();

      for (final key in keysToRemove) {
        await prefs.remove(key);
      }
    } catch (e) {
      logger.w('[AuthService] Failed to clear local cache', error: e);
    }
  }

  bool _isPermissionDeniedError(Object error) {
    if (error is PostgrestException) {
      return error.code == '42501' || error.code == '403';
    }
    return false;
  }

  // Remember user across app launches: refresh expired access tokens automatically,
  // and only sign out to /login when the session is actually expired or revoked.
  Future<bool> validateOrRefreshSession() async {
    final session = supabaseClient.auth.currentSession;
    if (session == null) {
      sessionRecognized = false;
      return false;
    }

    try {
      if (session.isExpired) {
        final refreshed = await supabaseClient.auth.refreshSession();
        if (refreshed.session == null || refreshed.session!.isExpired) {
          logger.w('[AuthService] Session refresh returned no valid session; signing out');
          await signOut();
          return false;
        }
      }

      final userResponse = await supabaseClient.auth.getUser();
      if (userResponse.user == null) {
        logger.w('[AuthService] Auth user no longer exists; signing out');
        await signOut();
        return false;
      }

      sessionRecognized = true;
      return true;
    } catch (e) {
      if (_isNetworkError(e) && !session.isExpired) {
        logger.w('[AuthService] Offline with active session; keeping remembered login');
        sessionRecognized = true;
        return true;
      }

      logger.w('[AuthService] Session expired or invalid; signing out to require login', error: e);
      await signOut();
      return false;
    }
  }

  // Sign out with guaranteed local fallback and cache cleanup
  Future<void> signOut() async {
    final userId = supabaseClient.auth.currentUser?.id;
    sessionRecognized = false;
    await _clearLocalUserCache(userId: userId);

    try {
      logger.i('[AuthService] Signing out user');
      await supabaseClient.auth.signOut();
      logger.i('[AuthService.signOut] [SUCCESS] Sign out successful');
    } catch (e) {
      logger.w(
        '[AuthService] Remote sign out failed, forcing local sign out',
        error: e,
      );
      try {
        await supabaseClient.auth.signOut(scope: SignOutScope.local);
      } catch (localError) {
        logger.e('[AuthService] Local sign out error', error: localError);
      }
    }
  }

  // Get current user from auth
  User? getCurrentUser() {
    final session = supabaseClient.auth.currentSession;
    if (session == null) return null;

    // Extract name from email or metadata
    final nameParts =
        session.user.userMetadata?['full_name'] as String? ?? 'User';
    final nameList = nameParts.split(' ');
    final firstName = nameList.isNotEmpty ? nameList.first : 'User';
    final lastName = nameList.length > 1 ? nameList.skip(1).join(' ') : '';

    return User(
      id: session.user.id,
      firstName: firstName,
      lastName: lastName,
      role: UserRole.FARMER,
      mobilePhone: null,
      address: null,
      province: null,
      title: null,
      birthDate: null,
      createdAt: DateTime.now(),
    );
  }

  // Get current user details from database
  Future<User?> getCurrentUserFromDatabase() async {
    var session = supabaseClient.auth.currentSession;
    if (session == null) return null;

    if (session.isExpired) {
      final isValid = await validateOrRefreshSession();
      if (!isValid) return null;
      session = supabaseClient.auth.currentSession;
      if (session == null) return null;
    }

    try {
      final response = await supabaseClient
          .from('users')
          .select(_profileColumns)
          .eq('id', session.user.id)
          .maybeSingle();

      if (response == null) {
        logger.w('[AuthService] No user record in database for id: ${session.user.id}');
        return null;
      }

      return User.fromMap(response);
    } catch (e) {
      logger.e('[AuthService] Failed to load current user from database', error: e);

      if (_isPermissionDeniedError(e)) {
        final fallbackUser = await _loadMinimalUserProfile(session);
        if (fallbackUser != null) return fallbackUser;
        rethrow;
      }

      if (isInvalidAuthError(e)) {
        final isValid = await validateOrRefreshSession();
        if (!isValid) return null;
      }

      rethrow;
    }
  }

  Future<User?> _loadMinimalUserProfile(Session session) async {
    try {
      final minimal = await supabaseClient
          .from('users')
          .select(_minimalProfileColumns)
          .eq('id', session.user.id)
          .maybeSingle();

      if (minimal == null) return null;

      final metadata = session.user.userMetadata ?? const <String, dynamic>{};
      return User.fromMap({
        ...minimal,
        'mobile_phone': metadata['mobile_phone'],
      });
    } catch (fallbackError) {
      logger.w(
        '[AuthService] Minimal user profile query also failed',
        error: fallbackError,
      );
      return null;
    }
  }

  // Check if user is authenticated with a non-expired session
  bool isAuthenticated() {
    final session = supabaseClient.auth.currentSession;
    return session != null && !session.isExpired && sessionRecognized;
  }

  // Get auth user ID
  String? getUserId() {
    return supabaseClient.auth.currentSession?.user.id;
  }

  // Get auth user email
  String? getCurrentUserEmail() {
    return supabaseClient.auth.currentUser?.email;
  }
}
