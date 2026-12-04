import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flog/models/article.dart';
import 'package:flog/providers/article_providers.dart';

void main() {
  group('Article Providers & Filtering Tests', () {
    const testArticles = [
      Article(
        id: '1',
        title: 'Zero-Day in Chrome V8 Engine',
        description: 'Type confusion flaw actively exploited in the wild.',
        image: 'assets/images/0.png',
        category: 'Zero-Day Research',
        date: '26 Sep 2026',
        isPublished: true,
        tags: ['V8', 'Chrome', 'Exploit'],
        cveId: 'CVE-2026-1111',
      ),
      Article(
        id: '2',
        title: 'AWS S3 Bucket Leak Exposes Creds',
        description: 'Misconfigured permissions lead to credential exposure.',
        image: 'assets/images/1.png',
        category: 'Cloud Security',
        date: '25 Sep 2026',
        isPublished: true,
        tags: ['AWS', 'S3'],
      ),
      Article(
        id: '3',
        title: 'Internal Red Team Report (Confidential Draft)',
        description: 'Draft notes on internal perimeter testing.',
        image: 'assets/images/2.png',
        category: 'Threat Intel',
        date: '24 Sep 2026',
        isPublished: false, // Draft
        tags: ['RedTeam'],
      ),
    ];

    test('publishedArticlesProvider excludes unpublished drafts', () {
      final container = ProviderContainer(
        overrides: [
          articlesNotifierProvider.overrideWith(
            (ref) => FakeArticlesNotifier(testArticles),
          ),
        ],
      );

      final published = container.read(publishedArticlesProvider);
      expect(published.length, equals(2));
      expect(published.any((a) => a.id == '3'), isFalse);
    });

    test('filteredArticlesProvider filters by category correctly', () {
      final container = ProviderContainer(
        overrides: [
          articlesNotifierProvider.overrideWith(
            (ref) => FakeArticlesNotifier(testArticles),
          ),
        ],
      );

      container.read(selectedCategoryProvider.notifier).state = 'Cloud Security';
      final filtered = container.read(filteredArticlesProvider);

      expect(filtered.length, equals(1));
      expect(filtered.first.title, contains('AWS S3'));
    });

    test('filteredArticlesProvider matches title, description, or CVE search queries', () {
      final container = ProviderContainer(
        overrides: [
          articlesNotifierProvider.overrideWith(
            (ref) => FakeArticlesNotifier(testArticles),
          ),
        ],
      );

      container.read(searchQueryProvider.notifier).state = 'CVE-2026-1111';
      final matchedCve = container.read(filteredArticlesProvider);
      expect(matchedCve.length, equals(1));
      expect(matchedCve.first.id, equals('1'));

      container.read(searchQueryProvider.notifier).state = 'credential';
      final matchedDesc = container.read(filteredArticlesProvider);
      expect(matchedDesc.length, equals(1));
      expect(matchedDesc.first.id, equals('2'));
    });
  });
}

class FakeArticlesNotifier extends StateNotifier<AsyncValue<List<Article>>>
    implements ArticlesNotifier {
  FakeArticlesNotifier(List<Article> initial) : super(AsyncValue.data(initial));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
