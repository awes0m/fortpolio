import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/gallery_item.dart';
import '../src/gallery_items_list.dart';

// PROVIDER FAMILY: Retrieve a single item by id for the detail page.
final galleryItemByIdProvider = Provider.family<GalleryItem?, String>((
  ref,
  id,
) {
  final items = ref.watch(galleryProvider);
  for (final item in items) {
    if (item.id == id) return item;
  }
  return null; // Not found
});

/// All app items in the gallery.
final appsGalleryProvider = Provider<List<GalleryItem>>((ref) {
  final items = ref.watch(galleryProvider);
  return items.where((i) => i.type == GalleryItemType.app).toList();
});

/// All picture/painting items in the gallery.
final picturesGalleryProvider = Provider<List<GalleryItem>>((ref) {
  final items = ref.watch(galleryProvider);
  return items.where((i) => i.type == GalleryItemType.painting).toList();
});
