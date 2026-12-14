import 'package:flutter/material.dart';

import '../../../domain/models/moment.dart';
import '../../core/state/friendex_store.dart';
import '../../core/theme/friendex_theme.dart';
import '../../core/widgets/pixel_avatar.dart';
import '../../core/widgets/pixel_wood_frame.dart';
import '../../core/widgets/pixel_art.dart';
import '../../core/widgets/plan_dialogs.dart';
import '../../core/widgets/type_pill.dart';
import '../../core/widgets/wood_plank_button.dart';
import '../../core/widgets/wood_signboard.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({
    super.key,
    required this.onOpenPerson,
    required this.onOpenGroup,
    required this.onOpenMonthRecap,
    required this.onOpenQuickCapture,
  });

  final ValueChanged<String> onOpenPerson;
  final ValueChanged<String> onOpenGroup;
  final VoidCallback onOpenMonthRecap;
  final VoidCallback onOpenQuickCapture;

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  late DateTime _weekStart;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Start week on Monday
    _weekStart = today.subtract(Duration(days: today.weekday - 1));
  }

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final days = List.generate(7, (i) => _weekStart.add(Duration(days: i)));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Map moments per calendar day for square activity pixels
    final momentsByDay = <DateTime, List<Moment>>{};
    for (final m in store.moments) {
      momentsByDay.putIfAbsent(m.calendarDay, () => []).add(m);
    }

    int weekLogCount = 0;
    for (final d in days) {
      weekLogCount += (momentsByDay[d]?.length ?? 0);
    }

    final visibleMoments = _selectedDay == null
        ? store.moments
        : (momentsByDay[_selectedDay!] ?? const <Moment>[]);

    final birthdays = store.upcomingBirthdays(withinDays: 14);
    final plans = store.pendingPlans;

    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    final headerDate = days[3];
    final weekNumber =
        ((headerDate.difference(DateTime(headerDate.year, 1, 1)).inDays) ~/ 7) +
            1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // 1. Interactive 7-Day Week Strip Card
        PixelWoodFrame(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  WoodPlankButton(
                    label: '<',
                    width: 36,
                    height: 36,
                    padding: EdgeInsets.zero,
                    onPressed: () => setState(() {
                      _weekStart = _weekStart.subtract(const Duration(days: 7));
                      _selectedDay = null;
                    }),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '${months[headerDate.month - 1]} ${headerDate.year}',
                          style: FriendexText.headingCard(),
                        ),
                        Text(
                          'WEEK $weekNumber  •  $weekLogCount LOGS',
                          style: FriendexText.badge(
                            color: FriendexColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  WoodPlankButton(
                    label: '>',
                    width: 36,
                    height: 36,
                    padding: EdgeInsets.zero,
                    onPressed: () => setState(() {
                      _weekStart = _weekStart.add(const Duration(days: 7));
                      _selectedDay = null;
                    }),
                  ),
                  const SizedBox(width: 8),
                  WoodPlankButton(
                    label: 'RECAP',
                    tone: WoodTone.gold,
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    onPressed: widget.onOpenMonthRecap,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (int i = 0; i < 7; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: _WeekDayCell(
                        day: days[i],
                        isToday: days[i] == today,
                        isSelected: _selectedDay == days[i],
                        moments: momentsByDay[days[i]] ?? const [],
                        onTap: () => setState(() {
                          _selectedDay =
                              _selectedDay == days[i] ? null : days[i];
                        }),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 2. Upcoming Plans & Birthdays
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            WoodSignboard(title: 'UPCOMING PLANS'),
            SkyPill(label: 'NEXT 14 DAYS'),
          ],
        ),
        const SizedBox(height: 10),
        if (plans.isEmpty && birthdays.isEmpty) ...[
          PixelWoodFrame(
            child: Text(
              'No birthdays or plans in the next 14 days. Add a birthday or plan on a person, group, or moment.',
              style: FriendexText.bodySecondary(
                color: FriendexColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        for (final plan in plans.take(4)) ...[
          Builder(
            builder: (_) {
              final planGroup = store.groupById(plan.groupId);
              final planPerson = store.personById(plan.personId);
              return PixelWoodFrame(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => store.togglePlanDone(plan.id),
                      child: const InlineIconTile(
                        spec: PixelSprites.scroll,
                        tileSize: 36,
                        iconSize: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (planGroup != null) {
                            widget.onOpenGroup(planGroup.id);
                          } else if (planPerson != null) {
                            widget.onOpenPerson(planPerson.id);
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(plan.title, style: FriendexText.bodyPrimary()),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                TypePill(
                                  label: _shortDate(plan.dueDate),
                                  backgroundColor: FriendexColors.accentCobalt,
                                  textColor: FriendexColors.textInverse,
                                ),
                                if (planGroup != null)
                                  TypePill(
                                    label: planGroup.name,
                                    backgroundColor:
                                        groupToneColor(planGroup.toneKey),
                                    textColor: FriendexColors.textInverse,
                                  )
                                else
                                  Text(
                                    planPerson != null
                                        ? planPerson.name
                                        : 'Plan',
                                    style: FriendexText.caption(),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    WoodPlankButton(
                      label: '.ICS',
                      width: 42,
                      height: 42,
                      padding: EdgeInsets.zero,
                      textStyle:
                          FriendexText.badge(color: FriendexColors.pixelInk),
                      onPressed: () => store.exportPlanIcs(plan),
                    ),
                    const SizedBox(width: 6),
                    WoodPlankButton(
                      label: 'DEL',
                      tone: WoodTone.crimson,
                      width: 42,
                      height: 42,
                      padding: EdgeInsets.zero,
                      textStyle:
                          FriendexText.badge(color: FriendexColors.textInverse),
                      semanticLabel: 'Delete plan',
                      onPressed: () => confirmDeletePlan(
                        context,
                        plan: plan,
                        onConfirm: () => store.deletePlan(plan.id),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
        for (final b in birthdays.take(2)) ...[
          PixelWoodFrame(
            padding: const EdgeInsets.all(10),
            child: Row(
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
                      Text("${b.name}'s Birthday",
                          style: FriendexText.bodyPrimary()),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          TypePill(
                            label: b.birthday != null
                                ? _shortDate(b.birthday!)
                                : 'SOON',
                            backgroundColor: FriendexColors.accentCrimson,
                            textColor: FriendexColors.textInverse,
                          ),
                          Text(
                            b.favoriteCake.isNotEmpty
                                ? b.favoriteCake
                                : 'Birthday',
                            style: FriendexText.caption(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                WoodPlankButton(
                  label: '.ICS',
                  width: 44,
                  height: 44,
                  padding: EdgeInsets.zero,
                  textStyle: FriendexText.badge(color: FriendexColors.pixelInk),
                  onPressed: () => store.exportBirthdayIcs(b),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),

        // 3. Living Spine Catch-Ups
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'LIVING SPINE'),
            if (_selectedDay != null)
              SkyPill(
                label: 'SHOW ALL',
                onTap: () => setState(() => _selectedDay = null),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (store.moments.isEmpty)
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const InlineIconTile(
                      spec: PixelSprites.scroll,
                      tileSize: 38,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'YOUR TIMELINE IS READY',
                            style: FriendexText.sectionTag(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Every catch-up, photo, and note you log will build your living spine right here.',
                            style: FriendexText.bodySecondary(
                              color: FriendexColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                WoodPlankButton(
                  label: '+ SAVE YOUR FIRST MOMENT',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 44,
                  onPressed: widget.onOpenQuickCapture,
                ),
              ],
            ),
          )
        else if (visibleMoments.isEmpty)
          PixelWoodFrame(
            child: Text(
              'No catch-ups logged on this day. Tap + to save a moment.',
              style: FriendexText.bodySecondary(
                color: FriendexColors.textSecondary,
              ),
            ),
          )
        else
          for (int i = 0; i < visibleMoments.length; i++)
            _LivingSpineRow(
              moment: visibleMoments[i],
              isLast: i == visibleMoments.length - 1,
              onOpenPerson: widget.onOpenPerson,
              onOpenGroup: widget.onOpenGroup,
            ),

        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: WoodPlankButton(
            label: '+',
            tone: WoodTone.crimson,
            width: 48,
            height: 48,
            padding: EdgeInsets.zero,
            textStyle: FriendexText.headingScreen(
              color: FriendexColors.textInverse,
            ),
            semanticLabel: 'Save a Moment',
            onPressed: widget.onOpenQuickCapture,
          ),
        ),
      ],
    );
  }

  String _shortDate(DateTime d) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    return '${days[d.weekday - 1]} ${months[d.month - 1]} ${d.day}';
  }
}

class _WeekDayCell extends StatelessWidget {
  const _WeekDayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.moments,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final List<Moment> moments;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final active = isSelected || (isToday && !isSelected);
    final bg = isSelected
        ? FriendexColors.pixelInk
        : (isToday ? FriendexColors.accentCrimson : FriendexColors.cardWarm);
    final fg = active ? FriendexColors.textInverse : FriendexColors.pixelInk;

    final dotColors = moments
        .take(2)
        .map((m) => m.isInPerson
            ? FriendexColors.accentEmerald
            : FriendexColors.accentAmber)
        .toList();

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: FriendexColors.pixelInk,
              width: active ? 2 : 1.5,
            ),
          ),
          child: Column(
            children: [
              Text(
                letters[day.weekday - 1],
                style: FriendexText.badge(
                  color: active ? fg : FriendexColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text('${day.day}', style: FriendexText.headingCard(color: fg)),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < 2; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Container(
                      width: 5,
                      height: 5,
                      color: i < dotColors.length
                          ? (active ? FriendexColors.card : dotColors[i])
                          : FriendexColors.pixelInk.withValues(alpha: 0.14),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LivingSpineRow extends StatelessWidget {
  const _LivingSpineRow({
    required this.moment,
    required this.isLast,
    required this.onOpenPerson,
    required this.onOpenGroup,
  });

  final Moment moment;
  final bool isLast;
  final ValueChanged<String> onOpenPerson;
  final ValueChanged<String> onOpenGroup;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final group = store.groupById(moment.groupId);
    final nodeColor = moment.isInPerson
        ? FriendexColors.accentEmerald
        : FriendexColors.accentGold;
    final hasThumb =
        moment.photoIds.isNotEmpty || moment.samplePhotoKey != null;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left living spine rail with crisp SQUARE pixel node (zero circles!)
          SizedBox(
            width: 16,
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: nodeColor,
                    borderRadius: BorderRadius.circular(2),
                    border:
                        Border.all(color: FriendexColors.pixelInk, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 3,
                      color: FriendexColors.pixelInk,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkyPill(label: _spineDate(moment.timestamp)),
                  const SizedBox(height: 6),
                  PixelWoodFrame(
                    cavityColor: moment.isInPerson
                        ? FriendexColors.cavity
                        : FriendexColors.cardWarm,
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasThumb) ...[
                          MomentPhotoThumb(
                            photoId: moment.photoIds.isNotEmpty
                                ? moment.photoIds.first
                                : null,
                            sampleKey: moment.samplePhotoKey,
                            width: 58,
                            height: 58,
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 5,
                                runSpacing: 4,
                                children: [
                                  if (group != null)
                                    GestureDetector(
                                      onTap: () => onOpenGroup(group.id),
                                      child: TypePill(
                                        label: group.name,
                                        backgroundColor:
                                            groupToneColor(group.toneKey),
                                        textColor: FriendexColors.textInverse,
                                      ),
                                    ),
                                  for (final pid in moment.personIds)
                                    GestureDetector(
                                      onTap: () => onOpenPerson(pid),
                                      child: TypePill(
                                        label: store
                                                .personById(pid)
                                                ?.name
                                                .split(' ')
                                                .first ??
                                            'FRIEND',
                                        backgroundColor:
                                            FriendexColors.cardWarm,
                                        textColor: FriendexColors.pixelInk,
                                      ),
                                    ),
                                  TypePill(
                                    label: moment.isInPerson
                                        ? 'MET'
                                        : 'NOTE ONLY',
                                    backgroundColor: nodeColor,
                                    textColor: moment.isInPerson
                                        ? FriendexColors.textInverse
                                        : FriendexColors.pixelInk,
                                  ),
                                ],
                              ),
                              if (moment.note.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  moment.note,
                                  style: FriendexText.bodySecondary(),
                                ),
                              ],
                              if (moment.location.isNotEmpty ||
                                  moment.photoIds.length > 1) ...[
                                const SizedBox(height: 5),
                                Text(
                                  [
                                    if (moment.location.isNotEmpty)
                                      '@ ${moment.location}',
                                    if (moment.photoIds.length > 1)
                                      '+${moment.photoIds.length - 1} photos',
                                  ].join('  •  '),
                                  style: FriendexText.caption(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _spineDate(DateTime dt) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(d).inDays;
    final prefix = diff == 0
        ? 'TODAY'
        : (diff == 1 ? 'YESTERDAY' : days[dt.weekday - 1]);
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$prefix  •  ${months[dt.month - 1]} ${dt.day}  •  $h:$m $ampm';
  }
}
