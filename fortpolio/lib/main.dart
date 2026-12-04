import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pwa_install/pwa_install.dart';

import 'theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'widgets/floating_theme_switcher.dart';
import 'pages/landing_page.dart';
import 'pages/painting_detail_page.dart';
import 'pages/app_detail_page.dart';
import 'pages/hero_page.dart';

void main() {
  PWAInstall().setup(
    installCallback: () {
      debugPrint('APP INSTALLED!');
    },
  );
  // Riverpod root scope
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // ROUTING: Default Flutter routing with onGenerateRoute to support /painting/:id
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Som Home- A Walkman styled Gallery',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            const Positioned(
              right: 16,
              bottom: 16,
              child: SafeArea(child: FloatingThemeSwitcher()),
            ),
          ],
        );
      },
      // Named routes
      routes: {
        '/': (context) => const HeroPage(), // initial: Hero/About page
        '/gallery': (context) => const LandingPage(),
      },
      // Handle dynamic routes like /painting/:id and /app/:id
      onGenerateRoute: (settings) {
        final name = settings.name ?? '/';
        if (name.startsWith('/painting/')) {
          final id = name.split('/').last;
          return PageRouteBuilder(
            settings: settings,
            pageBuilder: (_, __, ___) => PaintingDetailPage(itemId: id),
            transitionsBuilder: (_, animation, __, child) {
              // Smooth fade transition between pages
              return FadeTransition(opacity: animation, child: child);
            },
          );
        } else if (name.startsWith('/app/')) {
          final id = name.split('/').last;
          return PageRouteBuilder(
            settings: settings,
            pageBuilder: (_, __, ___) => AppDetailPage(itemId: id),
            transitionsBuilder: (_, animation, __, child) {
              // Smooth fade transition between pages
              return FadeTransition(opacity: animation, child: child);
            },
          );
        }
        // Fallback
        return MaterialPageRoute(builder: (_) => const HeroPage());
      },
    );
  }
}
