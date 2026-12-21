import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../domain/models/person.dart';
import '../state/friendex_store.dart';
import '../theme/friendex_theme.dart';
import 'pixel_art.dart';

/// Renders a person's on-device pixelated photo (FilterQuality.none) or preset
/// pixel sprite / silhouette inside a flat colored pixel frame.
class PixelAvatar extends StatelessWidget {
  const PixelAvatar({
    super.key,
    required this.person,
    this.size = 76,
    this.bytesOverride,
  });

  final Person person;
  final double size;
  final Uint8List? bytesOverride;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final bytes = bytesOverride ?? store.mediaBytesFor(person.pixelAvatarId);
    final borderColor = FriendexColors.accentForTone(person.avatarFrameTone);
    final pad = (size * 0.07).clamp(3.0, 6.0);

    Widget inner;
    if (bytes != null) {
      inner = Image.memory(
        bytes,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
      );
    } else {
      final spec = PixelSprites.portraits[person.presetSpriteKey] ??
          PixelSprites.portraits['silhouette']!;
      inner = Container(
        color: spec.bg ?? FriendexColors.cardWarm,
        padding: EdgeInsets.all(pad * 0.6),
        child: PixelArtWidget(
          grid: spec.grid,
          palette: spec.palette,
          size: size - pad * 3.5,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: borderColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: FriendexColors.pixelInk, width: 2),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
        ),
        clipBehavior: Clip.hardEdge,
        child: inner,
      ),
    );
  }
}

/// Renders either a real compressed moment photo from IndexedDB or a crisp built-in
/// pixel sample scene ('matcha', 'ramen', 'park', 'cake').
class MomentPhotoThumb extends StatelessWidget {
  const MomentPhotoThumb({
    super.key,
    this.photoId,
    this.sampleKey,
    this.rawBytes,
    this.width = 68,
    this.height = 68,
  });

  final String? photoId;
  final String? sampleKey;
  final Uint8List? rawBytes;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final bytes = rawBytes ?? store.mediaBytesFor(photoId);

    Widget content;
    if (bytes != null) {
      content = Image.memory(
        bytes,
        width: width,
        height: height,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );
    } else {
      final spec = PixelSprites.samplePhotos[sampleKey ?? 'matcha'] ??
          PixelSprites.samplePhotos['matcha']!;
      content = PixelArtWidget(
        grid: spec.grid,
        palette: spec.palette,
        width: width,
        height: height,
        backgroundColor: spec.bg,
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
      ),
      clipBehavior: Clip.hardEdge,
      child: content,
    );
  }
}
