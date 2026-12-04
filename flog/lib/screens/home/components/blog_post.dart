import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../constants.dart';
import '../../../models/article.dart';
import '../../../providers/article_providers.dart';
import '../../../responsive.dart';
import '../../article_detail/article_detail_screen.dart';

class BlogPostCard extends ConsumerWidget {
  final Article blog;

  const BlogPostCard({
    super.key,
    required this.blog,
  });

  Widget _buildImage(String imageSrc) {
    if (imageSrc.startsWith('http://') || imageSrc.startsWith('https://')) {
      return Image.network(
        imageSrc,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFF1E293B),
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image, color: Colors.white54, size: 36),
        ),
      );
    }
    return Image.asset(
      imageSrc,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFF1E293B),
        alignment: Alignment.center,
        child: const Icon(Icons.shield_outlined, color: kPrimaryCyan, size: 36),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: kDefaultPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image & Badges
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: AspectRatio(
                  aspectRatio: Responsive.isMobile(context) ? 1.8 : 2.1,
                  child: _buildImage(blog.image),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: Wrap(
                  spacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: kDarkBlackColor.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        blog.category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    if (blog.severity != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: getSeverityColor(blog.severity),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          blog.severity!.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (blog.isLinkOnly)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFA855F7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.link, size: 12, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              blog.sourceDomain ?? 'LINK',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          // Card Content
          Padding(
            padding: const EdgeInsets.all(kDefaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date & Read Time
                Row(
                  children: [
                    Text(
                      blog.date,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kMutedTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(width: 8),
                    const Text('•', style: TextStyle(color: kMutedTextColor)),
                    const SizedBox(width: 8),
                    Text(
                      blog.readTime,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: kMutedTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    if (blog.cveId != null) ...[
                      const SizedBox(width: 8),
                      const Text('•', style: TextStyle(color: kMutedTextColor)),
                      const SizedBox(width: 8),
                      Text(
                        blog.cveId!,
                        style: const TextStyle(
                          color: kSeverityCritical,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),

                // Title
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ArticleDetailScreen(article: blog),
                      ),
                    );
                  },
                  child: Text(
                    blog.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.isDesktop(context) ? 26 : 20,
                      fontFamily: "Raleway",
                      color: kDarkBlackColor,
                      height: 1.3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  blog.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    height: 1.6,
                    color: kBodyTextColor,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: kDefaultPadding),

                // Footer Actions
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ArticleDetailScreen(article: blog),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      child: Container(
                        padding: const EdgeInsets.only(bottom: kDefaultPadding / 4),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: kPrimaryColor, width: 2.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              blog.isLinkOnly ? "Open Intel Source" : "Read Advisory",
                              style: const TextStyle(
                                color: kDarkBlackColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              blog.isLinkOnly ? Icons.open_in_new : Icons.arrow_forward,
                              size: 16,
                              color: kPrimaryColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Likes
                    InkWell(
                      onTap: () {
                        ref.read(articlesNotifierProvider.notifier).likeArticle(blog.id);
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              "assets/icons/feather_thumbs-up.svg",
                              width: 18,
                              height: 18,
                            ),
                            if (blog.likes > 0) ...[
                              const SizedBox(width: 6),
                              Text(
                                '${blog.likes}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: kDarkBlackColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Copy link
                    IconButton(
                      tooltip: 'Copy reference link',
                      icon: SvgPicture.asset(
                        "assets/icons/feather_share-2.svg",
                        width: 18,
                        height: 18,
                      ),
                      onPressed: () {
                        final link = blog.sourceUrl ?? 'https://cyberintel.blog/advisory/${blog.id}';
                        Clipboard.setData(ClipboardData(text: link));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: kDarkBlackColor,
                            content: Text('Advisory link copied to clipboard!'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
