import 'package:flutter/material.dart';
import '../theme/friendex_theme.dart';

/// Bracketed wooden signboard heading container (3 horizontal honey-oak planks
/// + symmetric left and right dark-wood clamp brackets, strictly flat 2D).
class WoodSignboard extends StatelessWidget {
  const WoodSignboard({
    super.key,
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _WoodSignboardPainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 7),
        child: Text(
          title.toUpperCase(),
          style: FriendexText.sectionTag(color: FriendexColors.pixelInk),
        ),
      ),
    );
  }
}

class _WoodSignboardPainter extends CustomPainter {
  const _WoodSignboardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const o = 2.0;
    const bw = 6.0; // left/right end bracket width
    final innerH = (h - o * 2).clamp(0.0, h);
    final pxLeft = o + bw + 2;
    final spanW = (w - pxLeft * 2).clamp(0.0, w);
    final bandH = (innerH / 3).floorToDouble();
    final seam1 = o + bandH;
    final seam2 = o + bandH * 2;
    final b3 = (innerH - bandH * 2).clamp(0.0, innerH);

    final paint = Paint()..isAntiAlias = false;

    // Outer 2px outline
    paint.color = FriendexColors.pixelInk;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(3)),
      paint,
    );

    // Left end bracket
    paint.color = const Color(0xFF8F675B);
    canvas.drawRect(Rect.fromLTWH(o, o, bw, innerH), paint);
    paint.color = const Color(0xFFB58D80);
    canvas.drawRect(Rect.fromLTWH(o + 1, o, 2, innerH), paint);
    paint.color = FriendexColors.pixelInk;
    canvas.drawRect(Rect.fromLTWH(o + bw, o, 2, innerH), paint);

    // Right end bracket
    paint.color = const Color(0xFF8F675B);
    canvas.drawRect(Rect.fromLTWH(w - o - bw, o, bw, innerH), paint);
    paint.color = const Color(0xFF5C3E35);
    canvas.drawRect(Rect.fromLTWH(w - o - 3, o, 2, innerH), paint);
    paint.color = FriendexColors.pixelInk;
    canvas.drawRect(Rect.fromLTWH(w - o - bw - 2, o, 2, innerH), paint);

    if (spanW <= 0) return;

    // Three horizontal honey-oak planks
    paint.color = const Color(0xFFD9AA73);
    canvas.drawRect(Rect.fromLTWH(pxLeft, o, spanW, bandH), paint);
    paint.color = const Color(0xFFCC9660);
    canvas.drawRect(Rect.fromLTWH(pxLeft, seam1, spanW, bandH), paint);
    paint.color = const Color(0xFFBC824E);
    canvas.drawRect(Rect.fromLTWH(pxLeft, seam2, spanW, b3), paint);

    // Top highlight & bottom dark wood underside
    paint.color = const Color(0xFFEBC592);
    canvas.drawRect(Rect.fromLTWH(pxLeft, o, spanW, 2), paint);
    paint.color = const Color(0xFF6E4121);
    canvas.drawRect(Rect.fromLTWH(pxLeft, h - o - 2.5, spanW, 2.5), paint);

    // Side grain inside brackets
    paint.color = const Color(0xFFA66E3F);
    canvas.drawRect(Rect.fromLTWH(pxLeft, o, 2, innerH), paint);
    canvas.drawRect(Rect.fromLTWH(w - pxLeft - 2, o, 2, innerH), paint);

    // Two horizontal plank seam grooves
    paint.color = const Color(0xFF87532B);
    canvas.drawRect(Rect.fromLTWH(pxLeft, seam1, spanW, 1.5), paint);
    canvas.drawRect(Rect.fromLTWH(pxLeft, seam2, spanW, 1.5), paint);
  }

  @override
  bool shouldRepaint(covariant _WoodSignboardPainter oldDelegate) => false;
}
