import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/theme.dart';
import 'config/constants.dart';
import 'core/api/api_client.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/widgets/navigation/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize API client
  ApiClient.instance.setBaseUrl(AppConstants.apiBaseUrl);

  runApp(
    const ProviderScope(
      child: SikaExpensesApp(),
    ),
  );
}

class SikaExpensesApp extends StatelessWidget {
  const SikaExpensesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Business Padi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final uri = Uri.parse(settings.name ?? '/');

        if (uri.path == '/login') {
          final refCode = uri.queryParameters['ref'];
          return MaterialPageRoute(
            builder: (_) => LoginScreen(referralCode: refCode),
            settings: settings,
          );
        }

        return MaterialPageRoute(
          builder: (_) => const AppShell(),
          settings: settings,
        );
      },
    );
  }
}
