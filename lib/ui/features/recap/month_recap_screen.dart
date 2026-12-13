import 'package:flutter/material.dart';

import '../../../domain/models/month_recap.dart';
import '../../core/state/friendex_store.dart';
import '../../core/theme/friendex_theme.dart';
import '../../core/widgets/pixel_art.dart';
import '../../core/widgets/pixel_avatar.dart';
import '../../core/widgets/pixel_wood_frame.dart';
import '../../core/widgets/pokedex_header.dart';
import '../../core/widgets/sky_scaffold.dart';
import '../../core/widgets/type_pill.dart';
import '../../core/widgets/wood_plank_button.dart';
import '../home/home_screen.dart';

/// 06 / Month Recap — Interactive 5-Slide Retro Cartridge Deck.
class MonthRecapScreen extends StatefulWidget {
  const MonthRecapScreen({
    super.key,
    required this.initialYear,
    required this.initialMonth,
  });

  final int initialYear;
  final int initialMonth;

  @override
  State<MonthRecapScreen> createState() => _MonthRecapScreenState();
}

class _MonthRecapScreenState extends State<MonthRecapScreen> {
  static const int _totalSlides = 5;
  late int _year;
  late int _month;
  int _slideIndex = 1; // Starts on iconic Slide 2/5 (Photo Log & Stats) or swipe through 1..5

  @override
  void initState() {
    super.initState();
    _year = widget.initialYear;
    _month = widget.initialMonth;
  }

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final recap = store.recapFor(_year, _month);

