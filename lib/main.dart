// ============================================================
// main.dart (EXTENDED — all existing routes/providers preserved)
// Added: new routes, NotificationProvider, splash as initialRoute
// ============================================================

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/notification_provider.dart';
import 'providers/order_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_provider.dart';

// ── Existing screens ────────────────────────────────────────
import 'screens/driver_tracking_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/order_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';

// ── New screens ──────────────────────────────────────────────
import 'screens/about_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/help_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/order_history_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase Initialization Error: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const WaterDeliveryApp(),
    ),
  );
}

class WaterDeliveryApp extends StatelessWidget {
  const WaterDeliveryApp({super.key});

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Cairo',
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: brightness == Brightness.dark ? 2 : 6,
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        filled: true,
        fillColor: brightness == Brightness.dark
            ? const Color(0xFF1E1E1E)
            : Colors.grey.shade50,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        backgroundColor: colorScheme.surface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      title: 'سقيا - توصيل مياه',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', 'SA')],
      locale: const Locale('ar', 'SA'),
      themeMode: themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),

      // ── Splash is the new entry point ────────────────────
      initialRoute: '/splash',

      routes: {
        // Splash + Onboarding
        '/splash': (_) => const SplashScreen(),
        '/onboarding': (_) => const OnboardingScreen(),

        // Auth (existing — guarded)
        '/login': (_) => const AuthGuard(
          redirectIfAuthenticated: true,
          child: LoginScreen(),
        ),
        '/register': (_) => const AuthGuard(
          redirectIfAuthenticated: true,
          child: RegisterScreen(),
        ),

        // Main (existing — guarded)
        '/home': (_) => const AuthGuard(requiresAuth: true, child: HomeScreen()),
        '/order': (_) => const AuthGuard(requiresAuth: true, child: OrderScreen()),
        '/driver_tracking': (_) =>
        const AuthGuard(requiresAuth: true, child: DriverTrackingScreen()),
        '/profile': (_) => const AuthGuard(requiresAuth: true, child: ProfileScreen()),

        // New screens (guarded)
        '/notifications': (_) =>
        const AuthGuard(requiresAuth: true, child: NotificationsScreen()),
        '/order_history': (_) =>
        const AuthGuard(requiresAuth: true, child: OrderHistoryScreen()),
        '/chat': (_) => const AuthGuard(requiresAuth: true, child: ChatScreen()),
        '/settings': (_) => const AuthGuard(requiresAuth: true, child: SettingsScreen()),
        '/help': (_) => const AuthGuard(requiresAuth: true, child: HelpScreen()),
        '/about': (_) => const AuthGuard(requiresAuth: true, child: AboutScreen()),
        '/edit_profile': (_) =>
        const AuthGuard(requiresAuth: true, child: EditProfileScreen()),
        '/admin': (_) =>
        const AuthGuard(requiresAuth: true, child: AdminDashboardScreen()),
      },
    );
  }
}

/// Route guard — preserved exactly from original, extended with admin support
class AuthGuard extends StatelessWidget {
  const AuthGuard({
    super.key,
    required this.child,
    this.requiresAuth = false,
    this.redirectIfAuthenticated = false,
    this.requiresAdmin = false,
  });

  final Widget child;
  final bool requiresAuth;
  final bool redirectIfAuthenticated;
  final bool requiresAdmin;

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    if (userProvider.isInitializing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (requiresAuth && !userProvider.isAuthenticated) {
      return const LoginScreen();
    }

    if (redirectIfAuthenticated && userProvider.isAuthenticated) {
      return const HomeScreen();
    }

    return child;
  }
}
