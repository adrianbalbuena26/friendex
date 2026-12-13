import 'package:flutter/material.dart';

/// Crisp integer-grid flat 2D pixel-art painter (zero blur, zero anti-aliasing).
class PixelArtWidget extends StatelessWidget {
  const PixelArtWidget({
    super.key,
    required this.grid,
    required this.palette,
    this.size,
    this.width,
    this.height,
    this.backgroundColor,
  });

  final List<String> grid;
  final Map<String, Color> palette;
  final double? size;
  final double? width;
  final double? height;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final w = width ?? size ?? 18;
    final h = height ?? size ?? 18;
    return SizedBox(
      width: w,
      height: h,
      child: CustomPaint(
        painter: _PixelArtPainter(
          grid: grid,
          palette: palette,
          backgroundColor: backgroundColor,
        ),
      ),
    );
  }
}

class _PixelArtPainter extends CustomPainter {
  const _PixelArtPainter({
    required this.grid,
    required this.palette,
    this.backgroundColor,
  });

  final List<String> grid;
  final Map<String, Color> palette;
  final Color? backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (backgroundColor != null) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = backgroundColor!
          ..isAntiAlias = false,
      );
    }
    if (grid.isEmpty) return;
    final rows = grid.length;
    final cols = grid.first.length;
    if (cols == 0) return;

    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final paint = Paint()..isAntiAlias = false;

    for (int y = 0; y < rows; y++) {
      final row = grid[y];
      int x = 0;
      while (x < row.length) {
        final ch = row[x];
        final color = palette[ch];
        if (ch == '.' || color == null) {
          x++;
          continue;
        }
        int run = 1;
        while (x + run < row.length && row[x + run] == ch) {
          run++;
        }
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(
            x * cellW,
            y * cellH,
            run * cellW + 0.35,
            cellH + 0.35,
          ),
          paint,
        );
        x += run;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelArtPainter oldDelegate) =>
      oldDelegate.grid != grid ||
      oldDelegate.palette != palette ||
      oldDelegate.backgroundColor != backgroundColor;
}

class PixelSpec {
  const PixelSpec({
    required this.grid,
    required this.palette,
    this.bg,
  });

  final List<String> grid;
  final Map<String, Color> palette;
  final Color? bg;
}

/// Complete library of Friendex bespoke flat 2D pixel icons, portraits, and scenes.
abstract final class PixelSprites {
  // Navigation Icons
  static const navHome = PixelSpec(
    grid: [
      '....RR....',
      '...RRRR...',
      '..RRRRRR..',
      '.RRRRRRRR.',
      '.RWWWWWRR.',
      '..WBBWWW..',
      '..WBBWKW..',
      '..WWWWWW..',
    ],
    palette: {
      'R': Color(0xFFC83E37),
      'W': Color(0xFFFDF8EB),
      'B': Color(0xFF4A8FD1),
      'K': Color(0xFF3B2114),
    },
  );

  static const navPeople = PixelSpec(
    grid: [
      '.OOOOOOOO.',
      '.ORRRRRRO.',
      '.ORCCCCRO.',
      '.ORRRRRRO.',
      '.OYYYYYYO.',
      '.OYKKKYYO.',
      '.OYYYYYYO.',
      '.OOOOOOOO.',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'R': Color(0xFFC83E37),
      'C': Color(0xFF52D6F4),
      'Y': Color(0xFFF2B749),
      'K': Color(0xFF3B2114),
    },
  );

  static const navTimeline = PixelSpec(
    grid: [
      '.OOR..ROO.',
      '.OOOOOOOO.',
      '.ORRRRRRO.',
      '.OWWWWWWO.',
      '.OWBWWBWO.',
      '.OWWGGWWO.',
      '.OWWWWWWO.',
      '.OOOOOOOO.',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'R': Color(0xFFC83E37),
      'W': Color(0xFFFDF8EB),
      'B': Color(0xFF4A8FD1),
      'G': Color(0xFF4FA866),
    },
  );

  // Utility & RPG Icons
  static const starDark = PixelSpec(
    grid: [
      '...Y...',
      '...Y...',
      'YYYYYYY',
      '.YYYYY.',
      '..YYY..',
      '.YY.YY.',
      'Y.....Y',
    ],
    palette: {'Y': Color(0xFF3B170A)},
  );

