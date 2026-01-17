import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:th_cow_passport/routes/app_router.dart';
import 'package:th_cow_passport/ui/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://pccmojwhombigramsnvl.supabase.co',
    anonKey: 'sb_publishable_yXb5XCUOJoQ2V040aKvezA_sWbWDdM9',
  );
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'CowD',
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
