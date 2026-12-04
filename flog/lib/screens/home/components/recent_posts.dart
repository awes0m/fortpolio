import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants.dart';
import '../../../providers/article_providers.dart';
import '../../article_detail/article_detail_screen.dart';
import 'sidebar_container.dart';

class RecentPosts extends ConsumerWidget {
  const RecentPosts({super.key});

  Widget _buildThumb(String imageSrc) {
    if (imageSrc.startsWith('http://') || imageSrc.startsWith('https://')) {
      return Image.network(
        imageSrc,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFF1E293B),
          child: const Icon(Icons.shield_outlined, color: kPrimaryCyan, size: 16),
        ),
      );
    }
    return Image.asset(
      imageSrc,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFF1E293B),
        child: const Icon(Icons.shield_outlined, color: kPrimaryCyan, size: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentArticlesProvider);

    return SidebarContainer(
      title: "Recent Intelligence",
      child: Column(
        children: recent.map((article) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ArticleDetailScreen(article: article),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        width: 64,
                        height: 50,
                        child: _buildThumb(article.image),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                article.category.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: kPrimaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '• ${article.readTime}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: kMutedTextColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            article.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: "Raleway",
                              color: kDarkBlackColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
