import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/gallery_item.dart';
import '../providers/gallery_provider.dart';
import '../utils/wallpaper_resizer.dart';
import '../utils/web_actions.dart';

class PaintingDetailPage extends ConsumerStatefulWidget {
  final String itemId;
  const PaintingDetailPage({super.key, required this.itemId});

  @override
  ConsumerState<PaintingDetailPage> createState() => _PaintingDetailPageState();
}

class _PaintingDetailPageState extends ConsumerState<PaintingDetailPage> {
  static const int _minDimension = 100;
  static const int _maxDimension = 7680;

  String _selectedPresetId = wallpaperPresets[1].id; // Default: Mobile HD
  bool _useCustomSize = false;
  WallpaperFitMode _fitMode = WallpaperFitMode.cover;
  bool _isDownloading = false;

  late final TextEditingController _widthController;
  late final TextEditingController _heightController;

  @override
  void initState() {
    super.initState();
    _widthController = TextEditingController(text: '1920');
    _heightController = TextEditingController(text: '1080');
  }

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  WallpaperPreset get _activePreset => wallpaperPresets.firstWhere(
        (p) => p.id == _selectedPresetId,
        orElse: () => wallpaperPresets.first,
      );

  (int, int)? _resolveTargetDimensions() {
    if (!_useCustomSize) {
      final preset = _activePreset;
      return (preset.width, preset.height);
    }
    final w = int.tryParse(_widthController.text.trim());
    final h = int.tryParse(_heightController.text.trim());
    if (w == null ||
        h == null ||
        w < _minDimension ||
        h < _minDimension ||
        w > _maxDimension ||
        h > _maxDimension) {
      return null;
    }
    return (w, h);
  }

  void _swapCustomDimensions() {
    final w = _widthController.text;
    _widthController.text = _heightController.text;
    _heightController.text = w;
    setState(() {});
  }

