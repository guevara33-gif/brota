import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'models/habit.dart';
import 'providers/auth_provider.dart';
import 'providers/habit_provider.dart';
import 'screens/habit_form_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'widgets/brand_image.dart';

/// Brota — rastreador de hábitos con Firebase.
/// Autora: Ana Gabriela Guevara Martinez.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, HabitProvider>(
          create: (_) => HabitProvider(),
          update: (_, AuthProvider auth, HabitProvider? habits) =>
              (habits ?? HabitProvider())..bindUser(auth.uid),
        ),
      ],
      child: const BrotaApp(),
    ),
  );
}

class BrotaApp extends StatelessWidget {
  const BrotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthWrapper(),
      routes: <String, WidgetBuilder>{
        AppConstants.routeLogin: (_) => const LoginScreen(),
        AppConstants.routeRegister: (_) => const RegisterScreen(),
        AppConstants.routeHome: (_) => const HomeScreen(),
      },
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == AppConstants.routeHabitForm) {
          final Object? arg = settings.arguments;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => HabitFormScreen(habit: arg is Habit ? arg : null),
          );
        }
        return null;
      },
    );
  }
}

/// Redirige entre Login y Home según el estado de Firebase Auth.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: BrandImage(asset: AppConstants.imgLogo, size: 96),
            ),
          );
        }
        return snapshot.data != null ? const HomeScreen() : const LoginScreen();
      },
    );
  }
}