  static const starAmber = PixelSpec(
    grid: [
      '...Y...',
      '...Y...',
      'YYYYYYY',
      '.YYYYY.',
      '..YYY..',
      '.YY.YY.',
      'Y.....Y',
    ],
    palette: {'Y': Color(0xFF8A440B)},
  );

  static const cake = PixelSpec(
    grid: [
      '...Y...',
      '...R...',
      '.WWWWW.',
      '.WGGGW.',
      '.PPPPP.',
      '.PPPPP.',
      'OOOOOOO',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'Y': Color(0xFFF2B749),
      'R': Color(0xFFC83E37),
      'W': Color(0xFFFDF8EB),
      'G': Color(0xFF4FA866),
      'P': Color(0xFFE5CBA3),
    },
  );

  static const scroll = PixelSpec(
    grid: [
      '.OOOOO.',
      'OWWWWWO',
      'OWKKKWO',
      'OWWWWWO',
      'OWKKWWO',
      'OWWWWWO',
      '.OOOOO.',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'W': Color(0xFFFDF8EB),
      'K': Color(0xFF1E4E7F),
    },
  );

  static const shield = PixelSpec(
    grid: [
      '.OOOOOOO.',
      'OGGGGGgGO',
      'OGGGYGGGO',
      'OGGYYYGGO',
      'OGGGYGGGO',
      '.OGGGGgO.',
      '..OGGgO..',
      '...OGO...',
      '....O....',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'G': Color(0xFF4FA866),
      'g': Color(0xFF2E7341),
      'Y': Color(0xFFF2B749),
    },
  );

  static const crackedHeart = PixelSpec(
    grid: [
      '.OO...OO.',
      'ORRO.ORRO',
      'ORWROORRO',
      'ORRRORRrO',
      '.ORRORrO.',
      '..ORORr..',
      '...ORO...',
      '....O....',
      '.........',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'R': Color(0xFFD95763),
      'r': Color(0xFFA62B25),
      'W': Color(0xFFFDF8EB),
    },
  );

  static const bolt = PixelSpec(
    grid: [
      '....OOO..',
      '...OYYO..',
      '..OYYO...',
      '.OYYYYOO.',
      '.OOOOYYO.',
      '...OYYO..',
      '..OAYO...',
      '..OAO....',
      '..OO.....',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'Y': Color(0xFFF2B749),
      'A': Color(0xFFE68A35),
    },
  );

  static const hourglass = PixelSpec(
    grid: [
      'OOOOOOO',
      '.OWWWO.',
      '..OYO..',
      '...O...',
      '..OYO..',
      '.OAYAO.',
      'OOOOOOO',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'Y': Color(0xFFF2B749),
      'A': Color(0xFFE68A35),
      'W': Color(0xFFFDF8EB),
    },
  );

  static const calendar = PixelSpec(
    grid: [
      '.O...O.',
      'OOOOOOO',
      'ORRRRRO',
      'OWWWWWO',
      'OWBWBWO',
      'OWWWWWO',
      'OOOOOOO',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'R': Color(0xFFC83E37),
      'W': Color(0xFFFDF8EB),
      'B': Color(0xFF4A8FD1),
    },
  );

  static const search = PixelSpec(
    grid: [
      '.OOOO..',
      'OCCCCO.',
      'OCWWCO.',
      'OCCCCO.',
      '.OOOOO.',
      '.....OO',
      '......O',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'C': Color(0xFF52D6F4),
      'W': Color(0xFFFDF8EB),
    },
  );

  static const checkGreen = PixelSpec(
    grid: [
      '......G',
      '.....GG',
      'G...GG.',
      'GG.GG..',
      '.GGG...',
      '..G....',
    ],
    palette: {'G': Color(0xFF1F5930)},
  );

  static const pin = PixelSpec(
    grid: [
      '..OOO..',
      '.ORWRO.',
      '.ORRRO.',
      '..ORO..',
      '...O...',
      '..OOO..',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'R': Color(0xFFC83E37),
      'W': Color(0xFFFDF8EB),
    },
  );

  static const camera = PixelSpec(
    grid: [
      '..OOO..',
      'OOOOOOO',
      'OWCCCWO',
      'OWCWCWO',
      'OWCCCWO',
      'OOOOOOO',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'W': Color(0xFFFDF8EB),
      'C': Color(0xFF52D6F4),
    },
  );

