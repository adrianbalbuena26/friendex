import 'package:flutter/material.dart';

import '../../../domain/models/friend_group.dart';
import '../../../domain/models/moment.dart';
import '../../../domain/models/person.dart';
import '../../core/state/friendex_store.dart';
import '../../core/theme/friendex_theme.dart';
import '../../core/widgets/photo_viewer_dialog.dart';
import '../../core/widgets/pixel_art.dart';
import '../../core/widgets/pixel_avatar.dart';
import '../../core/widgets/pixel_wood_frame.dart';
import '../../core/widgets/plan_dialogs.dart';
import '../../core/widgets/type_pill.dart';
import '../../core/widgets/wood_plank_button.dart';
import '../../core/widgets/wood_signboard.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenPerson,
    required this.onOpenGroup,
    required this.onOpenPeopleTab,
    required this.onOpenTimelineTab,
    required this.onOpenMonthRecap,
    required this.onOpenQuickCapture,
  });

  final ValueChanged<String> onOpenPerson;
  final ValueChanged<String> onOpenGroup;
  final VoidCallback onOpenPeopleTab;
  final VoidCallback onOpenTimelineTab;
  final VoidCallback onOpenMonthRecap;
  final VoidCallback onOpenQuickCapture;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final now = DateTime.now();
    final recap = store.recapFor(now.year, now.month);
    final birthdays = store.upcomingBirthdays(withinDays: 45);
    final plans = store.pendingPlans;
    final favorites = store.favorites.take(3).toList();
    final recentMoments = store.moments.take(3).toList();
    final reminderCount = birthdays.length + plans.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // 1. Hero Greeting & Month Recap Cartridge Card
        PixelWoodFrame(
          padding: EdgeInsets.zero,
          clipCavity: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PixelTimeBanner(now: now),
              Container(height: 2, color: FriendexColors.pixelInk),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greetingFor(now),
                      style: FriendexText.headingScreen(),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      store.people.isEmpty
                          ? '0 people in your Dex  •  100% private on this device'
                          : '${store.friendsSeenThisWeek} friends seen this week  •  ${store.people.length} in your Dex',
                      style: FriendexText.bodySecondary(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 1.5, color: FriendexColors.pixelInk),
              Container(
                color: FriendexColors.cardWarm,
                padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${recap.monthShort} RECAP CARTRIDGE',
                            style: FriendexText.sectionTag(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${recap.photoCount} photos • ${recap.totalMeetups} meetups • ${recap.bestStreakDays}d streak',
                            style: FriendexText.caption(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    WoodPlankButton(
                      label: 'OPEN >',
                      tone: WoodTone.gold,
                      height: 44,
                      onPressed: onOpenMonthRecap,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 2. Birthdays & Plans
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'BIRTHDAYS & PLANS'),
            SkyPill(label: '$reminderCount UPCOMING'),
          ],
        ),
        const SizedBox(height: 10),
        if (reminderCount == 0)
          PixelWoodFrame(
            child: Text(
              'No upcoming birthdays or plans yet. Tap + to log a moment or add a birthday or plan on any person or group.',
              style: FriendexText.bodySecondary(
                color: FriendexColors.textSecondary,
              ),
            ),
          )
        else ...[
          for (final person in birthdays.take(3)) ...[
            _BirthdayReminderCard(
              person: person,
              onTapPerson: () => onOpenPerson(person.id),
              onExportIcs: () {
                final bday = person.birthday;
                if (bday == null) return;
                final year = person.nextBirthdayYear() ?? DateTime.now().year;
                final eventDt = DateTime(year, bday.month, bday.day, 9, 0);
                showCustomCalendarReminderModal(
                  context,
                  uid: 'friendex-bday-${person.id}',
                  title: "${person.name}'s Birthday",
                  description: person.favoriteCake.isNotEmpty
                      ? 'Favorite cake: ${person.favoriteCake}'
                      : 'Remembered via Friendex',
                  initialEventDateTime: eventDt,
                  initialReminderDateTime:
                      eventDt.subtract(const Duration(days: 1)),
                  repeatYearly: true,
                );
              },
              onMarkDone: () => store.markBirthdayDone(person.id),
            ),
            const SizedBox(height: 10),
          ],
          for (final plan in plans.take(3)) ...[
            _PlanReminderCard(
              plan: plan,
              person: store.personById(plan.personId),
              group: store.groupById(plan.groupId),
              onTapTarget: () {
                if (plan.groupId != null) {
                  onOpenGroup(plan.groupId!);
                } else if (plan.personId != null) {
                  onOpenPerson(plan.personId!);
                }
              },
              onToggleDone: () => store.togglePlanDone(plan.id),
              onExportIcs: () {
                final group = store.groupById(plan.groupId);
                final person = store.personById(plan.personId);
                final who = group != null
                    ? ' (${group.name})'
                    : (person != null ? ' (${person.name})' : '');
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
                  title: '${plan.title}$who',
                  description: 'Plan created in Friendex (100% local).',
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
        ],
        const SizedBox(height: 10),

        // 3. Favorites 3-up Pokédex Mini Cards
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'FAVORITES'),
            SkyPill(label: 'VIEW DEX >', onTap: onOpenPeopleTab),
          ],
        ),
        const SizedBox(height: 10),
        if (favorites.isEmpty)
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const InlineIconTile(
                      spec: PixelSprites.navPeople,
                      tileSize: 38,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.people.isEmpty
                                ? 'YOUR DEX IS EMPTY'
                                : 'NO FAVORITES PINNED YET',
                            style: FriendexText.sectionTag(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            store.people.isEmpty
                                ? 'Add your first friend or family member to start their RPG card.'
                                : 'Star anyone in People to pin your top 3 favorites here.',
                            style: FriendexText.bodySecondary(
                              color: FriendexColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (store.people.isEmpty) ...[
                  const SizedBox(height: 12),
                  WoodPlankButton(
                    label: '+ ADD YOUR FIRST PERSON',
                    tone: WoodTone.emerald,
                    expand: true,
                    height: 44,
                    onPressed: onOpenPeopleTab,
                  ),
                ],
              ],
            ),
          )
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < favorites.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _FavoriteTile(
                    person: favorites[i],
                    meetups: store.meetupCount(favorites[i].id),
                    streak: store.currentStreak(favorites[i].id),
                    onTap: () => onOpenPerson(favorites[i].id),
                  ),
                ),
              ],
            ],
          ),
        const SizedBox(height: 20),

        // 4. Recent Memories
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'RECENT MEMORIES'),
            SkyPill(label: 'TIMELINE >', onTap: onOpenTimelineTab),
          ],
        ),
        const SizedBox(height: 10),
        if (recentMoments.isEmpty) ...[
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const InlineIconTile(
                      spec: PixelSprites.camera,
                      tileSize: 38,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NO MEMORIES SAVED YET',
                            style: FriendexText.sectionTag(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Jot down who you saw and what mattered in seconds — saved privately on your phone.',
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
                  onPressed: onOpenQuickCapture,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ] else
          for (int i = 0; i < recentMoments.length; i++) ...[
            _HomeMemoryCard(
              moment: recentMoments[i],
              warmTone: i.isOdd,
              onOpenPerson: onOpenPerson,
              onOpenGroup: onOpenGroup,
            ),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 6),

        // 5. Quiet Privacy Status Pill + Floating + Save Moment Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: SkyPill(
                label: store.quietStatus,
                backgroundColor: FriendexColors.card,
              ),
            ),
            const SizedBox(width: 12),
            WoodPlankButton(
              label: '+',
              tone: WoodTone.crimson,
              width: 48,
              height: 48,
              padding: EdgeInsets.zero,
              textStyle: FriendexText.headingScreen(
                color: FriendexColors.textInverse,
              ),
              semanticLabel: 'Save a Moment',
              onPressed: onOpenQuickCapture,
            ),
          ],
        ),
      ],
    );
  }

  String _greetingFor(DateTime now) {
    if (now.hour < 12) return 'GOOD MORNING';
    if (now.hour < 17) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }
}

