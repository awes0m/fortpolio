import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/article.dart';
import '../services/nosql_database_service.dart';
import '../services/url_metadata_service.dart';

final databaseServiceProvider = Provider<NoSqlDatabaseService>((ref) {
  return NoSqlDatabaseService();
});

final urlMetadataServiceProvider = Provider<UrlMetadataService>((ref) {
  return UrlMetadataService();
});

class ArticlesNotifier extends StateNotifier<AsyncValue<List<Article>>> {
  final NoSqlDatabaseService _db;

  ArticlesNotifier(this._db) : super(const AsyncValue.loading()) {
    loadArticles();
  }

  Future<void> loadArticles() async {
    state = const AsyncValue.loading();
    try {
      final list = await _db.getAllArticles();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addArticle(Article article) async {
    try {
      await _db.saveArticle(article);
      await loadArticles();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateArticle(Article article) async {
    try {
      await _db.updateArticle(article);
      await loadArticles();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteArticle(String id) async {
    try {
      await _db.deleteArticle(id);
      await loadArticles();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> togglePublish(String id) async {
    try {
      await _db.togglePublishStatus(id);
      await loadArticles();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> likeArticle(String id) async {
    try {
      await _db.incrementLikes(id);
      final currentList = state.value ?? [];
      final updated = currentList.map((a) {
        if (a.id == id) {
          return a.copyWith(likes: a.likes + 1);
        }
        return a;
      }).toList();
      state = AsyncValue.data(updated);
    } catch (_) {}
  }

  Future<void> resetToDefaults() async {
    try {
      await _db.box.clear();
      await _db.seedInitialCyberArticles();
      await loadArticles();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final articlesNotifierProvider =
    StateNotifierProvider<ArticlesNotifier, AsyncValue<List<Article>>>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return ArticlesNotifier(db);
});

// UI Filters
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');
final selectedTagProvider = StateProvider<String?>((ref) => null);

// All Published Articles (For Public Viewers)
final publishedArticlesProvider = Provider<List<Article>>((ref) {
  final articlesState = ref.watch(articlesNotifierProvider);
  return articlesState.when(
    data: (articles) => articles.where((a) => a.isPublished).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Filtered Public Articles
final filteredArticlesProvider = Provider<List<Article>>((ref) {
  final articles = ref.watch(publishedArticlesProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryProvider);
  final tag = ref.watch(selectedTagProvider);

  return articles.where((article) {
    final matchesCategory = category == 'All' || article.category == category;
    final matchesTag = tag == null || article.tags.contains(tag);
    final matchesQuery = query.isEmpty ||
        article.title.toLowerCase().contains(query) ||
        article.description.toLowerCase().contains(query) ||
        article.category.toLowerCase().contains(query) ||
        (article.cveId != null && article.cveId!.toLowerCase().contains(query)) ||
        article.tags.any((t) => t.toLowerCase().contains(query));

    return matchesCategory && matchesTag && matchesQuery;
  }).toList();
});

// Recent Articles
final recentArticlesProvider = Provider<List<Article>>((ref) {
  final articles = ref.watch(publishedArticlesProvider);
  return articles.take(4).toList();
});

// Category Counts
final categoryCountsProvider = Provider<Map<String, int>>((ref) {
  final articles = ref.watch(publishedArticlesProvider);
  final Map<String, int> counts = {
    'All': articles.length,
    'Threat Intel': 0,
    'Zero-Day Research': 0,
    'Cloud Security': 0,
    'Vulnerabilities': 0,
    'Incident Response': 0,
  };

  for (final a in articles) {
    if (counts.containsKey(a.category)) {
      counts[a.category] = (counts[a.category] ?? 0) + 1;
    } else {
      counts[a.category] = 1;
    }
  }

  return counts;
});

// Menu state
final activeMenuIndexProvider = StateProvider<int>((ref) => 4); // Default to "Blog"
