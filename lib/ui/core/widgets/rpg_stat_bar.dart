import 'package:flutter/material.dart';
import '../../../domain/models/person.dart';
import '../theme/friendex_theme.dart';

/// Flat 2D 5-segment RPG progress bar with exact proportional fills & crisp borders.
class RpgStatBar extends StatelessWidget {
  const RpgStatBar({
    super.key,
    required this.stat,
  });

  final RpgStat stat;

  @override
  Widget build(BuildContext context) {
    final fillColor = FriendexColors.accentForTone(stat.toneKey);
    final pct = (stat.value.clamp(0, 100)) / 100.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                stat.name.toUpperCase(),
                style: FriendexText.sectionTag(color: FriendexColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${stat.value} / 100',
              style: FriendexText.badge(color: FriendexColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              width: 36,
              height: 20,
              decoration: BoxDecoration(
                color: FriendexColors.card,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                '${stat.value}',
                style: FriendexText.badge(color: FriendexColors.textPrimary),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 16,
                child: CustomPaint(
                  painter: _RpgBarTrackPainter(
                    percent: pct,
                    fillColor: fillColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RpgBarTrackPainter extends CustomPainter {
  const _RpgBarTrackPainter({
    required this.percent,
    required this.fillColor,
  });

  final double percent;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    const o = 2.0;

    // Outer 2px dark border
    paint.color = FriendexColors.pixelInk;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(2)),
      paint,
    );

    // Track interior
    final innerW = (size.width - o * 2).clamp(0.0, size.width);
    final innerH = (size.height - o * 2).clamp(0.0, size.height);
    paint.color = FriendexColors.cardWarm;
    canvas.drawRect(Rect.fromLTWH(o, o, innerW, innerH), paint);

    // Proportional flat bar fill
    final fillW = (innerW * percent).clamp(0.0, innerW);
    if (fillW > 0) {
      paint.color = fillColor;
      canvas.drawRect(Rect.fromLTWH(o, o, fillW, innerH), paint);
    }

    // 4 evenly spaced 20% segment tick dividers
    paint.color = FriendexColors.pixelInk.withValues(alpha: 0.28);
    for (int seg = 1; seg <= 4; seg++) {
      final tx = o + innerW * (seg / 5.0);
      canvas.drawRect(Rect.fromLTWH(tx, o, 1.5, innerH), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RpgBarTrackPainter oldDelegate) =>
      oldDelegate.percent != percent || oldDelegate.fillColor != fillColor;
}