class _PixelTimeBanner extends StatelessWidget {
  const _PixelTimeBanner({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    final period = now.hour < 12
        ? 'MORNING'
        : (now.hour < 17 ? 'AFTERNOON' : 'EVENING');
    final dateTag = '$period  •  ${months[now.month - 1]} ${now.day}';

    return SizedBox(
      height: 86,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _EveningCafeBannerPainter(isDaytime: now.hour >= 6 && now.hour < 17),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: SkyPill(label: dateTag),
          ),
        ],
      ),
    );
  }
}

class _EveningCafeBannerPainter extends CustomPainter {
  const _EveningCafeBannerPainter({required this.isDaytime});

  final bool isDaytime;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final paint = Paint()..isAntiAlias = false;

    final bands = isDaytime
        ? const [
            (0.0, 24.0, Color(0xFF4A8FD1)),
            (24.0, 20.0, Color(0xFF72B5E8)),
            (44.0, 14.0, Color(0xFFAAD8F4)),
            (58.0, 12.0, Color(0xFFF2D08A)),
            (70.0, 16.0, Color(0xFF4FA866)),
          ]
        : const [
            (0.0, 22.0, Color(0xFF26365C)),
            (22.0, 20.0, Color(0xFF3B4E7A)),
            (42.0, 16.0, Color(0xFF8C5E7A)),
            (58.0, 12.0, Color(0xFFD98A5F)),
            (70.0, 16.0, Color(0xFF3B6247)),
          ];

