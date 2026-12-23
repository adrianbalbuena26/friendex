import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../domain/models/personal_models.dart';
import '../../core/state/friendex_store.dart';
import '../../core/theme/friendex_theme.dart';
import '../../core/widgets/pixel_art.dart';
import '../../core/widgets/pixel_wood_frame.dart';
import '../../core/widgets/plan_dialogs.dart';
import '../../core/widgets/type_pill.dart';
import '../../core/widgets/wood_plank_button.dart';
import '../../core/widgets/wood_signboard.dart';

enum _PersonalSection { plans, buyList, qrCodes, utang }

enum _UtangFilter { unpaid, all, paid }

/// PERSONAL tab:
/// 1. Personal Plans (Add to Calendar + Remind Me + Done + Delete)
/// 2. What to Buy (Shopping list with custom iPhone Calendar reminders)
/// 3. Social QR Codes (Upload QR images from phone & present full-screen to scan)
/// 4. Utang List (I Owe / Owes Me with preset amounts & Paid tracking)
class PersonalScreen extends StatefulWidget {
  const PersonalScreen({super.key});

  @override
  State<PersonalScreen> createState() => _PersonalScreenState();
}

class _PersonalScreenState extends State<PersonalScreen> {
  _PersonalSection _section = _PersonalSection.plans;
  _UtangFilter _utangFilter = _UtangFilter.unpaid;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final activePlans = store.personalPlans.where((p) => !p.isDone).length;
    final activeBuy = store.buyItems.where((b) => !b.isBought).length;
    final unpaidUtang = store.utangList.where((u) => !u.isPaid).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // Top Header Box
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            color: FriendexColors.cavity,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: FriendexColors.pixelInk, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PERSONAL', style: FriendexText.headingScreen()),
              const SizedBox(height: 2),
              Text(
                '$activePlans plans • $activeBuy to buy • ${store.socialQrs.length} QRs • $unpaidUtang unpaid utang',
                style: FriendexText.caption(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4-Section Flat Switcher
        Row(
          children: [
            _SectionTabButton(
              label: 'PLANS',
              active: _section == _PersonalSection.plans,
              onTap: () => setState(() => _section = _PersonalSection.plans),
            ),
            const SizedBox(width: 6),
            _SectionTabButton(
              label: 'BUY LIST',
              active: _section == _PersonalSection.buyList,
              onTap: () => setState(() => _section = _PersonalSection.buyList),
            ),
            const SizedBox(width: 6),
            _SectionTabButton(
              label: 'QR CODES',
              active: _section == _PersonalSection.qrCodes,
              onTap: () => setState(() => _section = _PersonalSection.qrCodes),
            ),
            const SizedBox(width: 6),
            _SectionTabButton(
              label: 'UTANG',
              active: _section == _PersonalSection.utang,
              onTap: () => setState(() => _section = _PersonalSection.utang),
            ),
          ],
        ),
        const SizedBox(height: 16),

        switch (_section) {
          _PersonalSection.plans => _buildPersonalPlans(context, store),
          _PersonalSection.buyList => _buildBuyList(context, store),
          _PersonalSection.qrCodes => _buildQrCodes(context, store),
          _PersonalSection.utang => _buildUtangList(context, store),
        },
      ],
    );
  }

  // ===========================================================================
  // 1. PERSONAL PLANS (not involving friends/family)
  // ===========================================================================
  Widget _buildPersonalPlans(BuildContext context, FriendexStore store) {
    final active = store.personalPlans.where((p) => !p.isDone).toList();
    final completed = store.personalPlans.where((p) => p.isDone).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'PERSONAL PLANS'),
            SkyPill(
              label: '+ ADD PLAN',
              onTap: () => _showAddPersonalPlanModal(context),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (active.isEmpty)
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Track your solo errands, workouts, appointments, or goals here — separate from friends & family.',
                  style: FriendexText.bodySecondary(
                    color: FriendexColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                WoodPlankButton(
                  label: '+ ADD PERSONAL PLAN',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 44,
                  onPressed: () => _showAddPersonalPlanModal(context),
                ),
              ],
            ),
          )
        else
          for (final p in active) ...[
            _PersonalPlanCard(
              plan: p,
              onAddToCalendar: () => showCustomCalendarReminderModal(
                context,
                uid: 'friendex-personal-${p.id}',
                title: p.title,
                description: p.notes.isNotEmpty
                    ? p.notes
                    : 'Personal plan saved in Friendex.',
                initialEventDateTime: p.dueDateTime,
                initialReminderDateTime:
                    p.dueDateTime.subtract(const Duration(hours: 1)),
                modalHeading: 'ADD TO CALENDAR',
                buttonLabel: 'ADD TO CALENDAR',
              ),
              onRemindMe: () => showCustomCalendarReminderModal(
                context,
                uid: 'friendex-remind-${p.id}',
                title: 'Reminder: ${p.title}',
                description: p.notes.isNotEmpty
                    ? p.notes
                    : 'Personal reminder set from Friendex.',
                initialEventDateTime: p.dueDateTime,
                initialReminderDateTime: p.dueDateTime,
                modalHeading: 'REMIND ME (CUSTOM ALERT)',
                buttonLabel: 'SET IPHONE ALERT',
              ),
              onToggleDone: () => store.togglePersonalPlanDone(p.id),
              onDelete: () => confirmDeleteItem(
                context,
                heading: 'DELETE PERSONAL PLAN?',
                message: 'Remove "${p.title}" from your personal plans?',
                onConfirm: () => store.deletePersonalPlan(p.id),
              ),
            ),
            const SizedBox(height: 10),
          ],
        if (completed.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerLeft,
            child: WoodSignboard(title: 'COMPLETED'),
          ),
          const SizedBox(height: 8),
          for (final p in completed) ...[
            PixelWoodFrame(
              cavityColor: FriendexColors.cardWarm,
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  const InlineIconTile(
                    spec: PixelSprites.checkGreen,
                    tileSize: 34,
                    iconSize: 15,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.title,
                          style: FriendexText.bodyPrimary(
                            color: FriendexColors.textMuted,
                          ),
                        ),
                        Text(
                          formatDateTimeShort(p.dueDateTime),
                          style: FriendexText.caption(),
                        ),
                      ],
                    ),
                  ),
                  WoodPlankButton(
                    label: 'UNDO',
                    tone: WoodTone.oak,
                    width: 56,
                    height: 36,
                    padding: EdgeInsets.zero,
                    textStyle: FriendexText.badge(color: FriendexColors.pixelInk),
                    onPressed: () => store.togglePersonalPlanDone(p.id),
                  ),
                  const SizedBox(width: 6),
                  WoodPlankButton(
                    label: 'DEL',
                    tone: WoodTone.crimson,
                    width: 44,
                    height: 36,
                    padding: EdgeInsets.zero,
                    textStyle:
                        FriendexText.badge(color: FriendexColors.textInverse),
                    onPressed: () => store.deletePersonalPlan(p.id),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }

  Future<void> _showAddPersonalPlanModal(BuildContext context) async {
    final store = FriendexScope.of(context);
    final titleCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final now = DateTime.now();
    DateTime due = DateTime(now.year, now.month, now.day + 1, 9, 0);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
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
                        Text('NEW PERSONAL PLAN',
                            style: FriendexText.headingCard()),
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
                    _InputBox(
                      label: 'PLAN TITLE *',
                      controller: titleCtrl,
                      hint: 'e.g. Dentist appointment, Renew ID, Gym session',
                      autofocus: true,
                    ),
                    const SizedBox(height: 10),
                    _InputBox(
                      label: 'NOTES (OPTIONAL)',
                      controller: notesCtrl,
                      hint: 'Location, things to bring...',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'DATE & TIME: ${formatDateTimeShort(due)}',
                      style: FriendexText.badge(),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: WoodPlankButton(
                            label: 'PICK DATE',
                            tone: WoodTone.oak,
                            expand: true,
                            height: 38,
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: due,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 730)),
                              );
                              if (picked != null) {
                                setModalState(() {
                                  due = DateTime(
                                    picked.year,
                                    picked.month,
                                    picked.day,
                                    due.hour,
                                    due.minute,
                                  );
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: WoodPlankButton(
                            label: 'PICK TIME',
                            tone: WoodTone.oak,
                            expand: true,
                            height: 38,
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: TimeOfDay(
                                  hour: due.hour,
                                  minute: due.minute,
                                ),
                              );
                              if (picked != null) {
                                setModalState(() {
                                  due = DateTime(
                                    due.year,
                                    due.month,
                                    due.day,
                                    picked.hour,
                                    picked.minute,
                                  );
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    WoodPlankButton(
                      label: 'SAVE PERSONAL PLAN',
                      tone: WoodTone.crimson,
                      expand: true,
                      height: 46,
                      onPressed: () async {
                        if (titleCtrl.text.trim().isEmpty) return;
                        await store.addPersonalPlan(
                          title: titleCtrl.text,
                          notes: notesCtrl.text,
                          dueDateTime: due,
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
      ),
    );
    titleCtrl.dispose();
    notesCtrl.dispose();
  }

  // ===========================================================================
  // 2. WHAT TO BUY (Shopping List + iPhone Calendar custom reminders)
  // ===========================================================================
  Widget _buildBuyList(BuildContext context, FriendexStore store) {
    final pending = store.buyItems.where((b) => !b.isBought).toList();
    final bought = store.buyItems.where((b) => b.isBought).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'WHAT TO BUY'),
            SkyPill(
              label: '+ ADD ITEM',
              onTap: () => _showAddBuyItemModal(context),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (pending.isNotEmpty) ...[
          WoodPlankButton(
            label: 'SAVE FULL BUY LIST TO CALENDAR (${pending.length})',
            tone: WoodTone.gold,
            expand: true,
            height: 42,
            onPressed: () {
              final now = DateTime.now();
              final defaultDt = DateTime(now.year, now.month, now.day, 17, 0);
              final summaryLines = pending
                  .map((b) =>
                      '- ${b.name}${b.estimatedPrice != null ? " (PHP ${_fmtPeso(b.estimatedPrice!)})" : ""}${b.note.isNotEmpty ? " — ${b.note}" : ""}')
                  .join('\n');
              showCustomCalendarReminderModal(
                context,
                uid: 'friendex-buylist-${now.millisecondsSinceEpoch}',
                title: 'Shopping List (${pending.length} items)',
                description: 'What to Buy:\n$summaryLines',
                initialEventDateTime: defaultDt.isBefore(now)
                    ? defaultDt.add(const Duration(days: 1))
                    : defaultDt,
                initialReminderDateTime: defaultDt.isBefore(now)
                    ? defaultDt.add(const Duration(days: 1))
                    : defaultDt,
                modalHeading: 'SAVE BUY LIST TO CALENDAR',
                buttonLabel: 'SAVE TO IPHONE CALENDAR',
              );
            },
          ),
          const SizedBox(height: 10),
        ],
        if (pending.isEmpty)
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'List groceries, essentials, or gifts you need to buy — then save a custom date & time reminder straight to your iPhone Calendar.',
                  style: FriendexText.bodySecondary(
                    color: FriendexColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                WoodPlankButton(
                  label: '+ ADD WHAT TO BUY',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 44,
                  onPressed: () => _showAddBuyItemModal(context),
                ),
              ],
            ),
          )
        else
          for (final item in pending) ...[
            PixelWoodFrame(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InlineIconTile(
                        spec: PixelSprites.cake,
                        tileSize: 36,
                        iconSize: 16,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: FriendexText.bodyPrimary()),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (item.estimatedPrice != null)
                                  TypePill(
                                    label: 'PHP ${_fmtPeso(item.estimatedPrice!)}',
                                    backgroundColor: FriendexColors.accentGold,
                                    textColor: FriendexColors.pixelInk,
                                  ),
                                if (item.reminderDateTime != null)
                                  TypePill(
                                    label: formatDateTimeShort(
                                      item.reminderDateTime!,
                                    ),
                                    backgroundColor:
                                        FriendexColors.accentCobalt,
                                    textColor: FriendexColors.textInverse,
                                  ),
                                if (item.note.isNotEmpty)
                                  Text(item.note, style: FriendexText.caption()),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: WoodPlankButton(
                          label: 'SAVE TO CALENDAR',
                          tone: WoodTone.oak,
                          expand: true,
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          textStyle: FriendexText.badge(
                            color: FriendexColors.pixelInk,
                          ),
                          onPressed: () {
                            final now = DateTime.now();
                            final dt = item.reminderDateTime ??
                                DateTime(now.year, now.month, now.day + 1, 10, 0);
                            showCustomCalendarReminderModal(
                              context,
                              uid: 'friendex-buy-${item.id}',
                              title: 'Buy: ${item.name}',
                              description: [
                                if (item.estimatedPrice != null)
                                  'Budget: PHP ${_fmtPeso(item.estimatedPrice!)}',
                                if (item.note.isNotEmpty) item.note,
                                'Saved from Friendex What to Buy list.',
                              ].join('\n'),
                              initialEventDateTime: dt,
                              initialReminderDateTime: dt,
                              modalHeading: 'REMINDER TO BUY',
                              buttonLabel: 'SAVE TO IPHONE CALENDAR',
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      WoodPlankButton(
                        label: 'DONE',
                        tone: WoodTone.emerald,
                        width: 58,
                        height: 38,
                        padding: EdgeInsets.zero,
                        textStyle: FriendexText.badge(
                          color: FriendexColors.textInverse,
                        ),
                        onPressed: () => store.toggleBuyItemBought(item.id),
                      ),
                      const SizedBox(width: 6),
                      WoodPlankButton(
                        label: 'DEL',
                        tone: WoodTone.crimson,
                        width: 48,
                        height: 38,
                        padding: EdgeInsets.zero,
                        textStyle: FriendexText.badge(
                          color: FriendexColors.textInverse,
                        ),
                        onPressed: () => store.deleteBuyItem(item.id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        if (bought.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Align(
            alignment: Alignment.centerLeft,
            child: WoodSignboard(title: 'BOUGHT'),
          ),
          const SizedBox(height: 8),
          for (final item in bought) ...[
            PixelWoodFrame(
              cavityColor: FriendexColors.cardWarm,
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  const InlineIconTile(
                    spec: PixelSprites.checkGreen,
                    tileSize: 32,
                    iconSize: 14,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.name,
                      style: FriendexText.bodyPrimary(
                        color: FriendexColors.textMuted,
                      ),
                    ),
                  ),
                  WoodPlankButton(
                    label: 'UNDO',
                    tone: WoodTone.oak,
                    width: 54,
                    height: 34,
                    padding: EdgeInsets.zero,
                    textStyle: FriendexText.badge(color: FriendexColors.pixelInk),
                    onPressed: () => store.toggleBuyItemBought(item.id),
                  ),
                  const SizedBox(width: 6),
                  WoodPlankButton(
                    label: 'DEL',
                    tone: WoodTone.crimson,
                    width: 44,
                    height: 34,
                    padding: EdgeInsets.zero,
                    textStyle:
                        FriendexText.badge(color: FriendexColors.textInverse),
                    onPressed: () => store.deleteBuyItem(item.id),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }

  Future<void> _showAddBuyItemModal(BuildContext context) async {
    final store = FriendexScope.of(context);
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final now = DateTime.now();
    DateTime reminderDt = DateTime(now.year, now.month, now.day + 1, 10, 0);
    bool saveToCalendarNow = true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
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
                        Text('ADD WHAT TO BUY',
                            style: FriendexText.headingCard()),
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
                    _InputBox(
                      label: 'ITEM TO BUY *',
                      controller: nameCtrl,
                      hint: 'e.g. Matcha powder, USB-C cable, Birthday gift',
                      autofocus: true,
                    ),
                    const SizedBox(height: 10),
                    _InputBox(
                      label: 'ESTIMATED PRICE IN PHP (OPTIONAL)',
                      controller: priceCtrl,
                      hint: 'e.g. 250',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 10),
                    _InputBox(
                      label: 'STORE / NOTE (OPTIONAL)',
                      controller: noteCtrl,
                      hint: 'e.g. SM Hypermarket, Watsons',
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'REMIND ME AT: ${formatDateTimeShort(reminderDt)}',
                      style: FriendexText.badge(
                        color: FriendexColors.textEmerald,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: WoodPlankButton(
                            label: 'REMIND DATE',
                            tone: WoodTone.gold,
                            expand: true,
                            height: 36,
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: reminderDt,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 730)),
                              );
                              if (picked != null) {
                                setModalState(() {
                                  reminderDt = DateTime(
                                    picked.year,
                                    picked.month,
                                    picked.day,
                                    reminderDt.hour,
                                    reminderDt.minute,
                                  );
                                });
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: WoodPlankButton(
                            label: 'REMIND TIME',
                            tone: WoodTone.gold,
                            expand: true,
                            height: 36,
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: TimeOfDay(
                                  hour: reminderDt.hour,
                                  minute: reminderDt.minute,
                                ),
                              );
                              if (picked != null) {
                                setModalState(() {
                                  reminderDt = DateTime(
                                    reminderDt.year,
                                    reminderDt.month,
                                    reminderDt.day,
                                    picked.hour,
                                    picked.minute,
                                  );
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => setModalState(
                        () => saveToCalendarNow = !saveToCalendarNow,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: saveToCalendarNow
                              ? FriendexColors.mintTint
                              : FriendexColors.cardWarm,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: FriendexColors.pixelInk,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: saveToCalendarNow
                                    ? FriendexColors.accentEmerald
                                    : FriendexColors.screenBg,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: FriendexColors.pixelInk,
                                  width: 1.5,
                                ),
                              ),
                              child: saveToCalendarNow
                                  ? PixelArtWidget(
                                      grid: PixelSprites.checkGreen.grid,
                                      palette: const {
                                        'G': FriendexColors.textInverse,
                                      },
                                      width: 12,
                                      height: 10,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Also save custom reminder to iPhone Calendar',
                                style: FriendexText.caption(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    WoodPlankButton(
                      label: saveToCalendarNow
                          ? 'ADD & SAVE TO CALENDAR'
                          : 'ADD TO BUY LIST',
                      tone: WoodTone.crimson,
                      expand: true,
                      height: 46,
                      onPressed: () async {
                        if (nameCtrl.text.trim().isEmpty) return;
                        final parsedPrice =
                            double.tryParse(priceCtrl.text.trim());
                        final created = await store.addBuyItem(
                          name: nameCtrl.text,
                          note: noteCtrl.text,
                          estimatedPrice: parsedPrice,
                          reminderDateTime: reminderDt,
                        );
                        if (saveToCalendarNow) {
                          await store.exportCustomCalendarEvent(
                            uid: 'friendex-buy-${created.id}',
                            title: 'Buy: ${created.name}',
                            description: [
                              if (created.estimatedPrice != null)
                                'Budget: PHP ${_fmtPeso(created.estimatedPrice!)}',
                              if (created.note.isNotEmpty) created.note,
                              'Saved from Friendex What to Buy list.',
                            ].join('\n'),
                            eventDateTime: reminderDt,
                            reminderDateTime: reminderDt,
                          );
                        }
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    priceCtrl.dispose();
    noteCtrl.dispose();
  }

  // ===========================================================================
  // 3. SOCIAL MEDIA QR CODES (Upload from phone & Present Full-Screen to Scan)
  // ===========================================================================
  Widget _buildQrCodes(BuildContext context, FriendexStore store) {
    final qrs = store.socialQrs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'MY SOCIAL QR CODES'),
            SkyPill(
              label: '+ UPLOAD QR',
              onTap: () => _showUploadQrModal(context),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (qrs.isEmpty)
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Keep your Instagram, Facebook, TikTok, LinkedIn, or GCash QR codes ready to scan offline.',
                  style: FriendexText.bodySecondary(
                    color: FriendexColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tip: Generate a QR code from any QR generator website or social app, save it to your phone, and import it here.',
                  style: FriendexText.caption(),
                ),
                const SizedBox(height: 12),
                WoodPlankButton(
                  label: '+ UPLOAD YOUR FIRST QR CODE',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 44,
                  onPressed: () => _showUploadQrModal(context),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: qrs.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final qr = qrs[index];
              final bytes = store.mediaBytesFor(qr.imageId);
              final badgeColor = groupToneColor(qr.toneKey);
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => _showQrScannerModal(context, qr, bytes),
                  child: PixelWoodFrame(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: TypePill(
                                label: qr.platform,
                                backgroundColor: badgeColor,
                                textColor: FriendexColors.textInverse,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => confirmDeleteItem(
                                context,
                                heading: 'DELETE QR CODE?',
                                message:
                                    'Remove your ${qr.platform} QR code from Friendex?',
                                onConfirm: () => store.deleteSocialQr(qr.id),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(2),
                                child: Text(
                                  'X',
                                  style: FriendexText.badge(
                                    color: FriendexColors.textCrimson,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: FriendexColors.pixelInk,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: bytes != null
                                ? Image.memory(
                                    bytes,
                                    fit: BoxFit.contain,
                                    gaplessPlayback: true,
                                  )
                                : Text('QR', style: FriendexText.headingCard()),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          qr.handle.isNotEmpty ? qr.handle : 'Tap to scan',
                          style: FriendexText.caption(),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Future<void> _showQrScannerModal(
    BuildContext context,
    SocialQrCard qr,
    Uint8List? bytes,
  ) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TypePill(
                      label: qr.platform,
                      backgroundColor: groupToneColor(qr.toneKey),
                      textColor: FriendexColors.textInverse,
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
                const SizedBox(height: 12),
                // High-contrast white quiet zone for effortless camera scanning
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: FriendexColors.pixelInk,
                      width: 2,
                    ),
                  ),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: bytes != null
                        ? Image.memory(
                            bytes,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                          )
                        : Center(
                            child: Text(
                              'QR IMAGE MISSING',
                              style: FriendexText.headingCard(),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  qr.platform.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: FriendexText.headingScreen(),
                ),
                if (qr.handle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    qr.handle,
                    textAlign: TextAlign.center,
                    style: FriendexText.bodyPrimary(
                      color: FriendexColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'Point a phone camera here to scan',
                  textAlign: TextAlign.center,
                  style: FriendexText.caption(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showUploadQrModal(BuildContext context) async {
    final store = FriendexScope.of(context);
    final platformCtrl = TextEditingController(text: 'Instagram');
    final handleCtrl = TextEditingController();
    String toneKey = 'crimson';
    Uint8List? qrBytes;

    const presets = [
      ('Instagram', 'crimson'),
      ('Facebook', 'cobalt'),
      ('TikTok', 'plum'),
      ('LinkedIn', 'cobalt'),
      ('GCash', 'cobalt'),
      ('Discord', 'plum'),
      ('X / Twitter', 'amber'),
      ('Other', 'emerald'),
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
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
                        Text('UPLOAD SOCIAL QR',
                            style: FriendexText.headingCard()),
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
                      'PLATFORM PRESETS',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final p in presets)
                          GestureDetector(
                            onTap: () => setModalState(() {
                              platformCtrl.text = p.$1 == 'Other' ? '' : p.$1;
                              toneKey = p.$2;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: platformCtrl.text.toLowerCase() ==
                                        p.$1.toLowerCase()
                                    ? groupToneColor(p.$2)
                                    : FriendexColors.cardWarm,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: FriendexColors.pixelInk,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                p.$1.toUpperCase(),
                                style: FriendexText.badge(
                                  color: platformCtrl.text.toLowerCase() ==
                                          p.$1.toLowerCase()
                                      ? FriendexColors.textInverse
                                      : FriendexColors.pixelInk,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _InputBox(
                      label: 'SOCIAL PLATFORM NAME *',
                      controller: platformCtrl,
                      hint: 'e.g. Instagram, Facebook, LinkedIn',
                    ),
                    const SizedBox(height: 10),
                    _InputBox(
                      label: 'USERNAME / HANDLE (OPTIONAL)',
                      controller: handleCtrl,
                      hint: 'e.g. @adrian.dev',
                    ),
                    const SizedBox(height: 12),
                    if (qrBytes != null) ...[
                      Center(
                        child: Container(
                          width: 150,
                          height: 150,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: FriendexColors.pixelInk,
                              width: 2,
                            ),
                          ),
                          child: Image.memory(qrBytes!, fit: BoxFit.contain),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    WoodPlankButton(
                      label: qrBytes == null
                          ? 'IMPORT QR IMAGE FROM PHONE'
                          : 'CHANGE QR IMAGE',
                      tone: WoodTone.gold,
                      expand: true,
                      height: 44,
                      onPressed: () async {
                        final picked = await store.pickImageFromDevice();
                        if (picked == null) return;
                        setModalState(() => qrBytes = picked);
                      },
                    ),
                    const SizedBox(height: 12),
                    WoodPlankButton(
                      label: 'SAVE QR CODE',
                      tone: WoodTone.crimson,
                      expand: true,
                      height: 46,
                      onPressed: qrBytes == null
                          ? null
                          : () async {
                              if (platformCtrl.text.trim().isEmpty) return;
                              await store.addSocialQr(
                                platform: platformCtrl.text,
                                handle: handleCtrl.text,
                                qrImageBytes: qrBytes!,
                                toneKey: toneKey,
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
      ),
    );
    platformCtrl.dispose();
    handleCtrl.dispose();
  }

  // ===========================================================================
  // 4. UTANG LIST (Debt Tracker with Preset Amounts + Paid Button)
  // ===========================================================================
  Widget _buildUtangList(BuildContext context, FriendexStore store) {
    final filtered = store.utangList.where((u) {
      return switch (_utangFilter) {
        _UtangFilter.unpaid => !u.isPaid,
        _UtangFilter.paid => u.isPaid,
        _UtangFilter.all => true,
      };
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 2-up Totals Strip
        Row(
          children: [
            Expanded(
              child: PixelWoodFrame(
                borderBandWidth: 6,
                cavityColor: FriendexColors.cardWarm,
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'I OWE FRIENDS',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'PHP ${_fmtPeso(store.totalIOwe)}',
                      style: FriendexText.headingScreen(
                        color: FriendexColors.textCrimson,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: PixelWoodFrame(
                borderBandWidth: 6,
                cavityColor: FriendexColors.cardWarm,
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FRIENDS OWE ME',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'PHP ${_fmtPeso(store.totalOwedToMe)}',
                      style: FriendexText.headingScreen(
                        color: FriendexColors.textEmerald,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'UTANG LIST'),
            SkyPill(
              label: '+ ADD UTANG',
              onTap: () => _showAddUtangModal(context),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Filter Pills
        Row(
          children: [
            for (final f in _UtangFilter.values) ...[
              if (f != _UtangFilter.unpaid) const SizedBox(width: 6),
              GestureDetector(
                onTap: () => setState(() => _utangFilter = f),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _utangFilter == f
                        ? FriendexColors.pixelInk
                        : FriendexColors.card,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: FriendexColors.pixelInk,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    f.name.toUpperCase(),
                    style: FriendexText.badge(
                      color: _utangFilter == f
                          ? FriendexColors.textInverse
                          : FriendexColors.pixelInk,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),

        if (filtered.isEmpty)
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  store.utangList.isEmpty
                      ? 'Keep track of who you owe and who owes you — with 1-tap preset amounts and a Paid button.'
                      : 'No ${_utangFilter.name} entries right now.',
                  style: FriendexText.bodySecondary(
                    color: FriendexColors.textSecondary,
                  ),
                ),
                if (store.utangList.isEmpty) ...[
                  const SizedBox(height: 12),
                  WoodPlankButton(
                    label: '+ ADD TO UTANG LIST',
                    tone: WoodTone.crimson,
                    expand: true,
                    height: 44,
                    onPressed: () => _showAddUtangModal(context),
                  ),
                ],
              ],
            ),
          )
        else
          for (final u in filtered) ...[
            PixelWoodFrame(
              cavityColor:
                  u.isPaid ? FriendexColors.cardWarm : FriendexColors.cavity,
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                TypePill(
                                  label: u.iOweThem ? 'I OWE' : 'OWES ME',
                                  backgroundColor: u.iOweThem
                                      ? FriendexColors.accentCrimson
                                      : FriendexColors.accentEmerald,
                                  textColor: FriendexColors.textInverse,
                                ),
                                if (u.isPaid)
                                  const TypePill(
                                    label: 'PAID',
                                    backgroundColor: FriendexColors.accentGold,
                                    textColor: FriendexColors.pixelInk,
                                  ),
                                Text(
                                  u.personName.toUpperCase(),
                                  style: FriendexText.headingCard(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            if (u.note.isNotEmpty)
                              Text(u.note, style: FriendexText.bodySecondary()),
                            Text(
                              u.isPaid && u.paidAt != null
                                  ? 'Paid on ${shortPlanDate(u.paidAt!)}'
                                  : 'Logged ${shortPlanDate(u.createdAt)}',
                              style: FriendexText.caption(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'PHP ${_fmtPeso(u.amount)}',
                        style: FriendexText.headingScreen(
                          color: u.isPaid
                              ? FriendexColors.textMuted
                              : (u.iOweThem
                                  ? FriendexColors.textCrimson
                                  : FriendexColors.textEmerald),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: WoodPlankButton(
                          label: u.isPaid ? 'MARK UNPAID' : 'MARK PAID',
                          tone: u.isPaid ? WoodTone.oak : WoodTone.emerald,
                          expand: true,
                          height: 38,
                          onPressed: () => store.toggleUtangPaid(u.id),
                        ),
                      ),
                      const SizedBox(width: 6),
                      WoodPlankButton(
                        label: 'DEL',
                        tone: WoodTone.crimson,
                        width: 48,
                        height: 38,
                        padding: EdgeInsets.zero,
                        textStyle: FriendexText.badge(
                          color: FriendexColors.textInverse,
                        ),
                        onPressed: () => confirmDeleteItem(
                          context,
                          heading: 'DELETE UTANG?',
                          message:
                              'Remove PHP ${_fmtPeso(u.amount)} (${u.personName}) from your Utang List?',
                          onConfirm: () => store.deleteUtang(u.id),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Future<void> _showAddUtangModal(BuildContext context) async {
    final store = FriendexScope.of(context);
    final nameCtrl = TextEditingController();
    final amountCtrl = TextEditingController(text: '100');
    final noteCtrl = TextEditingController();
    bool iOweThem = true;
    String? linkedPersonId;

    const presets = [20, 50, 100, 200, 500, 1000];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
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
                        Text('ADD TO UTANG LIST',
                            style: FriendexText.headingCard()),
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
                    Row(
                      children: [
                        Expanded(
                          child: WoodPlankButton(
                            label: 'I OWE THEM',
                            tone: iOweThem ? WoodTone.crimson : WoodTone.oak,
                            expand: true,
                            height: 40,
                            onPressed: () =>
                                setModalState(() => iOweThem = true),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: WoodPlankButton(
                            label: 'THEY OWE ME',
                            tone: !iOweThem ? WoodTone.emerald : WoodTone.oak,
                            expand: true,
                            height: 40,
                            onPressed: () =>
                                setModalState(() => iOweThem = false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _InputBox(
                      label: 'FRIEND NAME *',
                      controller: nameCtrl,
                      hint: 'Type a name or tap a friend below',
                    ),
                    if (store.people.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final p in store.people.take(6))
                            GestureDetector(
                              onTap: () => setModalState(() {
                                nameCtrl.text = p.name;
                                linkedPersonId = p.id;
                              }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: linkedPersonId == p.id
                                      ? FriendexColors.mintTint
                                      : FriendexColors.cardWarm,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: FriendexColors.pixelInk,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  p.name.split(' ').first.toUpperCase(),
                                  style: FriendexText.badge(),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'PRESET AMOUNTS (1-TAP)',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final amt in presets)
                          GestureDetector(
                            onTap: () => setModalState(
                              () => amountCtrl.text = '$amt',
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: amountCtrl.text.trim() == '$amt'
                                    ? FriendexColors.accentGold
                                    : FriendexColors.cardWarm,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: FriendexColors.pixelInk,
                                  width: 1.5,
                                ),
                              ),
                              child: Text('PHP $amt', style: FriendexText.badge()),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _InputBox(
                      label: 'CUSTOM AMOUNT (PHP) *',
                      controller: amountCtrl,
                      hint: 'e.g. 150',
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 10),
                    _InputBox(
                      label: 'WHAT WAS IT FOR? (OPTIONAL)',
                      controller: noteCtrl,
                      hint: 'e.g. Grab fare, Samgyup, Iced coffee',
                    ),
                    const SizedBox(height: 14),
                    WoodPlankButton(
                      label: 'SAVE TO UTANG LIST',
                      tone: WoodTone.crimson,
                      expand: true,
                      height: 46,
                      onPressed: () async {
                        final amt = double.tryParse(amountCtrl.text.trim());
                        if (nameCtrl.text.trim().isEmpty ||
                            amt == null ||
                            amt <= 0) {
                          return;
                        }
                        await store.addUtang(
                          personName: nameCtrl.text,
                          personId: linkedPersonId,
                          amount: amt,
                          iOweThem: iOweThem,
                          note: noteCtrl.text,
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
      ),
    );
    nameCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
  }

  String _fmtPeso(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(2);
  }
}

class _SectionTabButton extends StatelessWidget {
  const _SectionTabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 38,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: active ? FriendexColors.pixelInk : FriendexColors.card,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: FriendexColors.pixelInk,
                width: active ? 2 : 1.5,
              ),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FriendexText.badge(
                color: active
                    ? FriendexColors.textInverse
                    : FriendexColors.pixelInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonalPlanCard extends StatelessWidget {
  const _PersonalPlanCard({
    required this.plan,
    required this.onAddToCalendar,
    required this.onRemindMe,
    required this.onToggleDone,
    required this.onDelete,
  });

  final PersonalPlan plan;
  final VoidCallback onAddToCalendar;
  final VoidCallback onRemindMe;
  final VoidCallback onToggleDone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PixelWoodFrame(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const InlineIconTile(
                spec: PixelSprites.scroll,
                tileSize: 36,
                iconSize: 16,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.title, style: FriendexText.bodyPrimary()),
                    const SizedBox(height: 4),
                    TypePill(
                      label: formatDateTimeShort(plan.dueDateTime),
                      backgroundColor: FriendexColors.accentCobalt,
                      textColor: FriendexColors.textInverse,
                    ),
                    if (plan.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(plan.notes, style: FriendexText.caption()),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: WoodPlankButton(
                  label: 'ADD TO CALENDAR',
                  tone: WoodTone.oak,
                  expand: true,
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  textStyle: FriendexText.badge(color: FriendexColors.pixelInk),
                  onPressed: onAddToCalendar,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: WoodPlankButton(
                  label: 'REMIND ME',
                  tone: WoodTone.gold,
                  expand: true,
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  textStyle: FriendexText.badge(color: FriendexColors.pixelInk),
                  onPressed: onRemindMe,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: WoodPlankButton(
                  label: 'DONE',
                  tone: WoodTone.emerald,
                  expand: true,
                  height: 36,
                  onPressed: onToggleDone,
                ),
              ),
              const SizedBox(width: 6),
              WoodPlankButton(
                label: 'DEL',
                tone: WoodTone.crimson,
                width: 56,
                height: 36,
                padding: EdgeInsets.zero,
                textStyle: FriendexText.badge(color: FriendexColors.textInverse),
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InputBox extends StatelessWidget {
  const _InputBox({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.autofocus = false,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final bool autofocus;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: FriendexText.badge(color: FriendexColors.textSecondary)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: FriendexColors.screenBg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            autofocus: autofocus,
            keyboardType: keyboardType,
            style: FriendexText.bodySecondary(),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: FriendexText.bodySecondary(
                color: FriendexColors.textMuted,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}
