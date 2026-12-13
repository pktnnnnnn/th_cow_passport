import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:th_cow_passport/routes/app_router.dart';
import 'package:th_cow_passport/services/auth/auth_provider.dart';
import 'package:th_cow_passport/services/auth/auth_service.dart';
import 'package:th_cow_passport/services/profile/models/user_model.dart';
import 'package:th_cow_passport/ui/screens/profile_screen.dart';

class _FakeAuthService extends AuthService {
  int signOutCallCount = 0;

  @override
  String? getCurrentUserEmail() => 'oldfarmer@example.com';

  @override
  Future<void> signOut() async {
    signOutCallCount++;
  }
}

Widget _buildTestApp({
  required List<Override> overrides,
}) {
  final testRouter = GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const Scaffold(body: Text('LOGIN_SCREEN')),
      ),
    ],
  );

  return ProviderScope(
    overrides: overrides,
    child: ScreenUtilInit(
      designSize: const Size(360, 800),
      builder: (context, child) => MaterialApp.router(
        routerConfig: testRouter,
      ),
    ),
  );
}

void main() {
  group('computeAuthRedirect expired session guard', () {
    test('redirects homepage to /login when session is expired or invalid', () {
      // Arrange & Act
      final redirectFromHome = computeAuthRedirect(
        hasValidSession: false,
        isRecoveringPasswordFlag: false,
        matchedLocation: '/',
      );
      final stayOnLogin = computeAuthRedirect(
        hasValidSession: false,
        isRecoveringPasswordFlag: false,
        matchedLocation: '/login',
      );

      // Assert
      expect(redirectFromHome, '/login');
      expect(stayOnLogin, isNull);
    });

    test('redirects /login to homepage only when session is valid', () {
      // Arrange & Act
      final redirectFromLogin = computeAuthRedirect(
        hasValidSession: true,
        isRecoveringPasswordFlag: false,
        matchedLocation: '/login',
      );

      // Assert
      expect(redirectFromLogin, '/');
    });
  });

  group('User.fromMap legacy compatibility', () {
    test('parses lowercase role and nullable timestamps without throwing', () {
      // Arrange
      final legacyMap = <String, dynamic>{
        'id': 'user-123',
        'role': 'farmer',
        'first_name': 'สมชาย',
        'last_name': 'ใจดี',
        'birth_date': 'invalid-date',
      };

      // Act
      final user = User.fromMap(legacyMap);

      // Assert
      expect(user.id, 'user-123');
      expect(user.role, UserRole.FARMER);
      expect(user.birthDate, isNull);
    });
  });

  group('ProfileScreen recovery states', () {
    testWidgets(
      'shows retry and logout buttons when user data is null and signs out on confirm',
      (tester) async {
        // Arrange
        final fakeAuth = _FakeAuthService();
        await tester.pumpWidget(
          _buildTestApp(
            overrides: [
              authServiceProvider.overrideWithValue(fakeAuth),
              currentUserProvider.overrideWith((ref) async => null),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Assert recovery UI is visible
        expect(find.text('ไม่พบข้อมูลผู้ใช้'), findsOneWidget);
        expect(find.text('oldfarmer@example.com'), findsOneWidget);
        expect(find.text('ลองใหม่'), findsOneWidget);
        expect(find.text('ออกจากระบบ'), findsOneWidget);

        // Act: tap logout and confirm dialog
        await tester.tap(find.text('ออกจากระบบ'));
        await tester.pumpAndSettle();
        expect(find.text('ยืนยันออกจากระบบ?'), findsOneWidget);

        await tester.tap(find.widgetWithText(TextButton, 'ออกจากระบบ'));
        await tester.pumpAndSettle();

        // Assert sign out executed and navigated to login
        expect(fakeAuth.signOutCallCount, 1);
        expect(find.text('LOGIN_SCREEN'), findsOneWidget);
      },
    );

    testWidgets(
      'shows retry and logout buttons when loading user data throws an error',
      (tester) async {
        // Arrange
        final fakeAuth = _FakeAuthService();
        await tester.pumpWidget(
          _buildTestApp(
            overrides: [
              authServiceProvider.overrideWithValue(fakeAuth),
              currentUserProvider.overrideWith(
                (ref) => Future<User?>.error(Exception('Network offline')),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Assert error recovery UI includes both Retry and Logout
        expect(find.text('เกิดข้อผิดพลาดในการโหลดข้อมูล'), findsOneWidget);
        expect(find.text('ลองใหม่'), findsOneWidget);
        expect(find.text('ออกจากระบบ'), findsOneWidget);
      },
    );
  });
}