  static const bell = PixelSpec(
    grid: [
      '...O...',
      '..OYO..',
      '.OYYYO.',
      '.OYYYO.',
      'OYYYYYO',
      '...O...',
    ],
    palette: {
      'O': Color(0xFF3B170A),
      'Y': Color(0xFFF2B749),
    },
  );

  static const plusBlue = PixelSpec(
    grid: [
      '..OO..',
      '..OO..',
      'OOOOOO',
      'OOOOOO',
      '..OO..',
      '..OO..',
    ],
    palette: {'O': Color(0xFF1E4E7F)},
  );

  // Preset 12x12 Pixel Friend Portraits
  static const Map<String, PixelSpec> portraits = {
    'maya': PixelSpec(
      bg: Color(0xFFD7EFE2),
      grid: [
        '...HHHHHH...',
        '..HHhHHhHH..',
        '.HHhSSSShHH.',
        '.HHSSSSSSHH.',
        '.HHSESSESHH.',
        '.HHBSSSSBHH.',
        '.HHSSssSSHH.',
        '..HHSSSSHH..',
        '..tTTTTTTt..',
        '.tTTWWWWTTt.',
        '.tTTTTTTTTt.',
        '.ttTTTTTTtt.',
      ],
      palette: {
        'H': Color(0xFF2C1D18),
        'h': Color(0xFF4B332A),
        'S': Color(0xFFF7CBA8),
        's': Color(0xFFDFAB85),
        'E': Color(0xFF241612),
        'B': Color(0xFFE88B84),
        'T': Color(0xFF4FA866),
        't': Color(0xFF2E7341),
        'W': Color(0xFFFDF8EB),
      },
    ),
    'kenji': PixelSpec(
      bg: Color(0xFFD9E8F6),
      grid: [
        '..HHHHHHHH..',
        '.HHhHHHHhHH.',
        '.HSSSSSSSSh.',
        '.HGGGGGGGGH.',
        '.HGCESSECGH.',
        '.HSSSSSSSSS.',
        '..SSsSSsSS..',
        '...SSSSSS...',
        '..tTTTTTTt..',
        '.tTTWWWWTTt.',
        '.tTTWTTWTTt.',
        '.tTTTTTTTTt.',
      ],
      palette: {
        'H': Color(0xFF1F2430),
        'h': Color(0xFF3A4458),
        'S': Color(0xFFF3C59F),
        's': Color(0xFFD8A37B),
        'E': Color(0xFF1E1612),
        'G': Color(0xFF3B170A),
        'C': Color(0xFF52D6F4),
        'T': Color(0xFF4A8FD1),
        't': Color(0xFF2B6299),
        'W': Color(0xFFFDF8EB),
      },
    ),
    'sora': PixelSpec(
      bg: Color(0xFFF8E0D4),
      grid: [
        '..HHHHHHHH..',
        '.HHhHHHHhHH.',
        '.HhSSSSSShH.',
        '.HSSSSSSSSh.',
        '.HSSESSESSH.',
        '.HSBSSSSBSH.',
        '.HSSsSSsSSH.',
        '..HSSSSSSH..',
        '..tTTTTTTt..',
        '.tTTWWWWTTt.',
        '.tTTTTTTTTt.',
        '.ttTTTTTTtt.',
      ],
      palette: {
        'H': Color(0xFFB8532A),
        'h': Color(0xFFE07645),
        'S': Color(0xFFFAD5B5),
        's': Color(0xFFDFB08A),
        'E': Color(0xFF2A1812),
        'B': Color(0xFFE88B84),
        'T': Color(0xFFE68A35),
        't': Color(0xFFB35E18),
        'W': Color(0xFFFDF8EB),
      },
    ),
    'leo': PixelSpec(
      bg: Color(0xFFEAE0F5),
      grid: [
        '..HHHHHHHH..',
        '.HHHHHHHHHH.',
        '.HHhHHHHhHH.',
        '..SSSSSSSS..',
        '..SSESSESS..',
        '..SSSSSSSS..',
        '..SSsWWsSS..',
        '...SSSSSS...',
        '..tTTTTTTt..',
        '.tTTYYYYTTt.',
        '.tTTTTTTTTt.',
        '.tTTTTTTTTt.',
      ],
      palette: {
        'H': Color(0xFF3B2618),
        'h': Color(0xFF5C3D28),
        'S': Color(0xFFC78B63),
        's': Color(0xFFA86E49),
        'E': Color(0xFF1F1410),
        'T': Color(0xFF8C5EB8),
        't': Color(0xFF5E3982),
        'W': Color(0xFFFDF8EB),
        'Y': Color(0xFFF2B749),
      },
    ),
    'silhouette': PixelSpec(
      bg: Color(0xFFEFE1C1),
      grid: [
        '....OOOO....',
        '...OOOOOO...',
        '..OOOWWOOO..',
        '..OOOWWOOO..',
        '..OOOOOOOO..',
        '...OOOOOO...',
        '....OOOO....',
        '..OOOOOOOO..',
        '.OOOOOOOOOO.',
        '.OOOOOOOOOO.',
        '.OOOOOOOOOO.',
        '.OOOOOOOOOO.',
      ],
      palette: {
        'O': Color(0xFF633E2B),
        'W': Color(0xFFE5CBA3),
      },
    ),
  };

