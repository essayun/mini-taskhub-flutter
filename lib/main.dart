import 'package:flutter/material.dart';
import 'package:mini_taskhub/provider/auth_provider.dart';
import 'package:mini_taskhub/provider/task_provider.dart';
import 'package:mini_taskhub/screen/auth_screen.dart';
import 'package:mini_taskhub/screen/dashboard_screen.dart';
import 'package:mini_taskhub/screen/splash_screen.dart';
import 'package:provider/provider.dart';
import 'package:mini_taskhub/core/supabase_client.dart';
import 'package:mini_taskhub/core/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await SupabaseService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini TaskHub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/auth': (context) => const AuthScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}