    for (final b in bands) {
      paint.color = b.$3;
      canvas.drawRect(Rect.fromLTWH(0, b.$1, w, b.$2), paint);
    }

    // Stars or sun/moon
    if (!isDaytime) {
      paint.color = const Color(0xFFFDF8EB);
      for (final pt in const [
        Offset(156, 10),
        Offset(198, 18),
        Offset(244, 12),
        Offset(278, 22),
      ]) {
        if (pt.dx < w - 20) {
          canvas.drawRect(Rect.fromLTWH(pt.dx, pt.dy, 4, 4), paint);
        }
      }
    }
    paint.color = isDaytime ? const Color(0xFFFCE09B) : const Color(0xFFF7E29C);
    canvas.drawRect(Rect.fromLTWH(w - 48, 10, 16, 16), paint);

    // Pixel café silhouette
    const cafeGrid = [
      '...RRRRRRRRRR...',
      '.RRRRRRRRRRRRRR.',
      'RRRRRRRRRRRRRRRR',
      '.BWWWWWWWWWWWWB.',
      '.BWYYYWBBWYYYWB.',
      '.BWYYYWBBWYYYWB.',
      '.BWWWWWWWWWWWWB.',
      '.BWWWWDDDDWWWWB.',
    ];
    const cafePal = {
      'R': Color(0xFFC83E37),
      'B': Color(0xFF3B170A),
      'W': Color(0xFFEFE1C1),
      'Y': Color(0xFFF2B749),
      'D': Color(0xFF633E2B),
    };
    _paintMiniGrid(canvas, cafeGrid, cafePal, 4, w - 134, 44);