  // Sample Memory Photo Pixel Scenes
  static const Map<String, PixelSpec> samplePhotos = {
    'matcha': PixelSpec(
      bg: Color(0xFFE5CBA3),
      grid: [
        '....BBB.....',
        '....B.......',
        '..OOOOOOO...',
        '..OWWWWWOO..',
        '..OWWWWWOO..',
        '..OGGGGGGO..',
        '..OGgGGgGO..',
        '..OGGGGGGO..',
        '...OOOOOO...',
        'TTTTTTTTTTTT',
      ],
      palette: {
        'B': Color(0xFF3B170A),
        'O': Color(0xFF3B170A),
        'W': Color(0xFFFDF8EB),
        'G': Color(0xFF4FA866),
        'g': Color(0xFF8ED19E),
        'T': Color(0xFF8C5A3C),
      },
    ),
    'ramen': PixelSpec(
      bg: Color(0xFFEFE1C1),
      grid: [
        '...W..W..W..',
        '..W..W..W...',
        '.OOOOOOOOOO.',
        'OYYYYWWYYYYO',
        'OYYRRWWGGYYO',
        'ORRRRRRRRRRO',
        '.ORRRRRRRRO.',
        '..ORRRRRRO..',
        '...OOOOOO...',
        'TTTTTTTTTTTT',
      ],
      palette: {
        'W': Color(0xFFFDF8EB),
        'O': Color(0xFF3B170A),
        'Y': Color(0xFFF2B749),
        'R': Color(0xFFC83E37),
        'G': Color(0xFF4FA866),
        'T': Color(0xFF8C5A3C),
      },
    ),
    'park': PixelSpec(
      bg: Color(0xFF4A8FD1),
      grid: [
        'SSSSSSSSSSSS',
        'SSSSSSSSYYSS',
        'PPPPPPPPYYPP',
        'PPGGGPPPGGPP',
        'PGGgGGPGGgGP',
        'PPGGGPPPGGPP',
        'GGGTTTGGTTTG',
        'GGGGGGGGGGGG',
        'GGGBBBBBGGGG',
        'GGGGGGGGGGGG',
      ],
      palette: {
        'S': Color(0xFF4A8FD1),
        'Y': Color(0xFFF2B749),
        'P': Color(0xFFD98A5F),
        'G': Color(0xFF4FA866),
        'g': Color(0xFF2E7341),
        'T': Color(0xFF633E2B),
        'B': Color(0xFF8C5A3C),
      },
    ),
    'cake': PixelSpec(
      bg: Color(0xFF3B4E7A),
      grid: [
        'BBBBBBBBBBBB',
        'BBBBBYBBBBBB',
        'BBBBBRBBBBBB',
        'BBWWWWWWWWBB',
        'BBWGGGGGGWBB',
        'BBWWWWWWWWBB',
        'BBPPPPPPPPBB',
        'BBOOOOOOOOBB',
        'TTTTTTTTTTTT',
        'TTTTTTTTTTTT',
      ],
      palette: {
        'B': Color(0xFF3B4E7A),
        'Y': Color(0xFFF2B749),
        'R': Color(0xFFC83E37),
        'W': Color(0xFFFDF8EB),
        'G': Color(0xFF4FA866),
        'P': Color(0xFFE5CBA3),
        'O': Color(0xFF3B170A),
        'T': Color(0xFF8C5A3C),
      },
    ),
  };
}
