import 'dart:typed_data';
import 'package:image/image.dart' as img;

enum PixelPalettePreset {
  pokedexWarm('Pokédex Warm'),
  gameBoy('Retro Handheld'),
  vivid16Bit('16-Bit Vivid');

  const PixelPalettePreset(this.label);
  final String label;
}

/// Pure-Dart on-device photo-to-pixel converter and photo compressor.
/// Runs 100% locally in Flutter Web / mobile with zero cloud calls.
class PixelatorService {
  static const List<List<int>> _pokedexWarmPalette = [
    [59, 23, 10],    // espresso ink
    [99, 62, 43],    // dark wood
    [140, 102, 80],  // muted brown
    [253, 244, 220], // warm cream
    [239, 225, 193], // parchment
    [229, 203, 163], // tan
    [247, 203, 168], // light skin
    [223, 171, 133], // warm skin
    [199, 139, 99],  // medium skin
    [140, 90, 60],   // deep skin
    [200, 62, 55],   // pokedex crimson
    [232, 139, 132], // blush rose
    [230, 138, 53],  // amber
    [242, 183, 73],  // gold
    [79, 168, 102],  // emerald
    [46, 115, 65],   // forest green
    [74, 143, 209],  // cobalt
    [82, 214, 244],  // cyan lens
    [140, 94, 184],  // plum
    [31, 36, 48],    // charcoal hair
    [255, 255, 255], // white
  ];

  static const List<List<int>> _gameBoyPalette = [
    [15, 56, 15],
    [48, 98, 48],
    [139, 172, 15],
    [155, 188, 15],
    [224, 240, 180],
  ];

  /// Crops a photo to a centered square, downsamples to [gridSize]x[gridSize],
  /// quantizes to a retro Pokédex palette, and upscales crisp nearest-neighbor PNG.
  Uint8List? pixelatePhoto(
    Uint8List sourceBytes, {
    int gridSize = 16,
    int outputSize = 192,
    PixelPalettePreset preset = PixelPalettePreset.pokedexWarm,
  }) {
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null) return null;

    final baked = img.bakeOrientation(decoded);
    final side = baked.width < baked.height ? baked.width : baked.height;
    final cropped = img.copyCrop(
      baked,
      x: (baked.width - side) ~/ 2,
      y: (baked.height - side) ~/ 2,
      width: side,
      height: side,
    );

    final tiny = img.copyResize(
      cropped,
      width: gridSize,
      height: gridSize,
      interpolation: img.Interpolation.average,
    );

    if (preset == PixelPalettePreset.vivid16Bit) {
      // Posterize to clean 16-bit 5-level per-channel steps
      for (int y = 0; y < tiny.height; y++) {
        for (int x = 0; x < tiny.width; x++) {
          final p = tiny.getPixel(x, y);
          final r = ((p.r.toInt() / 51).round() * 51).clamp(0, 255);
          final g = ((p.g.toInt() / 51).round() * 51).clamp(0, 255);
          final b = ((p.b.toInt() / 51).round() * 51).clamp(0, 255);
          tiny.setPixelRgb(x, y, r, g, b);
        }
      }
    } else {
      final palette = preset == PixelPalettePreset.gameBoy
          ? _gameBoyPalette
          : _pokedexWarmPalette;
      for (int y = 0; y < tiny.height; y++) {
        for (int x = 0; x < tiny.width; x++) {
          final p = tiny.getPixel(x, y);
          final matched = _nearestColor(p.r.toInt(), p.g.toInt(), p.b.toInt(), palette);
          tiny.setPixelRgb(x, y, matched[0], matched[1], matched[2]);
        }
      }
    }

    final crisp = img.copyResize(
      tiny,
      width: outputSize,
      height: outputSize,
      interpolation: img.Interpolation.nearest,
    );
    return Uint8List.fromList(img.encodePng(crisp));
  }

  /// Crops a person's uploaded/taken photo to a centered square and saves it
  /// cleanly as-is (no pixelation) for crisp display in Friendex.
  Uint8List? prepareRawSquareAvatar(Uint8List sourceBytes, {int size = 384}) {
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null) return null;
    final baked = img.bakeOrientation(decoded);
    final side = baked.width < baked.height ? baked.width : baked.height;
    final cropped = img.copyCrop(
      baked,
      x: (baked.width - side) ~/ 2,
      y: (baked.height - side) ~/ 2,
      width: side,
      height: side,
    );
    final resized = side > size
        ? img.copyResize(
            cropped,
            width: size,
            height: size,
            interpolation: img.Interpolation.linear,
          )
        : cropped;
    return Uint8List.fromList(img.encodeJpg(resized, quality: 88));
  }

  /// Compresses an uploaded moment photo for fast local IndexedDB storage.
  Uint8List? compressMomentPhoto(Uint8List sourceBytes, {int maxEdge = 900}) {
    final decoded = img.decodeImage(sourceBytes);
    if (decoded == null) return null;
    final baked = img.bakeOrientation(decoded);
    img.Image resized = baked;
    if (baked.width > maxEdge || baked.height > maxEdge) {
      if (baked.width >= baked.height) {
        resized = img.copyResize(baked, width: maxEdge);
      } else {
        resized = img.copyResize(baked, height: maxEdge);
      }
    }
    return Uint8List.fromList(img.encodeJpg(resized, quality: 78));
  }

  List<int> _nearestColor(int r, int g, int b, List<List<int>> palette) {
    var best = palette.first;
    var bestDist = 1 << 30;
    for (final c in palette) {
      final dr = r - c[0];
      final dg = g - c[1];
      final db = b - c[2];
      // Weighted perceptual RGB distance
      final dist = dr * dr * 2 + dg * dg * 4 + db * db * 3;
      if (dist < bestDist) {
        bestDist = dist;
        best = c;
      }
    }
    return best;
  }
}