    const treeGrid = [
      '..GGG..',
      '.GGgGG.',
      'GGGgGGG',
      '.GGGGG.',
      '..TTT..',
      '..TTT..',
    ];
    const treePal = {
      'G': Color(0xFF2E7341),
      'g': Color(0xFF4FA866),
      'T': Color(0xFF633E2B),
    };
    _paintMiniGrid(canvas, treeGrid, treePal, 4, 24, 50);
    _paintMiniGrid(canvas, treeGrid, treePal, 4, 62, 54);
    _paintMiniGrid(canvas, treeGrid, treePal, 4, w - 42, 52);
  }

  void _paintMiniGrid(
    Canvas canvas,
    List<String> grid,
    Map<String, Color> pal,
    double px,
    double ox,
    double oy,
  ) {
    final p = Paint()..isAntiAlias = false;
    for (int y = 0; y < grid.length; y++) {
      final row = grid[y];
      for (int x = 0; x < row.length; x++) {
        final col = pal[row[x]];
        if (col == null) continue;
        p.color = col;
        canvas.drawRect(Rect.fromLTWH(ox + x * px, oy + y * px, px, px), p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EveningCafeBannerPainter oldDelegate) =>
      oldDelegate.isDaytime != isDaytime;
}

class _BirthdayReminderCard extends StatelessWidget {
  const _BirthdayReminderCard({
    required this.person,
    required this.onTapPerson,
    required this.onExportIcs,
    required this.onMarkDone,
  });

  final Person person;
  final VoidCallback onTapPerson;
  final VoidCallback onExportIcs;
  final VoidCallback onMarkDone;

  @override
  Widget build(BuildContext context) {
    final days = person.daysUntilBirthday() ?? 0;
    final tag = days == 0
        ? 'TODAY'
        : (days == 1 ? 'TOMORROW' : 'IN $days DAYS');
    final cake = person.favoriteCake.isNotEmpty
        ? person.favoriteCake
        : 'Birthday coming up';

    return PixelWoodFrame(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onTapPerson,
                child: const InlineIconTile(
                  spec: PixelSprites.cake,
                  tileSize: 38,
                  iconSize: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTapPerson,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${person.name}'s Birthday",
                        style: FriendexText.bodyPrimary(),
                        maxLines: 1,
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
                            backgroundColor: FriendexColors.accentCrimson,
                            textColor: FriendexColors.textInverse,
                          ),
                          Text(cake, style: FriendexText.caption()),
                        ],
                      ),
                    ],
                  ),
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
                  semanticLabel:
                      'Save birthday to calendar with 5-day and 1-day alerts',
                  onPressed: onExportIcs,
                ),
              ),
              const SizedBox(width: 6),
              WoodPlankButton(
                label: 'DONE',
                tone: WoodTone.emerald,
                width: 64,
                height: 38,
                padding: EdgeInsets.zero,
                textStyle: FriendexText.badge(color: FriendexColors.textInverse),
                semanticLabel: 'Mark birthday done',
                onPressed: onMarkDone,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanReminderCard extends StatelessWidget {
  const _PlanReminderCard({
    required this.plan,
    required this.person,
    required this.group,
    required this.onTapTarget,
    required this.onToggleDone,
    required this.onExportIcs,
    required this.onDelete,
  });

  final FollowUpReminder plan;
  final Person? person;
  final FriendGroup? group;
  final VoidCallback onTapTarget;
  final VoidCallback onToggleDone;
  final VoidCallback onExportIcs;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final diff = plan.daysFrom();
    final tag = diff < 0
        ? 'OVERDUE'
        : (diff == 0
            ? 'TODAY'
            : (diff == 1 ? 'TOMORROW' : 'IN $diff DAYS'));

    return PixelWoodFrame(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onToggleDone,
                child: const InlineIconTile(
                  spec: PixelSprites.scroll,
                  tileSize: 38,
                  iconSize: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTapTarget,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.title,
                        style: FriendexText.bodyPrimary(),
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
                            backgroundColor: FriendexColors.accentCobalt,
                            textColor: FriendexColors.textInverse,
                          ),
                          if (group != null)
                            TypePill(
                              label: group!.name,
                              backgroundColor: groupToneColor(group!.toneKey),
                              textColor: FriendexColors.textInverse,
                            )
                          else
                            Text(
                              person != null ? person!.name : 'Plan',
                              style: FriendexText.caption(),
                            ),
                        ],
                      ),
                    ],
                  ),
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
                  semanticLabel:
                      'Save plan to calendar with 5-day and 1-day alerts',
                  onPressed: onExportIcs,
                ),
              ),
              const SizedBox(width: 6),
              WoodPlankButton(
                label: 'DONE',
                tone: WoodTone.emerald,
                width: 58,
                height: 38,
                padding: EdgeInsets.zero,
                textStyle: FriendexText.badge(color: FriendexColors.textInverse),
                semanticLabel: 'Mark plan done',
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

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
    required this.person,
    required this.meetups,
    required this.streak,
    required this.onTap,
  });

  final Person person;
  final int meetups;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final firstName = person.name.split(' ').first.toUpperCase();
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: PixelWoodFrame(
          borderBandWidth: 6,
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    person.formattedDexNumber,
                    style: FriendexText.badge(color: FriendexColors.textSecondary),
                  ),
                  if (streak > 0) StreakPill(days: streak),
                ],
              ),
              const SizedBox(height: 8),
              PixelAvatar(person: person, size: 62),
              const SizedBox(height: 8),
              Text(
                firstName,
                style: FriendexText.headingCard(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '$meetups MET',
                style: FriendexText.badge(color: FriendexColors.textEmerald),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeMemoryCard extends StatelessWidget {
  const _HomeMemoryCard({
    required this.moment,
    required this.warmTone,
    required this.onOpenPerson,
    required this.onOpenGroup,
  });

  final Moment moment;
  final bool warmTone;
  final ValueChanged<String> onOpenPerson;
  final ValueChanged<String> onOpenGroup;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final group = store.groupById(moment.groupId);
    final hasThumb =
        moment.photoIds.isNotEmpty || moment.samplePhotoKey != null;

    return PixelWoodFrame(
      cavityColor: warmTone ? FriendexColors.cardWarm : FriendexColors.cavity,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasThumb) ...[
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => showMomentPhotoViewer(
                  context,
                  photoIds: moment.photoIds,
                  sampleKey: moment.samplePhotoKey,
                  caption: moment.note,
                  subtitle: [
                    _relativeLabel(moment.timestamp),
                    if (moment.location.isNotEmpty) '@ ${moment.location}',
                  ].join('  •  '),
                ),
                child: MomentPhotoThumb(
                  photoId:
                      moment.photoIds.isNotEmpty ? moment.photoIds.first : null,
                  sampleKey: moment.samplePhotoKey,
                  width: 64,
                  height: 64,
                ),
              ),
            ),
            const SizedBox(width: 12),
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
                    if (group != null)
                      GestureDetector(
                        onTap: () => onOpenGroup(group.id),
                        child: TypePill(
                          label: group.name,
                          backgroundColor: groupToneColor(group.toneKey),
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
                          backgroundColor: FriendexColors.cardWarm,
                          textColor: FriendexColors.pixelInk,
                        ),
                      ),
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
                      _relativeLabel(moment.timestamp),
                      style: FriendexText.caption(),
                    ),
                  ],
                ),
                if (moment.note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(moment.note, style: FriendexText.bodySecondary()),
                ],
                if (moment.location.isNotEmpty || moment.photoIds.length > 1) ...[
                  const SizedBox(height: 5),
                  Text(
                    [
                      if (moment.location.isNotEmpty) '@ ${moment.location}',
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
    );
  }

  String _relativeLabel(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) {
      final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final m = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return 'TODAY • $h:$m $ampm';
    }
    if (diff == 1) return 'YESTERDAY';
    return '$diff DAYS AGO';
  }
}

