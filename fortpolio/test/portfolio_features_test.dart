import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fortpolio/main.dart';
import 'package:fortpolio/pages/landing_page.dart';
import 'package:fortpolio/pages/painting_detail_page.dart';
import 'package:fortpolio/providers/theme_provider.dart';
import 'package:fortpolio/utils/wallpaper_resizer.dart';
import 'package:fortpolio/widgets/floating_theme_switcher.dart';
import 'package:fortpolio/widgets/staggered_gallery_grid.dart';

Future<Uint8List> _createSamplePngBytes({
  int width = 120,
  int height = 80,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(
    recorder,
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
  );
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = const Color(0xFFFF7A18),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  testWidgets('FloatingThemeSwitcher toggles between dark and light themes', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pump();

    expect(find.byType(FloatingThemeSwitcher), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(FloatingThemeSwitcher)),
    );
    expect(container.read(themeModeProvider), ThemeMode.dark);

    await tester.tap(find.byType(FloatingThemeSwitcher));
    await tester.pump(const Duration(milliseconds: 300));

    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(find.text('Dark'), findsOneWidget);
  });

  testWidgets(
    'LandingPage has Apps & Pictures tabs and renders StaggeredGalleryGrid on mobile',
    (tester) async {
      tester.view.physicalSize = const Size(420, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LandingPage())),
      );
      await tester.pump();

      // Verify 2 tabs exist
      expect(find.textContaining('Apps ('), findsOneWidget);
      expect(find.textContaining('Pictures ('), findsOneWidget);

      // Mobile width uses StaggeredGalleryGrid
      expect(find.byType(StaggeredGalleryGrid), findsOneWidget);
      expect(find.text('Details'), findsWidgets);
      expect(find.text('Open'), findsWidgets);

      // Switch to Pictures tab
      await tester.tap(find.textContaining('Pictures ('));
      await tester.pumpAndSettle();

      expect(find.text('View'), findsWidgets);
      expect(find.text('Sizes'), findsWidgets);
    },
  );

  testWidgets(
    'PaintingDetailPage shows wallpaper presets and custom size inputs',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: PaintingDetailPage(itemId: '1')),
        ),
      );
      await tester.pump();

      expect(find.text('Download Wallpaper'), findsOneWidget);
      expect(find.textContaining('Mobile HD'), findsOneWidget);
      expect(find.textContaining('Desktop 4K'), findsOneWidget);
      expect(find.text('Custom Size'), findsOneWidget);

      final customChip = find.text('Custom Size');
      await tester.ensureVisible(customChip);
      await tester.tap(customChip);
      await tester.pump();

      expect(find.text('Width (px)'), findsOneWidget);
      expect(find.text('Height (px)'), findsOneWidget);
      expect(find.text('Crop to Fill'), findsOneWidget);
      expect(find.text('Fit Whole'), findsOneWidget);
    },
  );

  test('resizeImageBytes produces exact target dimensions', () async {
    final source = await _createSamplePngBytes(width: 120, height: 80);

    final resized = await resizeImageBytes(
      sourceBytes: source,
      targetWidth: 200,
      targetHeight: 300,
      fitMode: WallpaperFitMode.cover,
    );

    final codec = await ui.instantiateImageCodec(resized);
    final frame = await codec.getNextFrame();
    expect(frame.image.width, 200);
    expect(frame.image.height, 300);
    frame.image.dispose();
    codec.dispose();
  });
}
