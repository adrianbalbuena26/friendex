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

String formatTime12h(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  final ampm = d.hour >= 12 ? 'PM' : 'AM';
  return '$h:$m $ampm';
}

String formatDateTimeShort(DateTime d) =>
    '${shortPlanDate(d)}, ${d.year} • ${formatTime12h(d)}';

/// Reusable flat-2D confirmation dialog for deleting a cancelled or unneeded plan.
Future<void> confirmDeletePlan(
  BuildContext context, {
  required FollowUpReminder plan,
  required VoidCallback onConfirm,
}) async {
  await confirmDeleteItem(
    context,
    heading: 'DELETE PLAN?',
    message: 'Remove "${plan.title}" from your Plans? This cannot be undone.',
    onConfirm: onConfirm,
  );
}

/// Reusable flat-2D confirmation dialog for removing a friend from Friendex.
Future<void> confirmRemovePerson(
  BuildContext context, {
  required Person person,
  required VoidCallback onConfirm,
}) async {
  await confirmDeleteItem(
    context,
    heading: 'REMOVE FRIEND?',
    message:
        'Remove ${person.name} (${person.formattedDexNumber}) from your Friends list? Their personal plans will also be removed.',
    confirmLabel: 'REMOVE',
    onConfirm: onConfirm,
  );
}

/// Generic flat-2D delete confirmation modal.
Future<void> confirmDeleteItem(
  BuildContext context, {
  required String heading,
  required String message,
  String confirmLabel = 'DELETE',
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
                  Text(heading, style: FriendexText.headingCard()),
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
                message,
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
                      label: confirmLabel,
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

/// Custom Date & Time Calendar Reminder dialog used by "SAVE TO CALENDAR",
/// "ADD TO CALENDAR", and "REMIND ME" across Home, Friends, Circles, and Personal.
Future<void> showCustomCalendarReminderModal(
  BuildContext context, {
  required String uid,
  required String title,
  required String description,
  required DateTime initialEventDateTime,
  DateTime? initialReminderDateTime,
  bool repeatYearly = false,
  String modalHeading = 'SAVE TO CALENDAR',
  String buttonLabel = 'SAVE TO CALENDAR',
}) async {
  final store = FriendexScope.of(context);
  DateTime eventDt = initialEventDateTime;
  DateTime reminderDt = initialReminderDateTime ??
      eventDt.subtract(const Duration(days: 1));
  if (reminderDt.isBefore(DateTime.now())) {
    reminderDt = eventDt;
  }

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        Future<void> pickDateFor(bool isEvent) async {
          final current = isEvent ? eventDt : reminderDt;
          final picked = await showDatePicker(
            context: ctx,
            initialDate: current,
            firstDate: DateTime(2020),
            lastDate: DateTime.now().add(const Duration(days: 730)),
          );
          if (picked == null) return;
          setModalState(() {
            final updated = DateTime(
              picked.year,
              picked.month,
              picked.day,
              current.hour,
              current.minute,
            );
            if (isEvent) {
              eventDt = updated;
            } else {
              reminderDt = updated;
            }
          });
        }

        Future<void> pickTimeFor(bool isEvent) async {
          final current = isEvent ? eventDt : reminderDt;
          final picked = await showTimePicker(
            context: ctx,
            initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
          );
          if (picked == null) return;
          setModalState(() {
            final updated = DateTime(
              current.year,
              current.month,
              current.day,
              picked.hour,
              picked.minute,
            );
            if (isEvent) {
              eventDt = updated;
            } else {
              reminderDt = updated;
            }
          });
        }

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: SingleChildScrollView(
              child: PixelWoodFrame(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            modalHeading,
                            style: FriendexText.headingCard(),
                          ),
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
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: FriendexColors.cardWarm,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: FriendexColors.pixelInk,
                          width: 1.5,
                        ),
                      ),
                      child: Text(title, style: FriendexText.bodyPrimary()),
                    ),
                    const SizedBox(height: 12),

                    // Event Date & Time
                    Text(
                      'EVENT DATE & TIME',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: FriendexColors.screenBg,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: FriendexColors.pixelInk,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            formatDateTimeShort(eventDt),
                            style: FriendexText.bodyPrimary(),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: WoodPlankButton(
                                  label: 'EVENT DATE',
                                  tone: WoodTone.oak,
                                  expand: true,
                                  height: 36,
                                  onPressed: () => pickDateFor(true),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: WoodPlankButton(
                                  label: 'EVENT TIME',
                                  tone: WoodTone.oak,
                                  expand: true,
                                  height: 36,
                                  onPressed: () => pickTimeFor(true),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Custom Reminder Date & Time
                    Text(
                      'REMIND ME AT (CUSTOM DATE & TIME)',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _QuickReminderChip(
                          label: 'AT EVENT',
                          onTap: () => setModalState(() => reminderDt = eventDt),
                        ),
                        _QuickReminderChip(
                          label: '1 HR BEFORE',
                          onTap: () => setModalState(
                            () => reminderDt =
                                eventDt.subtract(const Duration(hours: 1)),
                          ),
                        ),
                        _QuickReminderChip(
                          label: '1 DAY BEFORE',
                          onTap: () => setModalState(
                            () => reminderDt =
                                eventDt.subtract(const Duration(days: 1)),
                          ),
                        ),
                        _QuickReminderChip(
                          label: '5 DAYS BEFORE',
                          onTap: () => setModalState(
                            () => reminderDt =
                                eventDt.subtract(const Duration(days: 5)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: FriendexColors.mintTint,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: FriendexColors.pixelInk,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            formatDateTimeShort(reminderDt),
                            style: FriendexText.bodyPrimary(
                              color: FriendexColors.textEmerald,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: WoodPlankButton(
                                  label: 'REMIND DATE',
                                  tone: WoodTone.gold,
                                  expand: true,
                                  height: 36,
                                  onPressed: () => pickDateFor(false),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: WoodPlankButton(
                                  label: 'REMIND TIME',
                                  tone: WoodTone.gold,
                                  expand: true,
                                  height: 36,
                                  onPressed: () => pickTimeFor(false),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Opens in your iPhone Calendar with a native pop-up alert at your exact chosen date & time.',
                      style: FriendexText.caption(),
                    ),
                    const SizedBox(height: 12),
                    WoodPlankButton(
                      label: buttonLabel,
                      tone: WoodTone.crimson,
                      expand: true,
                      height: 46,
                      onPressed: () async {
                        await store.exportCustomCalendarEvent(
                          uid: uid,
                          title: title,
                          description: description,
                          eventDateTime: eventDt,
                          reminderDateTime: reminderDt,
                          repeatYearly: repeatYearly,
                        );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _QuickReminderChip extends StatelessWidget {
  const _QuickReminderChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: FriendexColors.cardWarm,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
        ),
        child: Text(label, style: FriendexText.badge()),
      ),
    );
  }
}

/// Reusable flat-2D modal to create a Plan for either a Person or a Circle of Friends.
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
