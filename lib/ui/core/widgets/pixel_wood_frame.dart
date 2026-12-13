import 'package:flutter/material.dart';
import '../theme/friendex_theme.dart';

/// Signature flat 2D 16-bit wooden-gold double-bezel pixel container frame
/// (Stardew Valley × Pokédex aesthetic — strictly flat 2D, ZERO drop shadows).
class PixelWoodFrame extends StatelessWidget {
  const PixelWoodFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.borderBandWidth = 7,
    this.cavityColor = FriendexColors.cavity,
    this.clipCavity = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Total width from outer edge to inner cavity outline (7 for primary cards, 6 for compact tiles).
  final double borderBandWidth;
  final Color cavityColor;
  final bool clipCavity;

  @override
  Widget build(BuildContext context) {
    final inset = borderBandWidth + 2; // outer band + inner 2px espresso outline
    return CustomPaint(
      painter: _PixelWoodFramePainter(
        bandWidth: borderBandWidth,
        cavityColor: cavityColor,
      ),
      child: Padding(
        padding: EdgeInsets.all(inset),
        child: clipCavity
            ? ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
  }
}

class _PixelWoodFramePainter extends CustomPainter {
  const _PixelWoodFramePainter({
    required this.bandWidth,
    required this.cavityColor,
  });

  final double bandWidth;
  final Color cavityColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const o = 2.0; // outer dark outline thickness
    final bw = bandWidth;
    final stud = (bw - o).clamp(3.0, 8.0);

    final paint = Paint()..isAntiAlias = false;

    // 1. Stepped outer dark outline (#3B170A) — clipped 2px corners for pixel look
    paint.color = FriendexColors.woodOutline;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4)),
      paint,
    );

    // 2. Chestnut wood base band fill
    paint.color = FriendexColors.woodMid;
    canvas.drawRect(
      Rect.fromLTWH(o, o, (w - o * 2).clamp(0, w), (h - o * 2).clamp(0, h)),
      paint,
    );

    // 3. Top bright gold + warm amber wood grain bands
    final spanW = (w - bw * 2).clamp(0.0, w);
    if (spanW > 0) {
      paint.color = FriendexColors.woodGold;
      canvas.drawRect(Rect.fromLTWH(bw, o, spanW, 2), paint);

      paint.color = FriendexColors.woodLight;
      canvas.drawRect(
        Rect.fromLTWH(bw, o + 2, spanW, (stud - 2).clamp(1, stud)),
        paint,
      );

      // Bottom warm amber + deep mahogany edge
      paint.color = FriendexColors.woodLight;
      canvas.drawRect(
        Rect.fromLTWH(bw, h - bw, spanW, (stud - 2).clamp(1, stud)),
        paint,
      );
      paint.color = FriendexColors.woodDark;
      canvas.drawRect(Rect.fromLTWH(bw, h - o - 2, spanW, 2), paint);
    }

    // 4. Left & right dark mahogany vertical grain shading
    final spanH = (h - bw * 2).clamp(0.0, h);
    if (spanH > 0) {
      paint.color = FriendexColors.woodDark;
      canvas.drawRect(Rect.fromLTWH(o, bw, 2, spanH), paint);
      canvas.drawRect(Rect.fromLTWH(w - o - 2, bw, 2, spanH), paint);
    }

    // 5. Four bright gold pixel corner studs with dark inner pixel notches
    final corners = [
      (x: o, y: o, nx: stud - 2, ny: stud - 2),
      (x: w - bw, y: o, nx: 0.0, ny: stud - 2),
      (x: o, y: h - bw, nx: stud - 2, ny: 0.0),
      (x: w - bw, y: h - bw, nx: 0.0, ny: 0.0),
    ];
    for (final c in corners) {
      paint.color = FriendexColors.woodGold;
      canvas.drawRect(Rect.fromLTWH(c.x, c.y, stud, stud), paint);
      paint.color = FriendexColors.woodOutline;
      canvas.drawRect(Rect.fromLTWH(c.x + c.nx, c.y + c.ny, 2, 2), paint);
    }

    // 6. Inner 2px espresso outline
    final innerOuter = Rect.fromLTWH(
      bw,
      bw,
      (w - bw * 2).clamp(0, w),
      (h - bw * 2).clamp(0, h),
    );
    paint.color = FriendexColors.woodOutline;
    canvas.drawRect(innerOuter, paint);

    // 7. Inner cream parchment cavity fill
    final cavity = Rect.fromLTWH(
      bw + 2,
      bw + 2,
      (w - (bw + 2) * 2).clamp(0, w),
      (h - (bw + 2) * 2).clamp(0, h),
    );
    paint.color = cavityColor;
    canvas.drawRect(cavity, paint);
  }

  @override
  bool shouldRepaint(covariant _PixelWoodFramePainter oldDelegate) =>
      oldDelegate.bandWidth != bandWidth ||
      oldDelegate.cavityColor != cavityColor;
}
