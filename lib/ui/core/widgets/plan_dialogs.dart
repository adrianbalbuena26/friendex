import 'package:flutter/material.dart';

import '../../../domain/models/friend_group.dart';
import '../../../domain/models/moment.dart';
import '../../../domain/models/person.dart';
import '../state/friendex_store.dart';
import '../theme/friendex_theme.dart';
import 'pixel_wood_frame.dart';
import 'wood_plank_button.dart';

Color groupToneColor(String toneKey) {
  return switch (toneKey) {
    'cobalt' => FriendexColors.accentCobalt,
    'amber' => FriendexColors.accentAmber,
    'crimson' => FriendexColors.accentCrimson,
    'plum' => FriendexColors.accentPlum,
    _ => FriendexColors.accentEmerald,
  };
}

String shortPlanDate(DateTime d) {
  const months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
  ];
  return '${months[d.month - 1]} ${d.day}';
}

/// Reusable flat-2D confirmation dialog for deleting a cancelled or unneeded plan.
Future<void> confirmDeletePlan(
  BuildContext context, {
  required FollowUpReminder plan,
  required VoidCallback onConfirm,
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: PixelWoodFrame(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('DELETE PLAN?', style: FriendexText.headingCard()),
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
              Text(
                'Remove "${plan.title}" from your Plans? This cannot be undone.',
                style: FriendexText.bodySecondary(
                  color: FriendexColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: WoodPlankButton(
                      label: 'KEEP',
                      tone: WoodTone.oak,
                      expand: true,
                      height: 44,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: WoodPlankButton(
                      label: 'DELETE',
                      tone: WoodTone.crimson,
                      expand: true,
                      height: 44,
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onConfirm();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Reusable flat-2D modal to create a Plan for either a Person or a Friend Group.
Future<void> showAddPlanModal(
  BuildContext context, {
  Person? person,
  FriendGroup? group,
}) async {
  final store = FriendexScope.of(context);
  final titleCtrl = TextEditingController();
  DateTime due = DateTime.now().add(const Duration(days: 3));
  final targetName = group?.name ?? person?.name ?? 'FRIEND';

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 370),
          child: PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('NEW PLAN', style: FriendexText.headingCard()),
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
                Text(
                  'PLAN FOR ${targetName.toUpperCase()}',
                  style: FriendexText.badge(color: FriendexColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: FriendexColors.screenBg,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: FriendexColors.pixelInk,
                      width: 1.5,
                    ),
                  ),
                  child: TextField(
                    controller: titleCtrl,
                    maxLines: 2,
                    autofocus: true,
                    style: FriendexText.bodySecondary(),
                    decoration: InputDecoration(
                      hintText: group != null
                          ? 'e.g. Saturday ramen catch-up, road trip...'
                          : 'e.g. Grab iced matcha, ask about new job...',
                      hintStyle: FriendexText.bodySecondary(
                        color: FriendexColors.textMuted,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'DATE: ${shortPlanDate(due)}, ${due.year}',
                      style: FriendexText.badge(),
                    ),
                    WoodPlankButton(
                      label: 'PICK DATE',
                      height: 38,
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: due,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setModalState(() => due = picked);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                WoodPlankButton(
                  label: 'SAVE PLAN',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 46,
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    await store.addPlan(
                      personId: group == null ? person?.id : null,
                      groupId: group?.id,
                      title: titleCtrl.text,
                      dueDate: due,
                    );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  titleCtrl.dispose();
}
