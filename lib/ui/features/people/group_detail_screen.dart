import 'package:flutter/material.dart';

import '../../../domain/models/friend_group.dart';
import '../../../domain/models/moment.dart';
import '../../../domain/models/person.dart';
import '../../core/state/friendex_store.dart';
import '../../core/theme/friendex_theme.dart';
import '../../core/widgets/bottom_nav_dock.dart';
import '../../core/widgets/photo_viewer_dialog.dart';
import '../../core/widgets/pixel_art.dart';
import '../../core/widgets/pixel_avatar.dart';
import '../../core/widgets/pixel_wood_frame.dart';
import '../../core/widgets/plan_dialogs.dart';
import '../../core/widgets/pokedex_header.dart';
import '../../core/widgets/sky_scaffold.dart';
import '../../core/widgets/type_pill.dart';
import '../../core/widgets/wood_plank_button.dart';
import '../../core/widgets/wood_signboard.dart';

/// Detail view for a Friend Circle (Group): shows members, group plans (with
/// delete & .ICS), and group memories, plus direct CTAs to add a group moment
/// or group plan.
class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({
    super.key,
    required this.groupId,
    required this.onOpenPerson,
    required this.onLogMomentForGroup,
    required this.onSwitchTab,
  });

  final String groupId;
  final ValueChanged<String> onOpenPerson;
  final ValueChanged<String> onLogMomentForGroup;
  final ValueChanged<FriendexTab> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final group = store.groupById(groupId);

    if (group == null) {
      return SkyScaffold(
        header: PokedexHeader.modal(
          title: 'CIRCLE OF FRIENDS',
          subtitle: 'Group removed',
          onBackPressed: () => Navigator.of(context).pop(),
        ),
        body: Center(
          child: PixelWoodFrame(
            child: Text('Group not found.', style: FriendexText.bodyPrimary()),
          ),
        ),
      );
    }

    final members = <Person>[];
    for (final pid in group.memberIds) {
      final p = store.personById(pid);
      if (p != null) members.add(p);
    }
    final groupPlans = store.plansForGroup(group.id);
    final groupMoments = store.momentsForGroup(group.id);
    final bannerColor = groupToneColor(group.toneKey);

    return SkyScaffold(
      header: PokedexHeader.modal(
        title: group.name.toUpperCase(),
        subtitle: '${members.length} MEMBERS  •  CIRCLE OF FRIENDS',
        onBackPressed: () => Navigator.of(context).pop(),
        rightActionLabel: 'EDIT',
        onRightActionPressed: () =>
            showCreateOrEditGroupModal(context, existing: group),
      ),
      bottomBar: BottomNavDock(
        activeTab: FriendexTab.people,
        onTabSelected: (tab) {
          Navigator.of(context).pop();
          onSwitchTab(tab);
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // 1. Friend Circle Overview Card
          PixelWoodFrame(
            padding: EdgeInsets.zero,
            clipCavity: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: bannerColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'CIRCLE OF FRIENDS',
                        style: FriendexText.badge(
                          color: FriendexColors.textInverse,
                        ),
                      ),
                      Text(
                        '${members.length} MEMBERS',
                        style: FriendexText.badge(
                          color: FriendexColors.textInverse,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 2, color: FriendexColors.pixelInk),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name.toUpperCase(),
                        style: FriendexText.headingScreen(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${groupMoments.length} moments logged  •  ${groupPlans.where((p) => !p.isDone).length} active plans',
                        style: FriendexText.caption(),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'MEMBERS IN THIS CIRCLE',
                        style: FriendexText.badge(
                          color: FriendexColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (members.isEmpty)
                        Text(
                          'No members selected yet. Tap EDIT to add people from your Friendex.',
                          style: FriendexText.bodySecondary(
                            color: FriendexColors.textSecondary,
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final m in members)
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => onOpenPerson(m.id),
                                  child: Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      6,
                                      5,
                                      10,
                                      5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: FriendexColors.cardWarm,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: FriendexColors.pixelInk,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        PixelAvatar(person: m, size: 28),
                                        const SizedBox(width: 6),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              m.name.toUpperCase(),
                                              style: FriendexText.badge(),
                                            ),
                                            Text(
                                              m.formattedDexNumber,
                                              style: FriendexText.badge(
                                                color: FriendexColors
                                                    .textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Primary Group Actions (+ LOG MOMENT & + ADD PLAN)
          Row(
            children: [
              Expanded(
                child: WoodPlankButton(
                  label: '+ LOG MOMENT',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 46,
                  onPressed: () => onLogMomentForGroup(group.id),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: WoodPlankButton(
                  label: '+ ADD PLAN',
                  tone: WoodTone.gold,
                  expand: true,
                  height: 46,
                  onPressed: () => showAddPlanModal(context, group: group),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 3. Group Plans
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const WoodSignboard(title: 'GROUP PLANS'),
              SkyPill(label: '${groupPlans.length} TOTAL'),
            ],
          ),
          const SizedBox(height: 10),
          if (groupPlans.isEmpty)
            PixelWoodFrame(
              child: Text(
                'No plans set for ${group.name} yet. Tap + ADD PLAN to schedule a hangout or reminder.',
                style: FriendexText.bodySecondary(
                  color: FriendexColors.textSecondary,
                ),
              ),
            )
          else
            for (final plan in groupPlans) ...[
              _GroupPlanCard(
                plan: plan,
                onToggleDone: () => store.togglePlanDone(plan.id),
                onExportIcs: () {
                  final eventDt = DateTime(
                    plan.dueDate.year,
                    plan.dueDate.month,
                    plan.dueDate.day,
                    9,
                    0,
                  );
                  showCustomCalendarReminderModal(
                    context,
                    uid: 'friendex-plan-${plan.id}',
                    title: '${plan.title} (${group.name})',
                    description: 'Group plan created in Friendex.',
                    initialEventDateTime: eventDt,
                    initialReminderDateTime:
                        eventDt.subtract(const Duration(days: 1)),
                  );
                },
                onDelete: () => confirmDeletePlan(
                  context,
                  plan: plan,
                  onConfirm: () => store.deletePlan(plan.id),
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 14),

          // 4. Group Memories
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const WoodSignboard(title: 'GROUP MEMORIES'),
              SkyPill(label: '${groupMoments.length} LOGS'),
            ],
          ),
          const SizedBox(height: 10),
          if (groupMoments.isEmpty)
            PixelWoodFrame(
              child: Text(
                'No moments logged specifically for ${group.name} yet. Tap + LOG MOMENT to capture a catch-up.',
                style: FriendexText.bodySecondary(
                  color: FriendexColors.textSecondary,
                ),
              ),
            )
          else
            for (final m in groupMoments) ...[
              _GroupMomentCard(
                moment: m,
                onOpenPerson: onOpenPerson,
              ),
              const SizedBox(height: 10),
            ],

          const SizedBox(height: 16),
          WoodPlankButton(
            label: 'DELETE GROUP',
            tone: WoodTone.oak,
            expand: true,
            height: 44,
            onPressed: () => _confirmDeleteGroup(context, store, group),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteGroup(
    BuildContext context,
    FriendexStore store,
    FriendGroup group,
  ) async {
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
                Text('DELETE CIRCLE?', style: FriendexText.headingCard()),
                const SizedBox(height: 8),
                Text(
                  'Delete "${group.name}"? People and saved memories stay in your Friendex; group-only plans will be removed.',
                  style: FriendexText.bodySecondary(
                    color: FriendexColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: WoodPlankButton(
                        label: 'CANCEL',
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
                        onPressed: () async {
                          Navigator.of(ctx).pop();
                          await store.deleteGroup(group.id);
                          if (context.mounted) Navigator.of(context).pop();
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
}

class _GroupPlanCard extends StatelessWidget {
  const _GroupPlanCard({
    required this.plan,
    required this.onToggleDone,
    required this.onExportIcs,
    required this.onDelete,
  });

  final FollowUpReminder plan;
  final VoidCallback onToggleDone;
  final VoidCallback onExportIcs;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final diff = plan.daysFrom();
    final tag = plan.isDone
        ? 'DONE'
        : (diff < 0
            ? 'OVERDUE'
            : (diff == 0
                ? 'TODAY'
                : (diff == 1 ? 'TOMORROW' : shortPlanDate(plan.dueDate))));

    return PixelWoodFrame(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onToggleDone,
                child: InlineIconTile(
                  spec: plan.isDone
                      ? PixelSprites.checkGreen
                      : PixelSprites.scroll,
                  tileSize: 36,
                  iconSize: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: FriendexText.bodyPrimary(
                        color: plan.isDone
                            ? FriendexColors.textMuted
                            : FriendexColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TypePill(
                          label: tag,
                          backgroundColor: plan.isDone
                              ? FriendexColors.accentEmerald
                              : FriendexColors.accentCobalt,
                          textColor: FriendexColors.textInverse,
                        ),
                        Text(
                          shortPlanDate(plan.dueDate),
                          style: FriendexText.caption(),
                        ),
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
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: FriendexText.badge(color: FriendexColors.pixelInk),
                  semanticLabel: 'Save plan to calendar',
                  onPressed: onExportIcs,
                ),
              ),
              const SizedBox(width: 6),
              WoodPlankButton(
                label: plan.isDone ? 'UNDO' : 'DONE',
                tone: plan.isDone ? WoodTone.oak : WoodTone.emerald,
                width: 58,
                height: 38,
                padding: EdgeInsets.zero,
                textStyle: FriendexText.badge(
                  color: plan.isDone
                      ? FriendexColors.pixelInk
                      : FriendexColors.textInverse,
                ),
                onPressed: onToggleDone,
              ),
              const SizedBox(width: 6),
              WoodPlankButton(
                label: 'DEL',
                tone: WoodTone.crimson,
                width: 48,
                height: 38,
                padding: EdgeInsets.zero,
                textStyle: FriendexText.badge(color: FriendexColors.textInverse),
                semanticLabel: 'Delete plan',
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GroupMomentCard extends StatelessWidget {
  const _GroupMomentCard({
    required this.moment,
    required this.onOpenPerson,
  });

  final Moment moment;
  final ValueChanged<String> onOpenPerson;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final hasPhoto =
        moment.photoIds.isNotEmpty || moment.samplePhotoKey != null;

    return PixelWoodFrame(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasPhoto) ...[
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => showMomentPhotoViewer(
                  context,
                  photoIds: moment.photoIds,
                  sampleKey: moment.samplePhotoKey,
                  caption: moment.note,
                  subtitle: shortPlanDate(moment.timestamp),
                ),
                child: MomentPhotoThumb(
                  photoId:
                      moment.photoIds.isNotEmpty ? moment.photoIds.first : null,
                  sampleKey: moment.samplePhotoKey,
                  width: 56,
                  height: 56,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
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
                      label: moment.isInPerson ? 'MET' : 'NOTE',
                      backgroundColor: moment.isInPerson
                          ? FriendexColors.accentEmerald
                          : FriendexColors.accentGold,
                      textColor: moment.isInPerson
                          ? FriendexColors.textInverse
                          : FriendexColors.pixelInk,
                    ),
                    Text(
                      shortPlanDate(moment.timestamp),
                      style: FriendexText.caption(),
                    ),
                    if (moment.location.isNotEmpty)
                      Text(
                        '• ${moment.location}',
                        style: FriendexText.caption(),
                      ),
                  ],
                ),
                if (moment.note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(moment.note, style: FriendexText.bodySecondary()),
                ],
                if (moment.personIds.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final pid in moment.personIds)
                        if (store.personById(pid) != null)
                          GestureDetector(
                            onTap: () => onOpenPerson(pid),
                            child: TypePill(
                              label: store
                                  .personById(pid)!
                                  .name
                                  .split(' ')
                                  .first
                                  .toUpperCase(),
                              backgroundColor: FriendexColors.cardWarm,
                              textColor: FriendexColors.pixelInk,
                            ),
                          ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Modal to create a new Friend Circle or edit an existing one by selecting
/// people from Friendex and naming the group.
Future<FriendGroup?> showCreateOrEditGroupModal(
  BuildContext context, {
  FriendGroup? existing,
}) async {
  final store = FriendexScope.of(context);
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final selectedIds = <String>{...?existing?.memberIds};
  String toneKey = existing?.toneKey ?? 'emerald';
  const tones = [
    ('emerald', 'GREEN'),
    ('cobalt', 'BLUE'),
    ('amber', 'GOLD'),
    ('crimson', 'RED'),
    ('plum', 'PLUM'),
  ];

  FriendGroup? created;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 620),
          child: PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      existing == null
                          ? 'NEW CIRCLE OF FRIENDS'
                          : 'EDIT CIRCLE OF FRIENDS',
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
                const SizedBox(height: 12),
                Text(
                  'GROUP NAME',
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
                    controller: nameCtrl,
                    autofocus: existing == null,
                    style: FriendexText.bodySecondary(),
                    decoration: InputDecoration(
                      hintText: 'e.g. College Barkada, Coffee Crew, Family',
                      hintStyle: FriendexText.bodySecondary(
                        color: FriendexColors.textMuted,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'CIRCLE BADGE COLOR',
                  style: FriendexText.badge(color: FriendexColors.textSecondary),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in tones)
                      GestureDetector(
                        onTap: () => setModalState(() => toneKey = t.$1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: toneKey == t.$1
                                ? groupToneColor(t.$1)
                                : FriendexColors.cardWarm,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: FriendexColors.pixelInk,
                              width: toneKey == t.$1 ? 2 : 1.5,
                            ),
                          ),
                          child: Text(
                            t.$2,
                            style: FriendexText.badge(
                              color: toneKey == t.$1
                                  ? FriendexColors.textInverse
                                  : FriendexColors.pixelInk,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SELECT PEOPLE FROM FRIENDEX',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${selectedIds.length} SELECTED',
                      style: FriendexText.badge(
                        color: FriendexColors.textEmerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Flexible(
                  child: store.people.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: FriendexColors.cardWarm,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: FriendexColors.pixelInk,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            'Your Friendex has no people yet. Add people first, then group them into circles!',
                            style: FriendexText.bodySecondary(
                              color: FriendexColors.textSecondary,
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: store.people.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 6),
                          itemBuilder: (_, index) {
                            final person = store.people[index];
                            final picked = selectedIds.contains(person.id);
                            return GestureDetector(
                              onTap: () {
                                setModalState(() {
                                  if (picked) {
                                    selectedIds.remove(person.id);
                                  } else {
                                    selectedIds.add(person.id);
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: picked
                                      ? FriendexColors.mintTint
                                      : FriendexColors.screenBg,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: FriendexColors.pixelInk,
                                    width: picked ? 2 : 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    PixelAvatar(person: person, size: 32),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            person.name,
                                            style: FriendexText.bodyPrimary(),
                                          ),
                                          Text(
                                            person.formattedDexNumber,
                                            style: FriendexText.badge(
                                              color: FriendexColors
                                                  .textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 24,
                                      height: 24,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: picked
                                            ? FriendexColors.accentEmerald
                                            : FriendexColors.cardWarm,
                                        borderRadius: BorderRadius.circular(3),
                                        border: Border.all(
                                          color: FriendexColors.pixelInk,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: picked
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
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 14),
                WoodPlankButton(
                  label: existing == null ? 'CREATE CIRCLE' : 'SAVE CIRCLE',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 46,
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    if (existing == null) {
                      created = await store.createGroup(
                        name: nameCtrl.text,
                        memberIds: selectedIds.toList(),
                        toneKey: toneKey,
                      );
                    } else {
                      final updated = existing.copyWith(
                        name: nameCtrl.text,
                        memberIds: selectedIds.toList(),
                        toneKey: toneKey,
                      );
                      await store.updateGroup(updated);
                      created = updated;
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
  );

  nameCtrl.dispose();
  return created;
}
