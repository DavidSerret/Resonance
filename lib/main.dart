import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/theme_store.dart';
import 'screens/login_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Needed to use the database before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  // Loaded first, so the app never opens with the wrong theme.
  await themeStore.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Builds the whole app again when the theme changes.
    return ListenableBuilder(
      listenable: themeStore,
      builder: (context, _) {
        return MaterialApp(
          title: 'Resonance',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeStore.mode,
          themeAnimationDuration: Duration.zero, // instant change
          builder: _buildStatusBar,
          home: const LoginPage(),
        );
      },
    );
  }

  // Clock and battery icons: dark on the light theme, white on the dark one.
  Widget _buildStatusBar(BuildContext context, Widget? child) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final icons = isDark ? Brightness.light : Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: icons,
        statusBarBrightness: Theme.of(context).brightness, // iOS
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: icons,
      ),
      child: child!,
    );
  }
}
