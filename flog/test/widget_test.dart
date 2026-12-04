import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flog/main.dart';
import 'package:flog/services/nosql_database_service.dart';
import 'package:flog/providers/article_providers.dart';

void main() {
  testWidgets('CyberBlogApp smoke test', (WidgetTester tester) async {
    final dbService = NoSqlDatabaseService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseServiceProvider.overrideWithValue(dbService),
        ],
        child: const CyberBlogApp(),
      ),
    );

    expect(find.textContaining('CYBERSEC DISPATCH'), findsWidgets);
  });
}
