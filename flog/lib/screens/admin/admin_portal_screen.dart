import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants.dart';
import '../../../models/article.dart';
import '../../../providers/admin_auth_provider.dart';
import '../../../providers/article_providers.dart';
import '../article_detail/article_detail_screen.dart';
import 'components/article_editor_modal.dart';

class AdminPortalScreen extends ConsumerStatefulWidget {
  const AdminPortalScreen({super.key});

  @override
  ConsumerState<AdminPortalScreen> createState() => _AdminPortalScreenState();
}

class _AdminPortalScreenState extends ConsumerState<AdminPortalScreen> {
  String _filter = 'All'; // All, Published, Draft, Links
  String _search = '';

  Widget _buildImage(String imageSrc) {
    if (imageSrc.startsWith('http://') || imageSrc.startsWith('https://')) {
      return Image.network(
        imageSrc,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFF1E293B),
          child: const Icon(Icons.broken_image, color: Colors.white54, size: 24),
        ),
      );
    }
    return Image.asset(
      imageSrc,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: const Color(0xFF1E293B),
        child: const Icon(Icons.shield_outlined, color: kPrimaryCyan, size: 24),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Article article) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kDarkBlackColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: kSeverityCritical),
            SizedBox(width: 8),
            Text('Confirm Deletion', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${article.title}"? This action cannot be undone.',
          style: const TextStyle(color: kMutedTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kSeverityCritical),
            onPressed: () {
              ref.read(articlesNotifierProvider.notifier).deleteArticle(article.id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: kSeverityCritical,
                  content: Text('Deleted "${article.title}"'),
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kDarkBlackColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Reset to Initial Seed Data?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will clear current database edits and reload the default cybersecurity articles into NoSQL storage.',
          style: TextStyle(color: kMutedTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor),
            onPressed: () {
              ref.read(articlesNotifierProvider.notifier).resetToDefaults();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: kPrimaryEmerald,
                  content: Text('Database reset to fresh cybersecurity seed data!'),
                ),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(adminAuthProvider);

    // If unauthenticated, guard screen
    if (!authState.isAuthenticated) {
      return Scaffold(
        backgroundColor: kDarkBlackColor,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_clock, size: 64, color: kSeverityCritical),
              const SizedBox(height: 16),
              const Text(
                'ACCESS RESTRICTED',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'You must authenticate with the administrator passcode.',
                style: TextStyle(color: kMutedTextColor),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                ),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Return to Blog'),
              ),
            ],
          ),
        ),
      );
    }

    final articlesAsync = ref.watch(articlesNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF090D16),
        elevation: 0,
        titleSpacing: 24,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: kPrimaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: kPrimaryColor.withValues(alpha: 0.4)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.terminal, color: kPrimaryColor, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'ADMIN PORTAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: kPrimaryEmerald.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'SESSION ACTIVE',
                style: TextStyle(
                  color: kPrimaryEmerald,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.visibility_outlined, size: 18, color: kPrimaryCyan),
            label: const Text('View Public Blog', style: TextStyle(color: kPrimaryCyan)),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Reset DB to Defaults',
            icon: const Icon(Icons.restart_alt, color: Colors.white70),
            onPressed: () => _confirmReset(context),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Logout Admin',
            icon: const Icon(Icons.power_settings_new, color: kSeverityCritical),
            onPressed: () {
              ref.read(adminAuthProvider.notifier).logout();
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: articlesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: kPrimaryCyan),
        ),
        error: (err, _) => Center(
          child: Text('Error loading articles: $err', style: const TextStyle(color: Colors.white)),
        ),
        data: (articles) {
          final totalCount = articles.length;
          final publishedCount = articles.where((a) => a.isPublished).length;
          final draftCount = totalCount - publishedCount;
          final linkCount = articles.where((a) => a.isLinkOnly).length;

          // Filter articles
          final filtered = articles.where((a) {
            if (_filter == 'Published' && !a.isPublished) return false;
            if (_filter == 'Draft' && a.isPublished) return false;
            if (_filter == 'Links' && !a.isLinkOnly) return false;

            if (_search.isNotEmpty) {
              final q = _search.toLowerCase();
              final matches = a.title.toLowerCase().contains(q) ||
                  a.category.toLowerCase().contains(q) ||
                  (a.cveId != null && a.cveId!.toLowerCase().contains(q));
              if (!matches) return false;
            }
            return true;
          }).toList();

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kMaxWidth),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // KPI Overview Cards
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 700;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          _buildKpiCard(
                            title: 'TOTAL ARTICLES',
                            value: '$totalCount',
                            subtitle: 'In NoSQL Database',
                            icon: Icons.article,
                            color: kPrimaryCyan,
                            width: isNarrow ? constraints.maxWidth : (constraints.maxWidth - 48) / 4,
                          ),
                          _buildKpiCard(
                            title: 'PUBLISHED (LIVE)',
                            value: '$publishedCount',
                            subtitle: 'Visible to public readers',
                            icon: Icons.check_circle_outline,
                            color: kPrimaryEmerald,
                            width: isNarrow ? constraints.maxWidth : (constraints.maxWidth - 48) / 4,
                          ),
                          _buildKpiCard(
                            title: 'DRAFTS',
                            value: '$draftCount',
                            subtitle: 'Pending review / release',
                            icon: Icons.edit_note,
                            color: Colors.amber,
                            width: isNarrow ? constraints.maxWidth : (constraints.maxWidth - 48) / 4,
                          ),
                          _buildKpiCard(
                            title: 'LINK-ONLY ARTICLES',
                            value: '$linkCount',
                            subtitle: 'Auto-fetched external advisories',
                            icon: Icons.link,
                            color: const Color(0xFFA855F7),
                            width: isNarrow ? constraints.maxWidth : (constraints.maxWidth - 48) / 4,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),

                  // Action Header & Filters
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'ADVISORY MANAGEMENT',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            ElevatedButton.icon(
                              onPressed: () => ArticleEditorModal.show(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPrimaryColor,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.add, size: 20),
                              label: const Text(
                                'Create New Advisory',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            // Search bar
                            Expanded(
                              flex: 3,
                              child: TextField(
                                onChanged: (val) => setState(() => _search = val.trim()),
                                style: const TextStyle(color: Colors.white, fontSize: 13.5),
                                decoration: InputDecoration(
                                  hintText: 'Search advisories, CVEs, categories...',
                                  hintStyle: const TextStyle(color: Color(0xFF64748B)),
                                  prefixIcon: const Icon(Icons.search,
                                      color: Color(0xFF64748B), size: 18),
                                  filled: true,
                                  fillColor: const Color(0xFF0F172A),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(color: Color(0xFF334155)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Filter Pills
                            Wrap(
                              spacing: 8,
                              children: ['All', 'Published', 'Draft', 'Links'].map((pill) {
                                final isSelected = _filter == pill;
                                return ChoiceChip(
                                  label: Text(pill),
                                  selected: isSelected,
                                  selectedColor: kPrimaryColor,
                                  backgroundColor: const Color(0xFF0F172A),
                                  labelStyle: TextStyle(
                                    color: isSelected ? Colors.white : kMutedTextColor,
                                    fontSize: 12.5,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  onSelected: (_) => setState(() => _filter = pill),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Articles List Table
                  if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(48),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.inbox, size: 48, color: Color(0xFF64748B)),
                          SizedBox(height: 12),
                          Text(
                            'No advisories found matching the criteria.',
                            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 15),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filtered.map((article) => _buildArticleRow(article)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleRow(Article article) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: article.isPublished ? const Color(0xFF334155) : Colors.amber.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Thumbnail Preview
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 80,
              height: 60,
              child: _buildImage(article.image),
            ),
          ),
          const SizedBox(width: 16),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Category Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: kPrimaryCyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        article.category.toUpperCase(),
                        style: const TextStyle(
                          color: kPrimaryCyan,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Severity Pill
                    if (article.severity != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: getSeverityColor(article.severity).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          article.severity!.toUpperCase(),
                          style: TextStyle(
                            color: getSeverityColor(article.severity),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],

                    // Format Indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: article.isLinkOnly
                            ? const Color(0xFFA855F7).withValues(alpha: 0.15)
                            : const Color(0xFF3B82F6).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        article.isLinkOnly
                            ? 'LINK (${article.sourceDomain ?? "External"})'
                            : 'FORMATTED ARTICLE',
                        style: TextStyle(
                          color: article.isLinkOnly
                              ? const Color(0xFFD8B4FE)
                              : const Color(0xFF93C5FD),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (article.cveId != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        article.cveId!,
                        style: const TextStyle(
                          color: Color(0xFFFCA5A5),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  article.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${article.date} • ${article.author} • ${article.readTime} • ${article.likes} likes',
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Published / Draft Switch
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                article.isPublished ? 'PUBLISHED' : 'DRAFT',
                style: TextStyle(
                  color: article.isPublished ? kPrimaryEmerald : Colors.amber,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              Switch(
                value: article.isPublished,
                activeThumbColor: kPrimaryEmerald,
                inactiveThumbColor: Colors.amber,
                onChanged: (val) {
                  ref.read(articlesNotifierProvider.notifier).togglePublish(article.id);
                },
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Actions
          IconButton(
            tooltip: 'Preview Advisory',
            icon: const Icon(Icons.remove_red_eye_outlined, color: kPrimaryCyan),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => ArticleDetailScreen(article: article),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Edit Advisory',
            icon: const Icon(Icons.edit_outlined, color: Colors.white70),
            onPressed: () {
              ArticleEditorModal.show(context, article: article);
            },
          ),
          IconButton(
            tooltip: 'Delete Advisory',
            icon: const Icon(Icons.delete_outline, color: kSeverityCritical),
            onPressed: () => _confirmDelete(context, article),
          ),
        ],
      ),
    );
  }
}