  Future<void> _downloadWallpaper(GalleryItem item) async {
    final dims = _resolveTargetDimensions();
    if (dims == null) {
      _showSnackBar(
        'Enter valid dimensions between $_minDimension and $_maxDimension px.',
        isError: true,
      );
      return;
    }

    final (targetW, targetH) = dims;

    // Original resolution: direct download
    if (!_useCustomSize && targetW == 0 && targetH == 0) {
      downloadFromUrl(
        url: item.link,
        suggestedFileName: '${item.title}.jpg',
      );
      _showSnackBar('Downloading original ${item.title}...');
      return;
    }

    setState(() => _isDownloading = true);
    try {
      final response = await http.get(Uri.parse(item.link));
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final resizedBytes = await resizeImageBytes(
        sourceBytes: response.bodyBytes,
        targetWidth: targetW,
        targetHeight: targetH,
        fitMode: _fitMode,
      );

      final fileName = buildWallpaperFileName(
        title: item.title,
        width: targetW,
        height: targetH,
      );

      downloadBytes(
        bytes: resizedBytes,
        fileName: fileName,
        mimeType: 'image/png',
      );

      _showSnackBar('Downloaded $fileName ($targetW × $targetH)');
    } catch (e) {
      _showSnackBar('Failed to resize/download wallpaper: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = ref.watch(galleryItemByIdProvider(widget.itemId));

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Picture')),
        body: const Center(child: Text('Picture not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Original'),
              onPressed: _isDownloading
                  ? null
                  : () => downloadFromUrl(
                        url: item.link,
                        suggestedFileName: '${item.title}.jpg',
                      ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final horizontalPadding = constraints.maxWidth < 600 ? 12.0 : 24.0;

          final previewSection = _ArtworkPreview(item: item);
          final studioSection = _WallpaperDownloadStudio(
            item: item,
            selectedPresetId: _selectedPresetId,
            useCustomSize: _useCustomSize,
            fitMode: _fitMode,
            isDownloading: _isDownloading,
            widthController: _widthController,
            heightController: _heightController,
            resolvedDimensions: _resolveTargetDimensions(),
            onPresetSelected: (preset) {
              setState(() {
                _useCustomSize = false;
                _selectedPresetId = preset.id;
              });
            },
            onCustomSelected: () {
              setState(() => _useCustomSize = true);
            },
            onFitModeChanged: (mode) {
              setState(() => _fitMode = mode);
            },
            onSwapDimensions: _swapCustomDimensions,
            onCustomTextChanged: () => setState(() {}),
            onDownload: () => _downloadWallpaper(item),
          );

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              16,
              horizontalPadding,
              88,
            ),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: previewSection),
                      const SizedBox(width: 24),
                      Expanded(flex: 2, child: studioSection),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      previewSection,
                      const SizedBox(height: 20),
                      studioSection,
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _ArtworkPreview extends StatelessWidget {
  final GalleryItem item;
  const _ArtworkPreview({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          constraints: const BoxConstraints(maxHeight: 540),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colors.onSurface.withValues(alpha: 0.08),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InteractiveViewer(
            minScale: 0.8,
            maxScale: 4.0,
            child: Image.network(
              item.link,
              fit: BoxFit.contain,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const SizedBox(
                  height: 320,
                  child: Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (context, error, stack) {
                return SizedBox(
                  height: 320,
                  child: Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 48,
                      color: colors.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          item.title,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          item.description,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurface.withValues(alpha: 0.78),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _WallpaperDownloadStudio extends StatelessWidget {
  final GalleryItem item;
  final String selectedPresetId;
  final bool useCustomSize;
  final WallpaperFitMode fitMode;
  final bool isDownloading;
  final TextEditingController widthController;
  final TextEditingController heightController;
  final (int, int)? resolvedDimensions;
  final ValueChanged<WallpaperPreset> onPresetSelected;
  final VoidCallback onCustomSelected;
  final ValueChanged<WallpaperFitMode> onFitModeChanged;
  final VoidCallback onSwapDimensions;
  final VoidCallback onCustomTextChanged;
  final VoidCallback onDownload;

  const _WallpaperDownloadStudio({
    required this.item,
    required this.selectedPresetId,
    required this.useCustomSize,
    required this.fitMode,
    required this.isDownloading,
    required this.widthController,
    required this.heightController,
    required this.resolvedDimensions,
    required this.onPresetSelected,
    required this.onCustomSelected,
    required this.onFitModeChanged,
    required this.onSwapDimensions,
    required this.onCustomTextChanged,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final buttonLabel = () {
      if (isDownloading) return 'Resizing & Preparing...';
      if (resolvedDimensions == null) return 'Enter Valid Size';
      final (w, h) = resolvedDimensions!;
      if (!useCustomSize && w == 0 && h == 0) {
        return 'Download Original';
      }
      return 'Download Wallpaper ($w × $h)';
    }();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.wallpaper_rounded, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Download Wallpaper',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Choose a device preset or enter custom dimensions to download a resized PNG.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 16),

            // Preset size chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...wallpaperPresets.map((preset) {
                  final selected = !useCustomSize && selectedPresetId == preset.id;
                  return ChoiceChip(
                    selected: selected,
                    onSelected: (_) => onPresetSelected(preset),
                    avatar: Icon(
                      preset.icon,
                      size: 16,
                      color: selected ? colors.onPrimary : colors.primary,
                    ),
                    label: Text('${preset.label} (${preset.resolutionLabel})'),
                    selectedColor: colors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? colors.onPrimary : colors.onSurface,
                    ),
                  );
                }),
                ChoiceChip(
                  selected: useCustomSize,
                  onSelected: (_) => onCustomSelected(),
                  avatar: Icon(
                    Icons.tune_rounded,
                    size: 16,
                    color: useCustomSize ? colors.onPrimary : colors.primary,
                  ),
                  label: const Text('Custom Size'),
                  selectedColor: colors.primary,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: useCustomSize ? colors.onPrimary : colors.onSurface,
                  ),
                ),
              ],
            ),

            // Custom width x height inputs
            if (useCustomSize) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: widthController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Width (px)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (_) => onCustomTextChanged(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: IconButton(
                      tooltip: 'Swap Width & Height',
                      onPressed: onSwapDimensions,
                      icon: const Icon(Icons.swap_horiz_rounded),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: heightController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Height (px)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (_) => onCustomTextChanged(),
                    ),
                  ),
                ],
              ),
            ],

            // Fit mode selector (only relevant when resizing)
            if (useCustomSize ||
                (resolvedDimensions != null &&
                    resolvedDimensions!.$1 > 0)) ...[
              const SizedBox(height: 16),
              Text(
                'Resize Fit',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SegmentedButton<WallpaperFitMode>(
                segments: const [
                  ButtonSegment(
                    value: WallpaperFitMode.cover,
                    icon: Icon(Icons.crop_rounded, size: 16),
                    label: Text('Crop to Fill'),
                  ),
                  ButtonSegment(
                    value: WallpaperFitMode.contain,
                    icon: Icon(Icons.fit_screen_rounded, size: 16),
                    label: Text('Fit Whole'),
                  ),
                ],
                selected: {fitMode},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    onFitModeChanged(selection.first);
                  }
                },
              ),
            ],

            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: isDownloading ? null : onDownload,
              icon: isDownloading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onPrimary,
                      ),
                    )
                  : const Icon(Icons.download_rounded),
              label: Text(buttonLabel),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
