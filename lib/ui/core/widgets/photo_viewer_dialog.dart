import 'package:flutter/material.dart';

import '../state/friendex_store.dart';
import '../theme/friendex_theme.dart';
import 'pixel_avatar.dart';
import 'pixel_wood_frame.dart';
import 'wood_plank_button.dart';

/// Opens a large expandable photo lightbox showing one or all photos from a
/// Memory Log entry, with `< PREV` / `NEXT >` navigation and thumbnail strip.
Future<void> showMomentPhotoViewer(
  BuildContext context, {
  required List<String> photoIds,
  String? sampleKey,
  int initialIndex = 0,
  String caption = '',
  String subtitle = '',
}) async {
  final total = photoIds.isNotEmpty ? photoIds.length : (sampleKey != null ? 1 : 0);
  if (total == 0) return;

  final store = FriendexScope.of(context);
  int current = initialIndex.clamp(0, total - 1);

  await showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final activePhotoId = photoIds.isNotEmpty ? photoIds[current] : null;
        final activeBytes = store.mediaBytesFor(activePhotoId);

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460, maxHeight: 680),
            child: PixelWoodFrame(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        total > 1
                            ? 'PHOTO ${current + 1} / $total'
                            : 'MEMORY PHOTO',
                        style: FriendexText.headingCard(),
                      ),
                      WoodPlankButton(
                        label: 'X',
                        width: 36,
                        height: 36,
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(
                        minHeight: 220,
                        maxHeight: 400,
                      ),
                      decoration: BoxDecoration(
                        color: FriendexColors.pixelInk,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: FriendexColors.pixelInk,
                          width: 2,
                        ),
                      ),
                      clipBehavior: Clip.hardEdge,
                      alignment: Alignment.center,
                      child: activeBytes != null
                          ? InteractiveViewer(
                              minScale: 1.0,
                              maxScale: 3.5,
                              child: Image.memory(
                                activeBytes,
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                              ),
                            )
                          : MomentPhotoThumb(
                              photoId: activePhotoId,
                              sampleKey: sampleKey,
                              width: 320,
                              height: 320,
                            ),
                    ),
                  ),
                  if (total > 1) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: WoodPlankButton(
                            label: '< PREV',
                            tone: WoodTone.oak,
                            expand: true,
                            height: 40,
                            onPressed: current > 0
                                ? () => setModalState(() => current--)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: WoodPlankButton(
                            label: 'NEXT >',
                            tone: WoodTone.gold,
                            expand: true,
                            height: 40,
                            onPressed: current < total - 1
                                ? () => setModalState(() => current++)
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: total,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (_, idx) {
                          final selected = idx == current;
                          return GestureDetector(
                            onTap: () => setModalState(() => current = idx),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: selected
                                      ? FriendexColors.accentCrimson
                                      : FriendexColors.pixelInk,
                                  width: selected ? 2.5 : 1.5,
                                ),
                              ),
                              child: MomentPhotoThumb(
                                photoId: photoIds[idx],
                                width: 44,
                                height: 44,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  if (subtitle.isNotEmpty || caption.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: FriendexText.badge(
                          color: FriendexColors.textSecondary,
                        ),
                      ),
                    if (caption.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        caption,
                        style: FriendexText.bodySecondary(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
