import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:request_handling_app/providers/theme_provider.dart';
import 'package:request_handling_app/providers/auth_provider.dart';
import 'package:request_handling_app/screens/login_screen.dart';
import 'package:request_handling_app/screens/home_screen.dart';
import 'package:request_handling_app/utils/theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: RequestHandlingApp(),
    ),
  );
}

class RequestHandlingApp extends ConsumerWidget {
  const RequestHandlingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeProvider);
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'Request Handling App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      // Force LTR text direction
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: child!,
        );
      },
      home: authState.when(
        data: (user) => user != null ? const HomeScreen() : const LoginScreen(),
        loading: () => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
        error: (error, stack) => Scaffold(
          body: Center(
            child: Text('Error: $error'),
          ),
        ),
      ),
    );
  }
}
