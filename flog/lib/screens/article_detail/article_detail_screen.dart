import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants.dart';
import '../../models/article.dart';
import '../../providers/article_providers.dart';
import '../../responsive.dart';

class ArticleDetailScreen extends ConsumerStatefulWidget {
  final Article article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  ConsumerState<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  late Article _currentArticle;

  @override
  void initState() {
    super.initState();
    _currentArticle = widget.article;
  }

  Widget _buildImage(String imageSrc) {
    if (imageSrc.startsWith('http://') || imageSrc.startsWith('https://')) {
      return Image.network(
        imageSrc,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFF1E293B),
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image, color: Colors.white54, size: 48),
        ),
      );
    }
    return Image.asset(
      imageSrc,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFF1E293B),
        alignment: Alignment.center,
        child: const Icon(Icons.shield_outlined, color: kPrimaryCyan, size: 48),
      ),
    );
  }

  Future<void> _launchExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open $url')),
          );
        }
      }
    }
  }

  void _likeArticle() {
    ref.read(articlesNotifierProvider.notifier).likeArticle(_currentArticle.id);
    setState(() {
      _currentArticle = _currentArticle.copyWith(likes: _currentArticle.likes + 1);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: kPrimaryEmerald,
        content: Text('Thank you for rating this threat advisory!'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _copyLink() {
    final link = _currentArticle.sourceUrl ?? 'https://cyberintel.blog/advisory/${_currentArticle.id}';
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: kDarkBlackColor,
        content: Text('Advisory reference link copied to clipboard!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  List<Widget> _renderFormattedContent(String content) {
    if (content.trim().isEmpty) {
      return [
        const Text(
          'No extended technical documentation attached for this advisory.',
          style: TextStyle(color: kMutedTextColor, fontStyle: FontStyle.italic),
        )
      ];
    }

    final widgets = <Widget>[];
    final lines = content.split('\n');
    bool inCodeBlock = false;
    final codeBuffer = StringBuffer();
    String codeLanguage = '';

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      if (line.trim().startsWith('```')) {
        if (inCodeBlock) {
          // Finish current code block
          final codeText = codeBuffer.toString().trimRight();
          widgets.add(_buildCodeBlock(codeText, codeLanguage));
          widgets.add(const SizedBox(height: 18));
          codeBuffer.clear();
          inCodeBlock = false;
        } else {
          // Start code block
          inCodeBlock = true;
          codeLanguage = line.trim().replaceFirst('```', '').trim();
        }
        continue;
      }

      if (inCodeBlock) {
        codeBuffer.writeln(line);
        continue;
      }

      // Headers
      if (line.startsWith('### ')) {
        widgets.add(const SizedBox(height: 20));
        widgets.add(
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                color: kPrimaryColor,
                margin: const EdgeInsets.only(right: 10),
              ),
              Expanded(
                child: Text(
                  line.substring(4),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kDarkBlackColor,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ],
          ),
        );
        widgets.add(const SizedBox(height: 12));
      } else if (line.startsWith('## ')) {
        widgets.add(const SizedBox(height: 24));
        widgets.add(
          Text(
            line.substring(3),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: kDarkBlackColor,
            ),
          ),
        );
        widgets.add(const SizedBox(height: 12));
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6, right: 8),
                  child: Icon(Icons.circle, size: 6, color: kPrimaryColor),
                ),
                Expanded(
                  child: Text(
                    line.substring(2),
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (line.trim().isNotEmpty) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              line,
              style: const TextStyle(
                fontSize: 16,
                height: 1.7,
                color: Color(0xFF374151),
              ),
            ),
          ),
        );
      }
    }

    if (inCodeBlock && codeBuffer.isNotEmpty) {
      widgets.add(_buildCodeBlock(codeBuffer.toString(), codeLanguage));
    }

    return widgets;
  }

  Widget _buildCodeBlock(String code, String language) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Code Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
            ),
            child: Row(
              children: [
                const Icon(Icons.terminal, color: kPrimaryCyan, size: 16),
                const SizedBox(width: 8),
                Text(
                  language.isNotEmpty ? language.toUpperCase() : 'SNIPPET',
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: kDarkBlackColor,
                        content: Text('Code copied to clipboard!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.copy, color: Color(0xFF94A3B8), size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Copy',
                        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Code Text
          Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              code,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                height: 1.5,
                color: Color(0xFFE2E8F0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = _currentArticle;

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kDarkBlackColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          article.category.toUpperCase(),
          style: const TextStyle(
            color: kPrimaryCyan,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Copy Link',
            icon: const Icon(Icons.share, color: Colors.white70),
            onPressed: _copyLink,
          ),
          IconButton(
            tooltip: 'Like Advisory',
            icon: const Icon(Icons.thumb_up_alt_outlined, color: Colors.white70),
            onPressed: _likeArticle,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Header Image
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        child: AspectRatio(
                          aspectRatio: Responsive.isMobile(context) ? 1.6 : 2.2,
                          child: _buildImage(article.image),
                        ),
                      ),
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Row(
                          children: [
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: kDarkBlackColor.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                article.category.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            if (article.severity != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: getSeverityColor(article.severity),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${article.severity!.toUpperCase()} SEVERITY',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Article Content Padding
                  Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Metadata Row
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 14, color: kMutedTextColor),
                            const SizedBox(width: 6),
                            Text(
                              article.date,
                              style: const TextStyle(color: kMutedTextColor, fontSize: 13),
                            ),
                            const SizedBox(width: 16),
                            const Icon(Icons.timer_outlined, size: 14, color: kMutedTextColor),
                            const SizedBox(width: 6),
                            Text(
                              article.readTime,
                              style: const TextStyle(color: kMutedTextColor, fontSize: 13),
                            ),
                            const SizedBox(width: 16),
                            const Icon(Icons.person_outline, size: 14, color: kMutedTextColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                article.author,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    const TextStyle(color: kMutedTextColor, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Title
                        Text(
                          article.title,
                          style: TextStyle(
                            fontSize: Responsive.isDesktop(context) ? 32 : 24,
                            fontWeight: FontWeight.bold,
                            color: kDarkBlackColor,
                            fontFamily: 'Raleway',
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Excerpt Callout
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: const Border(
                              left: BorderSide(color: kPrimaryColor, width: 4),
                            ),
                          ),
                          child: Text(
                            article.description,
                            style: const TextStyle(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                              color: Color(0xFF1E293B),
                              height: 1.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // If Link-Only Article: External Launch Card
                        if (article.isLinkOnly && article.sourceUrl != null) ...[
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFF334155)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.open_in_new, color: kPrimaryCyan, size: 22),
                                    const SizedBox(width: 10),
                                    const Text(
                                      'EXTERNAL INTELLIGENCE SOURCE',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E293B),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        article.sourceDomain ?? 'Verified Source',
                                        style: const TextStyle(
                                          color: kPrimaryCyan,
                                          fontSize: 11,
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'This article links to an external advisory report hosted at: ${article.sourceUrl}',
                                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                                ),
                                const SizedBox(height: 18),
                                ElevatedButton.icon(
                                  onPressed: () => _launchExternalUrl(article.sourceUrl!),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kPrimaryColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: const Icon(Icons.launch, size: 18),
                                  label: const Text(
                                    'Open Original Advisory in Browser',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // If Hand-Formatted: Extended Body
                        if (!article.isLinkOnly) ...[
                          const Divider(color: Color(0xFFE2E8F0), height: 32),
                          ..._renderFormattedContent(article.content),
                          const SizedBox(height: 24),
                        ],

                        // Tags & CVE Footer
                        const Divider(color: Color(0xFFE2E8F0), height: 32),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (article.cveId != null)
                              Chip(
                                backgroundColor: kSeverityCritical.withValues(alpha: 0.15),
                                label: Text(
                                  article.cveId!,
                                  style: const TextStyle(
                                    color: kSeverityCritical,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ...article.tags.map((t) => Chip(
                                  backgroundColor: const Color(0xFFF1F5F9),
                                  label: Text(
                                    '#$t',
                                    style: const TextStyle(
                                      color: Color(0xFF475569),
                                      fontSize: 12,
                                    ),
                                  ),
                                )),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Social Interaction Bar
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              TextButton.icon(
                                onPressed: _likeArticle,
                                icon: const Icon(Icons.thumb_up_alt_outlined,
                                    color: kPrimaryColor, size: 18),
                                label: Text(
                                  '${article.likes} Likes',
                                  style: const TextStyle(
                                    color: kDarkBlackColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: _copyLink,
                                icon: const Icon(Icons.link, color: kBodyTextColor, size: 18),
                                label: const Text(
                                  'Copy Reference',
                                  style: TextStyle(color: kBodyTextColor),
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
            ),
          ),
        ),
      ),
    );
  }
}
