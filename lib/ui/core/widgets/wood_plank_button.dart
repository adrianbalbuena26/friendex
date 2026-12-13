import 'package:flutter/material.dart';
import '../theme/friendex_theme.dart';

enum WoodTone { oak, gold, crimson, emerald }

class _PlankPalette {
  const _PlankPalette({
    required this.topHi,
    required this.plank1,
    required this.plank2,
    required this.plank3,
    required this.seam,
    required this.botDark,
    required this.endShade,
    required this.textColor,
  });

  final Color topHi;
  final Color plank1;
  final Color plank2;
  final Color plank3;
  final Color seam;
  final Color botDark;
  final Color endShade;
  final Color textColor;
}

const Map<WoodTone, _PlankPalette> _woodPalettes = {
  WoodTone.oak: _PlankPalette(
    topHi: Color(0xFFEBC592),
    plank1: Color(0xFFD9AA73),
    plank2: Color(0xFFCC9660),
    plank3: Color(0xFFBC824E),
    seam: Color(0xFF87532B),
    botDark: Color(0xFF6E4121),
    endShade: Color(0xFFA66E3F),
    textColor: FriendexColors.pixelInk,
  ),
  WoodTone.gold: _PlankPalette(
    topHi: Color(0xFFFCE09B),
    plank1: Color(0xFFF2C265),
    plank2: Color(0xFFE4AC4A),
    plank3: Color(0xFFD49535),
    seam: Color(0xFF99601D),
    botDark: Color(0xFF754411),
    endShade: Color(0xFFBC7E28),
    textColor: FriendexColors.pixelInk,
  ),
  WoodTone.crimson: _PlankPalette(
    topHi: Color(0xFFE36B62),
    plank1: Color(0xFFCC443A),
    plank2: Color(0xFFB8342B),
    plank3: Color(0xFFA1271F),
    seam: Color(0xFF6B1712),
    botDark: Color(0xFF52100C),
    endShade: Color(0xFF871E17),
    textColor: FriendexColors.textInverse,
  ),
  WoodTone.emerald: _PlankPalette(
    topHi: Color(0xFF7BC990),
    plank1: Color(0xFF4FA866),
    plank2: Color(0xFF3F9455),
    plank3: Color(0xFF327D46),
    seam: Color(0xFF1F5930),
    botDark: Color(0xFF164022),
    endShade: Color(0xFF29693A),
    textColor: FriendexColors.textInverse,
  ),
};

/// Flat 2D 3-plank horizontal wooden button matching the Friendex Figma spec
/// (44–48px touch target, plank seam grooves, pixel edge notches, ZERO shadows).
class WoodPlankButton extends StatefulWidget {
  const WoodPlankButton({
    super.key,
    required this.onPressed,
    this.label,
    this.leading,
    this.tone = WoodTone.oak,
    this.width,
    this.height = 44,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.textStyle,
    this.expand = false,
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final String? label;
  final Widget? leading;
  final WoodTone tone;
  final double? width;
  final double height;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final bool expand;
  final String? semanticLabel;

  @override
  State<WoodPlankButton> createState() => _WoodPlankButtonState();
}

class _WoodPlankButtonState extends State<WoodPlankButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final pal = _woodPalettes[widget.tone]!;
    final style = widget.textStyle ??
        FriendexText.sectionTag(color: pal.textColor);

    Widget content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.leading != null) widget.leading!,
        if (widget.leading != null && widget.label != null)
          const SizedBox(width: 6),
        if (widget.label != null)
          Flexible(
            child: Text(
              widget.label!,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );

    content = CustomPaint(
      painter: _WoodPlankPainter(palette: pal, pressed: _pressed),
      child: Container(
        width: widget.expand ? double.infinity : widget.width,
        height: widget.height,
        padding: widget.padding,
        alignment: Alignment.center,
        child: content,
      ),
    );

    return Semantics(
      button: true,
      label: widget.semanticLabel ?? widget.label,
      child: MouseRegion(
        cursor: widget.onPressed != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.onPressed == null
              ? null
              : (_) => setState(() => _pressed = true),
          onTapUp: widget.onPressed == null
              ? null
              : (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onPressed,
          child: Opacity(
            opacity: widget.onPressed == null ? 0.55 : 1.0,
            child: content,
          ),
        ),
      ),
    );
  }
}

class _WoodPlankPainter extends CustomPainter {
  const _WoodPlankPainter({
    required this.palette,
    required this.pressed,
  });

  final _PlankPalette palette;
  final bool pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const o = 2.0;
    final innerW = (w - o * 2).clamp(0.0, w);
    final innerH = (h - o * 2).clamp(0.0, h);
    final bandH = (innerH / 3).floorToDouble();
    final seam1 = o + bandH;
    final seam2 = o + bandH * 2;
    final b3 = (innerH - bandH * 2).clamp(0.0, innerH);

    final paint = Paint()..isAntiAlias = false;

    // Outer 2px dark outline
    paint.color = FriendexColors.pixelInk;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4)),
      paint,
    );

    // Three horizontal plank bands (slightly darkened on flat press)
    paint.color = pressed ? palette.plank2 : palette.plank1;
    canvas.drawRect(Rect.fromLTWH(o, o, innerW, bandH), paint);

    paint.color = pressed ? palette.plank3 : palette.plank2;
    canvas.drawRect(Rect.fromLTWH(o, seam1, innerW, bandH), paint);

    paint.color = pressed ? palette.seam : palette.plank3;
    canvas.drawRect(Rect.fromLTWH(o, seam2, innerW, b3), paint);

    // Top highlight & bottom dark wood edge
    if (!pressed) {
      paint.color = palette.topHi;
      canvas.drawRect(Rect.fromLTWH(o, o, innerW, 2), paint);
    }
    paint.color = palette.botDark;
    canvas.drawRect(Rect.fromLTWH(o, h - o - 2.5, innerW, 2.5), paint);

    // Side end-grain shading
    paint.color = palette.endShade;
    canvas.drawRect(Rect.fromLTWH(o, o, 2, innerH), paint);
    canvas.drawRect(Rect.fromLTWH(w - o - 2, o, 2, innerH), paint);

    // Two horizontal plank seam grooves
    paint.color = palette.seam;
    canvas.drawRect(Rect.fromLTWH(o, seam1, innerW, 1.5), paint);
    canvas.drawRect(Rect.fromLTWH(o, seam2, innerW, 1.5), paint);

    // Signature tiny pixel edge notches at seam ends
    paint.color = FriendexColors.pixelInk;
    canvas.drawRect(Rect.fromLTWH(o, seam1, 2, 2), paint);
    canvas.drawRect(Rect.fromLTWH(w - o - 2, seam1, 2, 2), paint);
    canvas.drawRect(Rect.fromLTWH(o, seam2, 2, 2), paint);
    canvas.drawRect(Rect.fromLTWH(w - o - 2, seam2, 2, 2), paint);
  }

  @override
  bool shouldRepaint(covariant _WoodPlankPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.pressed != pressed;
}
