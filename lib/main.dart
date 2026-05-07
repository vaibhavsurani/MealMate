/// ============================================================================
/// MealMate - Main Application Entry Point
/// Initializes Supabase, local DB, and sync service.
/// ============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/navigation/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize sqflite for web platform
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Lock orientation to portrait (mobile only)
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  }

  // Set system UI overlay style for clean light look
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: AppTheme.surfaceCard,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // Initialize Supabase if credentials are provided
  if (AppConstants.supabaseUrl != 'https://YOUR_PROJECT.supabase.co' && 
      AppConstants.supabaseAnonKey != 'YOUR_ANON_KEY') {
    try {
      await Supabase.initialize(
        url: AppConstants.supabaseUrl,
        anonKey: AppConstants.supabaseAnonKey,
      );
    } catch (_) {}
  }

  runApp(
    const ProviderScope(
      child: MealMateApp(),
    ),
  );
}

/// Root application widget
class MealMateApp extends ConsumerWidget {
  const MealMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Determine initial screen based on session
    bool hasSession = false;
    try {
      hasSession = Supabase.instance.client.auth.currentSession != null;
    } catch (_) {}

    return MaterialApp(
      title: 'MealMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: hasSession ? const AppShell() : const AuthScreen(),
    );
  }
}
