import 'package:flutter/material.dart';

import '../models/gallery_item.dart';
import '../utils/web_actions.dart';

/// A 2-column interactive staggered (masonry) grid for mobile viewports.
/// Balances items across two columns with varied aspect ratios and
/// interactive per-card action buttons.
class StaggeredGalleryGrid extends StatelessWidget {
  final List<GalleryItem> items;
  final void Function(GalleryItem) onItemTap;

  const StaggeredGalleryGrid({
    super.key,
    required this.items,
    required this.onItemTap,
  });

  static const _pictureAspects = [0.78, 1.05, 0.86, 1.18];
  static const _appAspects = [1.22, 0.96, 1.12, 1.32];

  double _aspectFor(GalleryItem item, int index) {
    final list = item.type == GalleryItemType.painting
        ? _pictureAspects
        : _appAspects;
    return list[index % list.length];
  }

  @override
  Widget build(BuildContext context) {
    final leftColumn = <Widget>[];
    final rightColumn = <Widget>[];
    double leftHeight = 0;
    double rightHeight = 0;

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final aspect = _aspectFor(item, i);
      // Estimate relative card height: inverse of aspect ratio + text/buttons area
      final estimatedHeight = (1.0 / aspect) + 0.75;

      final card = Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _StaggeredCard(
          item: item,
          imageAspectRatio: aspect,
          onTap: () => onItemTap(item),
        ),
      );

      if (leftHeight <= rightHeight) {
        leftColumn.add(card);
        leftHeight += estimatedHeight;
      } else {
        rightColumn.add(card);
        rightHeight += estimatedHeight;
      }
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 88),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Column(children: leftColumn)),
          const SizedBox(width: 12),
          Expanded(child: Column(children: rightColumn)),
        ],
      ),
    );
  }
}

class _StaggeredCard extends StatefulWidget {
  final GalleryItem item;
  final double imageAspectRatio;
  final VoidCallback onTap;

  const _StaggeredCard({
    required this.item,
    required this.imageAspectRatio,
    required this.onTap,
  });

  @override
  State<_StaggeredCard> createState() => _StaggeredCardState();
}

class _StaggeredCardState extends State<_StaggeredCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isPainting = widget.item.type == GalleryItemType.painting;
    final isLive = widget.item.title.contains('[LIVE]');
    final scale = _pressed ? 0.97 : (_hovered ? 1.02 : 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: theme.cardTheme.color ?? colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _hovered || _pressed
                    ? colors.primary.withValues(alpha: 0.7)
                    : colors.onSurface.withValues(alpha: isDark ? 0.08 : 0.1),
                width: _hovered || _pressed ? 1.5 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: isDark ? (_hovered ? 0.45 : 0.3) : 0.08,
                  ),
                  blurRadius: _hovered ? 16 : 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Artwork / App preview with floating badges
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: widget.imageAspectRatio,
                      child: Image.network(
                        widget.item.imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            color: colors.onSurface.withValues(alpha: 0.05),
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stack) {
                          return Container(
                            color: isDark
                                ? Colors.grey.shade900
                                : Colors.grey.shade200,
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: colors.onSurface.withValues(alpha: 0.5),
                            ),
                          );
                        },
                      ),
                    ),
                    // Top-left type badge
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _TypePill(isPainting: isPainting),
                    ),
                    // Top-right LIVE badge for live apps
                    if (isLive)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: Color(0xFF2EE59D),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'LIVE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),

                // Content & Interactive Actions
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.item.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurface.withValues(alpha: 0.72),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: widget.onTap,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                side: BorderSide(
                                  color: colors.onSurface.withValues(alpha: 0.2),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                isPainting ? 'View' : 'Details',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: isPainting
                                  ? widget.onTap
                                  : () => openInNewTab(widget.item.link),
                              icon: Icon(
                                isPainting
                                    ? Icons.wallpaper_rounded
                                    : Icons.launch_rounded,
                                size: 14,
                              ),
                              label: Text(
                                isPainting ? 'Sizes' : 'Open',
                                style: const TextStyle(fontSize: 12),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: isPainting
                                    ? colors.primary
                                    : colors.secondary,
                                foregroundColor: isPainting
                                    ? colors.onPrimary
                                    : colors.onSecondary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                minimumSize: const Size(0, 32),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  final bool isPainting;
  const _TypePill({required this.isPainting});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPainting ? colors.primary : colors.secondary,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        isPainting ? 'Picture' : 'App',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isPainting ? colors.onPrimary : colors.onSecondary,
        ),
      ),
    );
  }
}
