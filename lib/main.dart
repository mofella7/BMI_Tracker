import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/index_controller.dart';
import 'providers/settings_controller.dart';
import 'providers/auth_controller.dart';
import 'main_wrapper.dart';
import 'features/auth/screens/auth_screen.dart';

// async main to initialize Firebase
void main() async {
  // Ensure the app is initialized before running
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp();
  runApp(
    MultiProvider(
      providers: [
        // Initialize AuthController
        ChangeNotifierProvider(create: (_) => AuthController()),
        // Initialize SettingsController
        ChangeNotifierProvider(create: (_) => SettingsController()),
        // ProxyProvider ensures BmiController gets updates from AuthController
        ChangeNotifierProxyProvider<AuthController, BmiController>(
          create: (_) => BmiController(),
          // Initialize BmiController
          update: (_, auth, previous) => previous!..updateAuth(auth),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  // Build the app
  Widget build(BuildContext context) {
    return Consumer<SettingsController>(
      builder: (context, settings, child) {
        return MaterialApp(
          title: 'Indexly',
          // Remove the debug banner
          debugShowCheckedModeBanner: false,
          theme: settings.themeData,
          // Set the home screen depending on the auth state
          home: const AuthWrapper(),
        );
      },
    );
  }
}

// AuthWrapper checks the auth state and shows the appropriate screen
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the auth controller
    final auth = Provider.of<AuthController>(context);

    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!auth.isAuthenticated) {
      return const AuthScreen();
    }
    // User is authenticated but profile not loaded yet
    if (auth.currentUserModel == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return const MainWrapper();
  }
}