/// Local ZIP Backup & Restore Modal (100% offline, zero cloud).
Future<void> showZipBackupModal(BuildContext context) async {
  final store = FriendexScope.of(context);
  await showDialog<void>(
    context: context,
    builder: (ctx) {
      String? feedback;
      bool busy = false;
      return StatefulBuilder(
        builder: (ctx, setState) {
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: PixelWoodFrame(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('LOCAL ZIP BACKUP', style: FriendexText.headingCard()),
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
                      'Everything in Friendex stays 100% private in your browser’s local IndexedDB. Export a .zip bundle anytime to save your people, moments, and photos offline.',
                      style: FriendexText.bodySecondary(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    WoodPlankButton(
                      label: busy ? 'WORKING...' : 'EXPORT LOCAL .ZIP',
                      tone: WoodTone.crimson,
                      expand: true,
                      height: 46,
                      onPressed: busy
                          ? null
                          : () async {
                              setState(() => busy = true);
                              try {
                                await store.exportZipBackup();
                                setState(() => feedback = 'ZIP backup downloaded to your device.');
                              } catch (e) {
                                setState(() => feedback = 'Export failed: $e');
                              } finally {
                                setState(() => busy = false);
                              }
                            },
                    ),
                    const SizedBox(height: 10),
                    WoodPlankButton(
                      label: 'RESTORE FROM .ZIP',
                      tone: WoodTone.oak,
                      expand: true,
                      height: 46,
                      onPressed: busy
                          ? null
                          : () async {
                              setState(() => busy = true);
                              try {
                                final ok = await store.importZipBackup();
                                setState(() {
                                  feedback = ok
                                      ? 'Backup restored locally!'
                                      : 'No file selected.';
                                });
                              } catch (e) {
                                setState(() => feedback = 'Restore failed: $e');
                              } finally {
                                setState(() => busy = false);
                              }
                            },
                    ),
                    if (feedback != null) ...[
                      const SizedBox(height: 12),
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
                        child: Text(
                          feedback!,
                          style: FriendexText.caption(
                            color: FriendexColors.textEmerald,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
