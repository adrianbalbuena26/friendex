import 'package:flutter/material.dart';
import '../theme/friendex_theme.dart';
import 'pixel_art.dart';
import 'wood_plank_button.dart';

/// Flat 2D Crimson Pokédex Hardware Header — concentric Cyan Lens, 3 hardware LEDs
/// (no text beside them), and 44px wooden-plank action buttons. Zero shadows.
class PokedexHeader extends StatelessWidget {
  const PokedexHeader.home({
    super.key,
    required this.onZipPressed,
  })  : _mode = _HeaderMode.home,
        entryCode = null,
        isFavorite = false,
        onBackPressed = null,
        onFavPressed = null,
        title = 'FRIENDEX',
        subtitle = null,
        rightActionLabel = null,
        onRightActionPressed = null;

  const PokedexHeader.detail({
    super.key,
    required this.entryCode,
    required this.isFavorite,
    required this.onBackPressed,
    required this.onFavPressed,
  })  : _mode = _HeaderMode.detail,
        onZipPressed = null,
        title = null,
        subtitle = null,
        rightActionLabel = null,
        onRightActionPressed = null;

  const PokedexHeader.modal({
    super.key,
    required this.title,
    this.subtitle,
    required this.onBackPressed,
    this.rightActionLabel,
    this.onRightActionPressed,
  })  : _mode = _HeaderMode.modal,
        entryCode = null,
        isFavorite = false,
        onZipPressed = null,
        onFavPressed = null;

  final _HeaderMode _mode;
  final String? entryCode;
  final bool isFavorite;
  final VoidCallback? onZipPressed;
  final VoidCallback? onBackPressed;
  final VoidCallback? onFavPressed;
  final String? title;
  final String? subtitle;
  final String? rightActionLabel;
  final VoidCallback? onRightActionPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: FriendexColors.hardwareShell,
        border: Border(
          bottom: BorderSide(color: FriendexColors.pixelInk, width: 2),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: switch (_mode) {
            _HeaderMode.home => _buildHomeRow(),
            _HeaderMode.detail => _buildDetailRow(),
            _HeaderMode.modal => _buildModalRow(),
          },
        ),
      ),
    );
  }

  Widget _buildHomeRow() {
    return Row(
      children: [
        const _FlatCyanLens(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const _HardwareLeds(),
              const SizedBox(height: 5),
              Text('FRIENDEX', style: FriendexText.displayBrand()),
            ],
          ),
        ),
        WoodPlankButton(
          label: 'ZIP',
          tone: WoodTone.oak,
          width: 52,
          height: 44,
          padding: EdgeInsets.zero,
          semanticLabel: 'Local ZIP Backup and Restore',
          onPressed: onZipPressed,
        ),
      ],
    );
  }

  Widget _buildDetailRow() {
    return Row(
      children: [
        WoodPlankButton(
          label: '< DEX',
          tone: WoodTone.oak,
          width: 78,
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          onPressed: onBackPressed,
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _HardwareLeds(cyanFirst: true),
              const SizedBox(height: 5),
              Text(
                'ENTRY ${entryCode ?? "#001"}',
                style: FriendexText.entryNumber(),
              ),
            ],
          ),
        ),
        WoodPlankButton(
          label: 'FAV',
          leading: PixelArtWidget(
            grid: PixelSprites.starDark.grid,
            palette: isFavorite
                ? PixelSprites.starDark.palette
                : const {'Y': Color(0xFF7A5638)},
            size: 13,
          ),
          tone: isFavorite ? WoodTone.gold : WoodTone.oak,
          width: 78,
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          semanticLabel: isFavorite ? 'Remove from favorites' : 'Add to favorites',
          onPressed: onFavPressed,
        ),
      ],
    );
  }

  Widget _buildModalRow() {
    return Row(
      children: [
        if (rightActionLabel != null) ...[
          WoodPlankButton(
            label: '< HOME',
            tone: WoodTone.oak,
            width: 80,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            onPressed: onBackPressed,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  (title ?? '').toUpperCase(),
                  style: FriendexText.entryNumber(),
                  textAlign: TextAlign.center,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    style: FriendexText.badge(color: FriendexColors.textInverse),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          WoodPlankButton(
            label: rightActionLabel,
            tone: WoodTone.gold,
            width: 58,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            onPressed: onRightActionPressed,
          ),
        ] else ...[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  (title ?? '').toUpperCase(),
                  style: FriendexText.headingScreen(
                    color: FriendexColors.textInverse,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: FriendexText.caption(
                      color: FriendexColors.textInverse,
                    ),
                  ),
                ],
              ],
            ),
          ),
          WoodPlankButton(
            label: 'X',
            tone: WoodTone.oak,
            width: 44,
            height: 44,
            padding: EdgeInsets.zero,
            textStyle: FriendexText.headingCard(color: FriendexColors.pixelInk),
            semanticLabel: 'Close',
            onPressed: onBackPressed,
          ),
        ],
      ],
    );
  }
}

enum _HeaderMode { home, detail, modal }

class _FlatCyanLens extends StatelessWidget {
  const _FlatCyanLens();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: FriendexColors.card,
        shape: BoxShape.circle,
        border: Border.all(color: FriendexColors.pixelInk, width: 2),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: FriendexColors.hardwareLensRing,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Stack(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: FriendexColors.hardwareLens,
                shape: BoxShape.circle,
              ),
            ),
            Positioned(
              left: 4,
              top: 3,
              child: Container(
                width: 5,
                height: 5,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HardwareLeds extends StatelessWidget {
  const _HardwareLeds({this.cyanFirst = false});

  final bool cyanFirst;

  @override
  Widget build(BuildContext context) {
    final colors = [
      cyanFirst ? FriendexColors.hardwareLens : FriendexColors.card,
      FriendexColors.accentGold,
      FriendexColors.accentEmerald,
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < colors.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: colors[i],
              shape: BoxShape.circle,
              border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
            ),
          ),
        ],
      ],
    );
  }
}
