import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/gallery_item.dart';
import '../providers/gallery_provider.dart';
import '../utils/utils.dart';
import '../widgets/staggered_gallery_grid.dart';
import '../widgets/walkman_album.dart';

// Tracks whether the orientation tip banner has been dismissed by the user
final orientationTipDismissedProvider = StateProvider<bool>((ref) => false);

class LandingPage extends ConsumerWidget {
  const LandingPage({super.key});

  // INTERACTION: If app => go to app detail; if picture => go to detail route.
  void _onItemSelected(BuildContext context, GalleryItem item) {
    if (item.type == GalleryItemType.app) {
      Navigator.of(context).pushNamed('/app/${item.id}');
    } else {
      Navigator.of(context).pushNamed('/painting/${item.id}');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apps = ref.watch(appsGalleryProvider);
    final pictures = ref.watch(picturesGalleryProvider);

    final media = MediaQuery.of(context);
    final isPortrait = media.orientation == Orientation.portrait;
    final isNarrow = media.size.width < 600;

    final tipDismissed = ref.watch(orientationTipDismissedProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              appLogoCircle,
              const SizedBox(width: 10),
              const Flexible(
                child: Text(
                  'Som Home - A Creative Gully',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 22, fontFamily: 'Pacifico'),
                ),
              ),
            ],
          ),
          centerTitle: true,
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.apps_rounded),
                text: 'Apps (${apps.length})',
              ),
              Tab(
                icon: const Icon(Icons.photo_library_rounded),
                text: 'Pictures (${pictures.length})',
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            // Theme-aware subtle backdrop gradient
            const _Backdrop(),

            // Two-tab content: Apps & Pictures
            TabBarView(
              // Prevent TabBarView horizontal swipe from stealing WalkmanAlbum's PageView drag
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _GalleryTabContent(
                  key: const ValueKey('apps_tab'),
                  items: apps,
                  emptyLabel: 'No apps available yet',
                  onItemTap: (item) => _onItemSelected(context, item),
                ),
                _GalleryTabContent(
                  key: const ValueKey('pictures_tab'),
                  items: pictures,
                  emptyLabel: 'No pictures available yet',
                  onItemTap: (item) => _onItemSelected(context, item),
                ),
              ],
            ),

            // Orientation tip banner (mobile portrait only)
            if (isNarrow && isPortrait && !tipDismissed)
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: _OrientationTipBanner(
                    onDismiss: () =>
                        ref
                                .read(orientationTipDismissedProvider.notifier)
                                .state =
                            true,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GalleryTabContent extends StatelessWidget {
  final List<GalleryItem> items;
  final String emptyLabel;
  final void Function(GalleryItem) onItemTap;

  const _GalleryTabContent({
    super.key,
    required this.items,
    required this.emptyLabel,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _EmptyState(label: emptyLabel);
    }

    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth.clamp(320.0, 1600.0);
          if (maxWidth < 600) {
            return StaggeredGalleryGrid(
              items: items,
              onItemTap: onItemTap,
            );
          } else {
            return SizedBox(
              width: maxWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 24,
                ),
                child: WalkmanAlbum(
                  items: items,
                  onItemTap: onItemTap,
                ),
              ),
            );
          }
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String label;
  const _EmptyState({required this.label});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 40,
            color: onSurface.withValues(alpha: 0.38),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(color: onSurface.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}

/// Top-of-screen, dismissible banner recommending landscape on mobile portrait
class _OrientationTipBanner extends StatelessWidget {
  final VoidCallback onDismiss;
  const _OrientationTipBanner({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: colors.inverseSurface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.screen_rotation,
              size: 20,
              color: colors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'For a better experience, rotate to Landscape mode.',
                style: TextStyle(
                  fontSize: 13,
                  color: colors.onInverseSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
            IconButton(
              tooltip: 'Dismiss',
              icon: Icon(
                Icons.close,
                size: 18,
                color: colors.onInverseSurface,
              ),
              onPressed: onDismiss,
            ),
          ],
        ),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.2),
          radius: 1.0,
          colors: isDark
              ? const [Color(0xFF111317), Color(0xFF0C0D10)]
              : const [Color(0xFFFFFFFF), Color(0xFFEEF1F7)],
        ),
      ),
    );
  }
}
