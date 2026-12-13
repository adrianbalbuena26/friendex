import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../domain/models/person.dart';
import '../theme/friendex_theme.dart';

/// Flat 2D Pentagon RPG Radar Chart inspired by Pixelio & Friendex Figma spec.
class RpgRadarChart extends StatelessWidget {
  const RpgRadarChart({
    super.key,
    required this.stats,
  });

  final List<RpgStat> stats;

  @override
  Widget build(BuildContext context) {
    final normalized = _normalizeToFive(stats);
    return Container(
      height: 164,
      decoration: BoxDecoration(
        color: FriendexColors.cardWarm,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: FriendexColors.pixelInk, width: 2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, 160),
            painter: _RadarPainter(
              stats: normalized,
              labelStyle: FriendexText.badge(color: FriendexColors.pixelInk),
            ),
          );
        },
      ),
    );
  }

  List<RpgStat> _normalizeToFive(List<RpgStat> input) {
    final defaults = Person.defaultStats();
    final out = <RpgStat>[];
    for (int i = 0; i < 5; i++) {
      out.add(i < input.length ? input[i] : defaults[i]);
    }
    return out;
  }
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({
    required this.stats,
    required this.labelStyle,
  });

  final List<RpgStat> stats;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 + 4;
    final radius = math.min(size.width * 0.21, 46.0);
    final angles = List<double>.generate(
      5,
      (i) => (-90 + i * 72) * math.pi / 180.0,
    );

    // 3 concentric pentagon rings
    for (final scale in [1.0, 0.66, 0.33]) {
      final path = Path();
      for (int i = 0; i < 5; i++) {
        final px = cx + math.cos(angles[i]) * radius * scale;
        final py = cy + math.sin(angles[i]) * radius * scale;
        if (i == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = scale == 1.0 ? 1.5 : 1.0
          ..color = FriendexColors.textSecondary
              .withValues(alpha: scale == 1.0 ? 0.8 : 0.35),
      );
    }

    // Spokes
    final spokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = FriendexColors.textSecondary.withValues(alpha: 0.3);
    for (final a in angles) {
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + math.cos(a) * radius, cy + math.sin(a) * radius),
        spokePaint,
      );
    }

    // Data polygon
    final dataPath = Path();
    final vertexPoints = <Offset>[];
    for (int i = 0; i < 5; i++) {
      final frac = (stats[i].value.clamp(10, 100)) / 100.0;
      final pt = Offset(
        cx + math.cos(angles[i]) * radius * frac,
        cy + math.sin(angles[i]) * radius * frac,
      );
      vertexPoints.add(pt);
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }
    }
    dataPath.close();

    canvas.drawPath(
      dataPath,
      Paint()
        ..style = PaintingStyle.fill
        ..color = FriendexColors.accentAmber.withValues(alpha: 0.3),
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFA62B25),
    );

    // Square vertex nodes + labels
    final nodePaint = Paint()..isAntiAlias = false;
    final outlinePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = FriendexColors.pixelInk
      ..isAntiAlias = false;

    for (int i = 0; i < 5; i++) {
      final pt = vertexPoints[i];
      final rect = Rect.fromCenter(center: pt, width: 7, height: 7);
      nodePaint.color = FriendexColors.accentForTone(stats[i].toneKey);
      canvas.drawRect(rect, nodePaint);
      canvas.drawRect(rect, outlinePaint);

      final shortLabel = stats[i].name.length > 8
          ? stats[i].name.substring(0, 8).toUpperCase()
          : stats[i].name.toUpperCase();
      final tp = TextPainter(
        text: TextSpan(text: shortLabel, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final lx = cx + math.cos(angles[i]) * (radius + 16);
      final ly = cy + math.sin(angles[i]) * (radius + 14);

      double dx;
      double dy;
      if (i == 0) {
        dx = lx - tp.width / 2;
        dy = ly - tp.height;
      } else if (i == 1) {
        dx = lx + 4;
        dy = ly - tp.height / 2;
      } else if (i == 2) {
        dx = lx - tp.width * 0.2;
        dy = ly + 2;
      } else if (i == 3) {
        dx = lx - tp.width * 0.85;
        dy = ly + 2;
      } else {
        dx = lx - tp.width - 4;
        dy = ly - tp.height / 2;
      }

      dx = dx.clamp(6.0, size.width - tp.width - 6.0);
      dy = dy.clamp(4.0, size.height - tp.height - 4.0);
      tp.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.stats != stats;
}
