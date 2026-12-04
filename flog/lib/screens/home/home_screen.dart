import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants.dart';
import '../../providers/article_providers.dart';
import '../../responsive.dart';
import 'components/blog_post.dart';
import 'components/categories.dart';
import 'components/recent_posts.dart';
import 'components/search.dart';
import 'components/threat_level_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(filteredArticlesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Pills Bar
        Container(
          margin: const EdgeInsets.only(bottom: kDefaultPadding),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.tune, size: 18, color: kPrimaryColor),
              const SizedBox(width: 8),
              const Text(
                'FILTER:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: kDarkBlackColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      'All',
                      'Threat Intel',
                      'Zero-Day Research',
                      'Cloud Security',
                      'Vulnerabilities',
                      'Incident Response',
                    ].map((cat) {
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: kPrimaryColor,
                          backgroundColor: const Color(0xFFF1F5F9),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : kDarkBlackColor,
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) {
                            ref.read(selectedCategoryProvider.notifier).state = cat;
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Main Content Row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Articles Feed
            Expanded(
              flex: 2,
              child: articles.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(48),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.security, size: 64, color: kMutedTextColor),
                          const SizedBox(height: 16),
                          const Text(
                            'No Advisories Found',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: kDarkBlackColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            searchQuery.isNotEmpty
                                ? 'No articles match "$searchQuery" under "$selectedCategory".'
                                : 'No articles currently available in this category.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: kBodyTextColor),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryColor,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              ref.read(selectedCategoryProvider.notifier).state = 'All';
                              ref.read(searchQueryProvider.notifier).state = '';
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: articles
                          .map((article) => BlogPostCard(blog: article))
                          .toList(),
                    ),
            ),

            if (!Responsive.isMobile(context))
              const SizedBox(width: kDefaultPadding),

            // Sidebar (Desktop & Tablet)
            if (!Responsive.isMobile(context))
              const Expanded(
                child: Column(
                  children: [
                    ThreatLevelCard(),
                    SizedBox(height: kDefaultPadding),
                    Search(),
                    SizedBox(height: kDefaultPadding),
                    Categories(),
                    SizedBox(height: kDefaultPadding),
                    RecentPosts(),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
