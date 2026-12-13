import 'package:flutter/material.dart';
import '../theme/friendex_theme.dart';
import 'pixel_art.dart';

/// Pokémon-style flat 2D category badge pill (zero shadow).
class TypePill extends StatelessWidget {
  const TypePill({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
  });

  final String label;
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? FriendexColors.accentForTone(label);
    final isLight = bg == FriendexColors.accentGold ||
        bg == FriendexColors.accentAmber ||
        bg == FriendexColors.mintTint ||
        bg == FriendexColors.roseTint ||
        bg == FriendexColors.cardWarm ||
        bg == FriendexColors.cavity;
    final fg = textColor ??
        (isLight ? FriendexColors.pixelInk : FriendexColors.textInverse);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
      ),
      child: Text(
        label.toUpperCase(),
        style: FriendexText.badge(color: fg),
      ),
    );
  }
}

/// Crisp flat parchment micro-pill for floating labels over the pixel sky/meadow.
class SkyPill extends StatelessWidget {
  const SkyPill({
    super.key,
    required this.label,
    this.onTap,
    this.backgroundColor = FriendexColors.cavity,
    this.textColor = FriendexColors.pixelInk,
    this.leading,
  });

  final String label;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color textColor;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 6),
          ],
          Text(
            label.toUpperCase(),
            style: FriendexText.badge(color: textColor),
          ),
        ],
      ),
    );
    if (onTap == null) return pill;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: pill),
    );
  }
}

/// Framed flat 2D square pixel-icon tile used inside Reminders, Traits, and Recap stats.
class InlineIconTile extends StatelessWidget {
  const InlineIconTile({
    super.key,
    required this.spec,
    this.tileSize = 38,
    this.iconSize = 18,
    this.backgroundColor = FriendexColors.cardWarm,
  });

  final PixelSpec spec;
  final double tileSize;
  final double iconSize;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tileSize,
      height: tileSize,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
      ),
      alignment: Alignment.center,
      child: PixelArtWidget(
        grid: spec.grid,
        palette: spec.palette,
        size: iconSize,
      ),
    );
  }
}

/// Gold flat streak pill with crisp pixel star (zero emoji, zero shadow).
class StreakPill extends StatelessWidget {
  const StreakPill({
    super.key,
    required this.days,
  });

  final int days;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: FriendexColors.accentGold,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: FriendexColors.pixelInk, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PixelArtWidget(
            grid: PixelSprites.starDark.grid,
            palette: PixelSprites.starDark.palette,
            size: 8,
          ),
          const SizedBox(width: 3),
          Text(
            '${days}D',
            style: FriendexText.badge(color: FriendexColors.pixelInk),
          ),
        ],
      ),
    );
  }
}
