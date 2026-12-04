import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'constants.dart';
import 'providers/article_providers.dart';
import 'screens/admin/admin_portal_screen.dart';
import 'screens/main/main_screen.dart';
import 'services/nosql_database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive NoSQL Database
  await Hive.initFlutter();
  final dbService = NoSqlDatabaseService();
  await dbService.init();

  runApp(
    ProviderScope(
      overrides: [
        databaseServiceProvider.overrideWithValue(dbService),
      ],
      child: const CyberBlogApp(),
    ),
  );
}

class CyberBlogApp extends StatelessWidget {
  const CyberBlogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CyberSec Dispatch | Threat Intelligence & Vulnerability Advisories',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: kPrimaryColor,
        scaffoldBackgroundColor: kBgColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimaryColor,
          primary: kPrimaryColor,
          secondary: kPrimaryCyan,
          surface: Colors.white,
        ),
        fontFamily: 'Raleway',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: kBodyTextColor),
          bodyMedium: TextStyle(color: kBodyTextColor),
          headlineSmall: TextStyle(color: kDarkBlackColor, fontWeight: FontWeight.bold),
        ),
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        // Direct secret routing support: /admin, /portal, /secret-admin
        if (settings.name == '/admin' ||
            settings.name == '/portal' ||
            settings.name == '/secret-admin') {
          return MaterialPageRoute(
            builder: (_) => const AdminPortalScreen(),
          );
        }
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
        );
      },
    );
  }
}
