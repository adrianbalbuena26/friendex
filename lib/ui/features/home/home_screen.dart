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
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // 1. Full-Bleed Borderless Mascot Greeting Hero (flush top, left, right)
        _MascotGreetingHero(
          greeting: '${_greetingFor(now)}!',
          subtitle: store.people.isEmpty
              ? '0 people in your Dex · 100% private on this device'
              : '${store.friendsSeenThisWeek} friends seen this week · ${store.people.length} in your Dex',
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Month Recap Cartridge Card
              PixelWoodFrame(
                padding: EdgeInsets.zero,
                clipCavity: true,
                child: Container(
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
          ),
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

class _MascotGreetingHero extends StatelessWidget {
  const _MascotGreetingHero({
    required this.greeting,
    required this.subtitle,
  });

  final String greeting;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 184,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/mascot_backdrop.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            filterQuality: FilterQuality.medium,
          ),
          Positioned(
            left: 12,
            right: 14,
            bottom: 10,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 122,
                  height: 122,
                  child: Image.asset(
                    'assets/images/mascot_capybara.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    filterQuality: FilterQuality.medium,
                    semanticLabel: 'Capybara mascot',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _PixelSpeechBubble(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            greeting,
                            style: FriendexText.sectionTag(
                              color: FriendexColors.textPrimary,
                            ).copyWith(fontSize: 12.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: FriendexText.bodySecondary(
                              color: FriendexColors.textSecondary,
                            ).copyWith(fontSize: 12.5, height: 1.25),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Strictly flat-2D stepped-pixel RPG dialogue box with an integrated left-pointing tail.
class _PixelSpeechBubble extends StatelessWidget {
  const _PixelSpeechBubble({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PixelSpeechBubblePainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 12, 10),
        child: child,
      ),
    );
  }
}

class _PixelSpeechBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const tailW = 8.0;
    const border = 2.5;
    final boxLeft = tailW;
    final w = size.width;
    final h = size.height;
    final tailMidY = h * 0.56;

    final path = Path()
      ..moveTo(boxLeft + 3, 0)
      ..lineTo(w - 3, 0)
      ..lineTo(w, 3)
      ..lineTo(w, h - 3)
      ..lineTo(w - 3, h)
      ..lineTo(boxLeft + 3, h)
      ..lineTo(boxLeft, h - 3)
      ..lineTo(boxLeft, tailMidY + 5)
      ..lineTo(0, tailMidY)
      ..lineTo(boxLeft, tailMidY - 5)
      ..lineTo(boxLeft, 3)
      ..close();

    final fillPaint = Paint()
      ..color = FriendexColors.card
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = FriendexColors.pixelInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = border
      ..strokeJoin = StrokeJoin.miter;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