    return SkyScaffold(
      header: PokedexHeader.modal(
        title: 'MONTH RECAP',
        subtitle:
            '${recap.monthShort} ${recap.year}  •  SLIDE ${_slideIndex + 1} / $_totalSlides',
        onBackPressed: () => Navigator.of(context).pop(),
        rightActionLabel: 'ALL',
        onRightActionPressed: () => _showMonthPicker(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          // 5-Segment Flat Story Progress Bar
          Row(
            children: [
              for (int i = 0; i < _totalSlides; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _slideIndex = i),
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: i <= _slideIndex
                            ? FriendexColors.accentCrimson
                            : FriendexColors.surfaceTan,
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: FriendexColors.pixelInk,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Main Retro Cartridge Card
          PixelWoodFrame(
            padding: EdgeInsets.zero,
            clipCavity: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Gold Cartridge Grip Header
                Container(
                  color: FriendexColors.accentGold,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'CARTRIDGE ${recap.cartridgeCode}  •  ${recap.monthShort} ${recap.year}',
                        style: FriendexText.sectionTag(),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 28, height: 2, color: FriendexColors.pixelInk),
                          const SizedBox(height: 3),
                          Container(width: 28, height: 2, color: FriendexColors.pixelInk),
                          const SizedBox(height: 3),
                          Container(width: 28, height: 2, color: FriendexColors.pixelInk),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(height: 2, color: FriendexColors.pixelInk),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: switch (_slideIndex) {
                    0 => _buildCoverSlide(recap),
                    1 => _buildPhotoLogSlide(recap),
                    2 => _buildLeaderboardSlide(recap),
                    3 => _buildHighlightsSlide(context, recap),
                    _ => _buildMilestoneSlide(context, recap),
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2x2 Monthly Stats Grid (always visible summary beneath cartridge)
          Row(
            children: [
              Expanded(
                child: _RecapStatBox(
                  icon: PixelSprites.checkGreen,
                  label: 'TOTAL MEETUPS',
                  value: '${recap.totalMeetups}',
                  sub: 'In-person logs',
                  valueColor: FriendexColors.textEmerald,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RecapStatBox(
                  icon: PixelSprites.starAmber,
                  label: 'BEST STREAK',
                  value: '${recap.bestStreakDays} DAYS',
                  sub: recap.bestStreakPerson != null
                      ? 'With ${recap.bestStreakPerson!.name.split(" ").first}'
                      : 'Start a streak',
                  valueColor: FriendexColors.textAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _RecapMostSeenBox(recap: recap),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RecapStatBox(
                  icon: PixelSprites.plusBlue,
                  label: 'NEW IN DEX',
                  value: '+${recap.newPeople.length}',
                  sub: recap.newPeople.isNotEmpty
                      ? recap.newPeople
                          .take(2)
                          .map((p) => p.name.split(' ').first)
                          .join(', ')
                      : 'None added',
                  valueColor: FriendexColors.textCobalt,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Deck Navigation Controls (< PREV & NEXT SLIDE >)
          Row(
            children: [
              Expanded(
                child: WoodPlankButton(
                  label: '< PREV',
                  tone: WoodTone.oak,
                  expand: true,
                  height: 46,
                  onPressed: _slideIndex > 0
                      ? () => setState(() => _slideIndex--)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: WoodPlankButton(
                  label: _slideIndex < _totalSlides - 1
                      ? 'NEXT SLIDE >'
                      : 'BACK HOME',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 46,
                  onPressed: () {
                    if (_slideIndex < _totalSlides - 1) {
                      setState(() => _slideIndex++);
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoverSlide(MonthRecap recap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${recap.monthFull} MEMORY LOG',
          style: FriendexText.headingScreen(),
        ),
        const SizedBox(height: 4),
        Text(
          '100% private • generated locally on your phone',
          style: FriendexText.caption(),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: FriendexColors.cardWarm,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'THIS MONTH IN NUMBERS',
                style: FriendexText.badge(color: FriendexColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                'You logged ${recap.totalMeetups} in-person meetups, ${recap.totalNotes} quiet notes, and saved ${recap.photoCount} memory snapshots in ${recap.monthFull}.',
                style: FriendexText.bodyPrimary(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoLogSlide(MonthRecap recap) {
    final photos = recap.photos.take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${recap.monthFull} PHOTO LOG',
          style: FriendexText.headingScreen(),
        ),
        const SizedBox(height: 4),
        Text(
          '${recap.photoCount} moments captured on-device this month',
          style: FriendexText.bodySecondary(color: FriendexColors.textSecondary),
        ),
        const SizedBox(height: 12),
        if (photos.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: FriendexColors.cardWarm,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
            ),
            child: Text(
              'No photos logged in ${recap.monthFull} yet. Attach photos in Save a Moment to build your monthly collage.',
              style: FriendexText.bodySecondary(),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: photos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.96,
            ),
            itemBuilder: (context, index) {
              final item = photos[index];
              return Container(
                padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
                decoration: BoxDecoration(
                  color: FriendexColors.screenBg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: FriendexColors.pixelInk, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,
                        child: MomentPhotoThumb(
                          photoId: item.photoId,
                          sampleKey: item.samplePhotoKey,
                          width: 140,
                          height: 92,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: FriendexText.bodyPrimary(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${item.dateLabel} • ${item.personLabel}',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildLeaderboardSlide(MonthRecap recap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('TOP COMPANIONS', style: FriendexText.headingScreen()),
        const SizedBox(height: 4),
        Text(
          'People you spent the most time with in ${recap.monthFull}',
          style: FriendexText.caption(),
        ),
        const SizedBox(height: 12),
        if (recap.leaderboard.isEmpty)
          Text('No in-person meetups recorded this month yet.',
              style: FriendexText.bodySecondary())
        else
          for (int i = 0; i < recap.leaderboard.take(4).length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: i == 0 ? FriendexColors.cardWarm : FriendexColors.screenBg,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
              ),
              child: Row(
                children: [
                  Text('#${i + 1}', style: FriendexText.headingCard()),
                  const SizedBox(width: 8),
                  PixelAvatar(person: recap.leaderboard[i].person, size: 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recap.leaderboard[i].person.name.toUpperCase(),
                          style: FriendexText.sectionTag(),
                        ),
                        Text(
                          '${recap.leaderboard[i].meetupCount} meetups • ${recap.leaderboard[i].streakDays}d streak',
                          style: FriendexText.caption(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
      ],
    );
  }

  Widget _buildHighlightsSlide(BuildContext context, MonthRecap recap) {
    final store = FriendexScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SMALL DETAILS SAVED', style: FriendexText.headingScreen()),
        const SizedBox(height: 4),
        Text(
          'Notes captured right when they mattered',
          style: FriendexText.caption(),
        ),
        const SizedBox(height: 12),
        if (recap.highlights.isEmpty)
          Text('No notes logged this month yet.',
              style: FriendexText.bodySecondary())
        else
          for (final m in recap.highlights.take(3)) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: FriendexColors.screenBg,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final pid in m.personIds)
                        TypePill(
                          label: store
                                  .personById(pid)
                                  ?.name
                                  .split(' ')
                                  .first ??
                              'FRIEND',
                          backgroundColor: FriendexColors.cardWarm,
                          textColor: FriendexColors.pixelInk,
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(m.note, style: FriendexText.bodySecondary()),
                ],
              ),
            ),
          ],
      ],
    );
  }

  Widget _buildMilestoneSlide(BuildContext context, MonthRecap recap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('CARTRIDGE COMPLETE', style: FriendexText.headingScreen()),
        const SizedBox(height: 6),
        Text(
          'People notice when you remember. Keep a fresh offline backup of your ${recap.monthFull} memories anytime.',
          style: FriendexText.bodySecondary(),
        ),
        const SizedBox(height: 14),
        WoodPlankButton(
          label: 'EXPORT LOCAL .ZIP BACKUP',
          tone: WoodTone.gold,
          expand: true,
          height: 46,
          onPressed: () => showZipBackupModal(context),
        ),
      ],
    );
  }

  Future<void> _showMonthPicker(BuildContext context) async {
    final now = DateTime.now();
    final options = List.generate(12, (i) {
      final d = DateTime(now.year, now.month - i, 1);
      return (year: d.year, month: d.month);
    });
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];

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
                    Text('SELECT CARTRIDGE', style: FriendexText.headingCard()),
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final opt in options)
                      WoodPlankButton(
                        label: '${months[opt.month - 1]} ${opt.year}',
                        tone: (opt.year == _year && opt.month == _month)
                            ? WoodTone.crimson
                            : WoodTone.oak,
                        height: 40,
                        onPressed: () {
                          setState(() {
                            _year = opt.year;
                            _month = opt.month;
                            _slideIndex = 1;
                          });
                          Navigator.of(ctx).pop();
                        },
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

class _RecapStatBox extends StatelessWidget {
  const _RecapStatBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    required this.valueColor,
  });

  final PixelSpec icon;
  final String label;
  final String value;
  final String sub;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return PixelWoodFrame(
      borderBandWidth: 6,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          InlineIconTile(spec: icon, tileSize: 34, iconSize: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: FriendexText.badge(color: FriendexColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: FriendexText.headingCard(color: valueColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  sub,
                  style: FriendexText.caption(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecapMostSeenBox extends StatelessWidget {
  const _RecapMostSeenBox({required this.recap});

  final MonthRecap recap;

  @override
  Widget build(BuildContext context) {
    final top = recap.mostSeenPerson;
    return PixelWoodFrame(
      borderBandWidth: 6,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          if (top != null)
            PixelAvatar(person: top, size: 36)
          else
            const InlineIconTile(
              spec: PixelSprites.navPeople,
              tileSize: 34,
              iconSize: 16,
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MOST SEEN',
                  style: FriendexText.badge(color: FriendexColors.textSecondary),
                ),
                Text(
                  top != null ? top.name.split(' ').first.toUpperCase() : '—',
                  style: FriendexText.headingCard(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  top != null
                      ? '${recap.mostSeenCount}x in ${recap.monthShort}'
                      : 'No logs yet',
                  style: FriendexText.caption(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
