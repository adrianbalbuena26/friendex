import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../data/services/pixelator_service.dart';
import '../../../domain/models/person.dart';
import '../../core/state/friendex_store.dart';
import '../../core/theme/friendex_theme.dart';
import '../../core/widgets/bottom_nav_dock.dart';
import '../../core/widgets/pixel_art.dart';
import '../../core/widgets/pixel_avatar.dart';
import '../../core/widgets/pixel_wood_frame.dart';
import '../../core/widgets/plan_dialogs.dart';
import '../../core/widgets/pokedex_header.dart';
import '../../core/widgets/rpg_radar_chart.dart';
import '../../core/widgets/rpg_stat_bar.dart';
import '../../core/widgets/sky_scaffold.dart';
import '../../core/widgets/type_pill.dart';
import '../../core/widgets/wood_plank_button.dart';
import '../../core/widgets/wood_signboard.dart';

class PersonDetailScreen extends StatelessWidget {
  const PersonDetailScreen({
    super.key,
    required this.personId,
    required this.onLogMomentForPerson,
    required this.onOpenGroup,
    required this.onSwitchTab,
  });

  final String personId;
  final ValueChanged<String> onLogMomentForPerson;
  final ValueChanged<String> onOpenGroup;
  final ValueChanged<FriendexTab> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final person = store.personById(personId);
    if (person == null) {
      return SkyScaffold(
        header: PokedexHeader.detail(
          entryCode: '#---',
          isFavorite: false,
          onBackPressed: () => Navigator.of(context).pop(),
          onFavPressed: null,
        ),
        body: Center(
          child: PixelWoodFrame(
            child: Text('Entry not found.', style: FriendexText.bodyPrimary()),
          ),
        ),
      );
    }

    final meetups = store.meetupCount(person.id);
    final streak = store.currentStreak(person.id);
    final stats = person.rpgStats.isNotEmpty
        ? person.rpgStats
        : Person.defaultStats();
    final personMoments = store.moments
        .where((m) => m.personIds.contains(person.id))
        .take(5)
        .toList();
    final personPlans = store.plansForPerson(person.id);
    final personGroups = store.groupsForPerson(person.id);

    return SkyScaffold(
      header: PokedexHeader.detail(
        entryCode: person.formattedDexNumber,
        isFavorite: person.isFavorite,
        onBackPressed: () => Navigator.of(context).pop(),
        onFavPressed: () => store.toggleFavorite(person.id),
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
          // 1. Collector Identity Card
          PixelWoodFrame(
            padding: EdgeInsets.zero,
            clipCavity: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Emerald Collector Banner
                Container(
                  color: FriendexColors.accentEmerald,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${person.formattedDexNumber}  •  POKÉDEX ENTRY',
                        style:
                            FriendexText.badge(color: FriendexColors.textInverse),
                      ),
                      Text(
                        'PIXEL PHOTO',
                        style:
                            FriendexText.badge(color: FriendexColors.textInverse),
                      ),
                    ],
                  ),
                ),
                Container(height: 2, color: FriendexColors.pixelInk),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              PixelAvatar(person: person, size: 86),
                              const SizedBox(height: 6),
                              WoodPlankButton(
                                label: 'RE-PIXEL',
                                tone: WoodTone.oak,
                                width: 86,
                                height: 32,
                                padding: EdgeInsets.zero,
                                textStyle: FriendexText.badge(
                                  color: FriendexColors.pixelInk,
                                ),
                                onPressed: () =>
                                    _showPixelateModal(context, person),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  person.name.toUpperCase(),
                                  style: FriendexText.headingScreen(),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final t in person.types)
                                      TypePill(label: t),
                                    for (final g in personGroups)
                                      GestureDetector(
                                        onTap: () => onOpenGroup(g.id),
                                        child: TypePill(
                                          label: g.name,
                                          backgroundColor:
                                              groupToneColor(g.toneKey),
                                          textColor: FriendexColors.textInverse,
                                        ),
                                      ),
                                    if (person.types.isEmpty &&
                                        personGroups.isEmpty)
                                      const TypePill(
                                        label: 'NEW FRIEND',
                                        backgroundColor:
                                            FriendexColors.accentGold,
                                        textColor: FriendexColors.pixelInk,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: FriendexColors.cardWarm,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                            color: FriendexColors.pixelInk,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${meetups}x',
                                              style: FriendexText.headingCard(
                                                color:
                                                    FriendexColors.textEmerald,
                                              ),
                                            ),
                                            Text(
                                              'MET IN PERSON',
                                              style: FriendexText.badge(
                                                color: FriendexColors
                                                    .textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: FriendexColors.cardWarm,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          border: Border.all(
                                            color: FriendexColors.pixelInk,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                PixelArtWidget(
                                                  grid: PixelSprites
                                                      .starAmber.grid,
                                                  palette: PixelSprites
                                                      .starAmber.palette,
                                                  size: 10,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${streak}D',
                                                  style:
                                                      FriendexText.headingCard(
                                                    color: FriendexColors
                                                        .textAmber,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              'DAY STREAK',
                                              style: FriendexText.badge(
                                                color: FriendexColors
                                                    .textSecondary,
                                              ),
                                            ),
                                          ],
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
                      const SizedBox(height: 12),
                      // Bio / How We Met Pokédex Flavor Box
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: FriendexColors.cardWarm,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: FriendexColors.pixelInk,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'HOW WE MET  •  POKÉDEX LOG',
                              style: FriendexText.badge(
                                color: FriendexColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              person.bio.isNotEmpty
                                  ? '"${person.bio}"'
                                  : '"Tap EDIT CARD to add how you met and their Pokédex story."',
                              style: FriendexText.bodySecondary(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Vitals Strip (Age, Birthday + .ICS, Fav Cake — with pixel icons!)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 92,
                  child: _VitalCard(
                    icon: PixelSprites.hourglass,
                    label: 'AGE',
                    value: person.displayAge != null
                        ? '${person.displayAge}'
                        : '—',
                    sub: person.manualAge != null ? 'Manual' : 'Auto-calc',
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 118,
                  child: GestureDetector(
                    onTap: person.birthday != null
                        ? () => store.exportBirthdayIcs(person)
                        : () => _showEditPersonModal(context, person),
                    child: _VitalCard(
                      icon: PixelSprites.calendar,
                      label: 'BIRTHDAY',
                      value: person.birthday != null
                          ? _bdayShort(person.birthday!)
                          : 'SET',
                      sub: person.birthday != null ? 'Save Cal' : 'Add date',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _VitalCard(
                    icon: PixelSprites.cake,
                    label: 'FAV CAKE',
                    value: _cakePrimary(person.favoriteCake),
                    sub: _cakeSecondary(person.favoriteCake),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. RPG Stats Panel (Bars + Pentagon Radar Chart)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const WoodSignboard(title: 'RPG STATS'),
              SkyPill(
                label: 'EDIT CARD >',
                onTap: () => _showEditPersonModal(context, person),
              ),
            ],
          ),
          const SizedBox(height: 10),
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < stats.take(3).length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  RpgStatBar(stat: stats[i]),
                ],
                const SizedBox(height: 14),
                RpgRadarChart(stats: stats),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. Traits & Signature Move (with inline pixel RPG icons!)
          const Align(
            alignment: Alignment.centerLeft,
            child: WoodSignboard(title: 'TRAITS & SIGNATURE MOVE'),
          ),
          const SizedBox(height: 10),
          _TraitCard(
            icon: PixelSprites.shield,
            tileBg: FriendexColors.mintTint,
            label: 'STRENGTH',
            labelColor: FriendexColors.textEmerald,
            text: person.strength.isNotEmpty
                ? person.strength
                : 'Tap EDIT CARD to add their standout strength.',
          ),
          const SizedBox(height: 10),
          _TraitCard(
            icon: PixelSprites.crackedHeart,
            tileBg: FriendexColors.roseTint,
            label: 'WEAKNESS',
            labelColor: FriendexColors.textCrimson,
            text: person.weakness.isNotEmpty
                ? person.weakness
                : 'Tap EDIT CARD to add a funny or endearing quirk.',
          ),
          const SizedBox(height: 10),
          _TraitCard(
            icon: PixelSprites.bolt,
            tileBg: FriendexColors.card,
            cavityColor: FriendexColors.cardWarm,
            label: 'SIGNATURE MOVE',
            labelColor: FriendexColors.textAmber,
            text: person.signatureMove.isNotEmpty
                ? person.signatureMove
                : 'Tap EDIT CARD to add their iconic signature move.',
          ),
          const SizedBox(height: 16),

          // 5. Likes & Dislikes Pixel Tag Chips
          PixelWoodFrame(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '+ LIKES',
                  style: FriendexText.badge(color: FriendexColors.textEmerald),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (person.likes.isEmpty)
                      Text('None added yet', style: FriendexText.caption())
                    else
                      for (final like in person.likes)
                        _PixelTagChip(
                          label: like,
                          bg: FriendexColors.mintTint,
                        ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '- DISLIKES',
                  style: FriendexText.badge(color: FriendexColors.textCrimson),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (person.dislikes.isEmpty)
                      Text('None added yet', style: FriendexText.caption())
                    else
                      for (final dislike in person.dislikes)
                        _PixelTagChip(
                          label: dislike,
                          bg: FriendexColors.roseTint,
                        ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 6. Primary CTAs (+ LOG MOMENT & + ADD PLAN)
          Row(
            children: [
              Expanded(
                child: WoodPlankButton(
                  label: '+ LOG MOMENT',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 46,
                  onPressed: () => onLogMomentForPerson(person.id),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: WoodPlankButton(
                  label: '+ ADD PLAN',
                  tone: WoodTone.oak,
                  expand: true,
                  height: 46,
                  onPressed: () => showAddPlanModal(context, person: person),
                ),
              ),
            ],
          ),

          // 6b. Person's Plans (with Done toggle, .ICS, and Delete)
          if (personPlans.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const WoodSignboard(title: 'PLANS'),
                SkyPill(label: '${personPlans.length} SAVED'),
              ],
            ),
            const SizedBox(height: 10),
            for (final plan in personPlans) ...[
              PixelWoodFrame(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => store.togglePlanDone(plan.id),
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
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  TypePill(
                                    label: plan.isDone
                                        ? 'DONE'
                                        : shortPlanDate(plan.dueDate),
                                    backgroundColor: plan.isDone
                                        ? FriendexColors.accentEmerald
                                        : FriendexColors.accentCobalt,
                                    textColor: FriendexColors.textInverse,
                                  ),
                                  Text('Plan', style: FriendexText.caption()),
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
                            textStyle: FriendexText.badge(
                              color: FriendexColors.pixelInk,
                            ),
                            onPressed: () => store.exportPlanIcs(plan),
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
                          onPressed: () => store.togglePlanDone(plan.id),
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
                          semanticLabel: 'Delete plan',
                          onPressed: () => confirmDeletePlan(
                            context,
                            plan: plan,
                            onConfirm: () => store.deletePlan(plan.id),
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

          // 7. Person's Recent Moments
          if (personMoments.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: WoodSignboard(title: 'SHARED MOMENTS'),
            ),
            const SizedBox(height: 10),
            for (final m in personMoments) ...[
              PixelWoodFrame(
                padding: const EdgeInsets.all(10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (m.photoIds.isNotEmpty || m.samplePhotoKey != null) ...[
                      MomentPhotoThumb(
                        photoId: m.photoIds.isNotEmpty ? m.photoIds.first : null,
                        sampleKey: m.samplePhotoKey,
                        width: 52,
                        height: 52,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              TypePill(
                                label: m.isInPerson ? 'MET' : 'NOTE',
                                backgroundColor: m.isInPerson
                                    ? FriendexColors.accentEmerald
                                    : FriendexColors.accentGold,
                                textColor: m.isInPerson
                                    ? FriendexColors.textInverse
                                    : FriendexColors.pixelInk,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${m.timestamp.month}/${m.timestamp.day}/${m.timestamp.year}',
                                style: FriendexText.caption(),
                              ),
                            ],
                          ),
                          if (m.note.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(m.note, style: FriendexText.bodySecondary()),
                          ],
                          if (m.location.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text('@ ${m.location}',
                                style: FriendexText.caption()),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }

  String _bdayShort(DateTime d) {
    const m = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    return '${m[d.month - 1]} ${d.day}';
  }

  String _cakePrimary(String cake) {
    final trimmed = cake.trim();
    if (trimmed.isEmpty) return 'ADD';
    return trimmed.split(' ').first.toUpperCase();
  }

  String _cakeSecondary(String cake) {
    final parts = cake.trim().split(' ');
    if (parts.length <= 1) return cake.isEmpty ? 'Tap edit' : 'Favorite';
    return parts.skip(1).join(' ');
  }

  /// On-Device Photo-to-Pixel Studio Modal (100% local Dart pixelator!)
  Future<void> _showPixelateModal(BuildContext context, Person person) async {
    final store = FriendexScope.of(context);
    Uint8List? rawBytes;
    Uint8List? previewBytes = store.mediaBytesFor(person.pixelAvatarId);
    int gridSize = 16;
    var preset = PixelPalettePreset.pokedexWarm;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            void regenerate() {
              if (rawBytes == null) return;
              previewBytes = store.previewPixelation(
                rawBytes!,
                gridSize: gridSize,
                preset: preset,
              );
            }

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: PixelWoodFrame(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('ON-DEVICE PIXELATOR',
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
                      const SizedBox(height: 12),
                      Center(
                        child: PixelAvatar(
                          person: person,
                          size: 120,
                          bytesOverride: previewBytes,
                        ),
                      ),
                      const SizedBox(height: 12),
                      WoodPlankButton(
                        label: rawBytes == null ? 'CHOOSE PHOTO' : 'PICK ANOTHER PHOTO',
                        tone: WoodTone.gold,
                        expand: true,
                        height: 44,
                        onPressed: () async {
                          final picked = await store.pickImageFromDevice();
                          if (picked == null) return;
                          setModalState(() {
                            rawBytes = picked;
                            regenerate();
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Text('PIXEL RESOLUTION', style: FriendexText.badge()),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          for (final g in const [12, 16, 24]) ...[
                            if (g != 12) const SizedBox(width: 6),
                            Expanded(
                              child: WoodPlankButton(
                                label: '${g}x$g',
                                tone: gridSize == g
                                    ? WoodTone.emerald
                                    : WoodTone.oak,
                                height: 38,
                                onPressed: () => setModalState(() {
                                  gridSize = g;
                                  regenerate();
                                }),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('RETRO PALETTE', style: FriendexText.badge()),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final p in PixelPalettePreset.values)
                            GestureDetector(
                              onTap: () => setModalState(() {
                                preset = p;
                                regenerate();
                              }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: preset == p
                                      ? FriendexColors.pixelInk
                                      : FriendexColors.card,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: FriendexColors.pixelInk,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  p.label.toUpperCase(),
                                  style: FriendexText.badge(
                                    color: preset == p
                                        ? FriendexColors.textInverse
                                        : FriendexColors.pixelInk,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      WoodPlankButton(
                        label: 'SAVE PIXEL PORTRAIT',
                        tone: WoodTone.crimson,
                        expand: true,
                        height: 46,
                        onPressed: rawBytes == null
                            ? null
                            : () async {
                                await store.pixelateAndSaveAvatar(
                                  personId: person.id,
                                  rawImageBytes: rawBytes!,
                                  gridSize: gridSize,
                                  preset: preset,
                                );
                                if (ctx.mounted) Navigator.of(ctx).pop();
                              },
                      ),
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

  /// Full RPG Card & Customizable Stat Bars Editor Modal
  Future<void> _showEditPersonModal(BuildContext context, Person person) async {
    final store = FriendexScope.of(context);
    final nameCtrl = TextEditingController(text: person.name);
    final ageCtrl =
        TextEditingController(text: person.manualAge?.toString() ?? '');
    final cakeCtrl = TextEditingController(text: person.favoriteCake);
    final bioCtrl = TextEditingController(text: person.bio);
    final strCtrl = TextEditingController(text: person.strength);
    final weakCtrl = TextEditingController(text: person.weakness);
    final sigCtrl = TextEditingController(text: person.signatureMove);
    final likesCtrl = TextEditingController(text: person.likes.join(', '));
    final dislikesCtrl =
        TextEditingController(text: person.dislikes.join(', '));
    final typesCtrl = TextEditingController(text: person.types.join(', '));
    DateTime? birthday = person.birthday;

    final editableStats = List<RpgStat>.from(
      person.rpgStats.isNotEmpty ? person.rpgStats : Person.defaultStats(),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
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
                            Text('EDIT RPG CARD',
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
                        const SizedBox(height: 12),
                        _EditField(label: 'NAME', controller: nameCtrl),
                        const SizedBox(height: 8),
                        _EditField(
                          label: 'TYPE TAGS (COMMA-SEPARATED)',
                          controller: typesCtrl,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _EditField(
                                label: 'AGE OVERRIDE (OPTIONAL)',
                                controller: ageCtrl,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: WoodPlankButton(
                                label: birthday == null
                                    ? 'SET BDAY'
                                    : _bdayShort(birthday!),
                                height: 38,
                                onPressed: () async {
                                  final d = await showDatePicker(
                                    context: ctx,
                                    initialDate:
                                        birthday ?? DateTime(2000, 6, 15),
                                    firstDate: DateTime(1920),
                                    lastDate: DateTime.now(),
                                  );
                                  if (d != null) {
                                    setModalState(() => birthday = d);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _EditField(label: 'FAVORITE CAKE', controller: cakeCtrl),
                        const SizedBox(height: 8),
                        _EditField(
                          label: 'HOW WE MET / BIO',
                          controller: bioCtrl,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),
                        _EditField(
                          label: 'STRENGTH',
                          controller: strCtrl,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),
                        _EditField(
                          label: 'WEAKNESS',
                          controller: weakCtrl,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),
                        _EditField(
                          label: 'SIGNATURE MOVE',
                          controller: sigCtrl,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 8),
                        _EditField(
                          label: 'LIKES (COMMA-SEPARATED)',
                          controller: likesCtrl,
                        ),
                        const SizedBox(height: 8),
                        _EditField(
                          label: 'DISLIKES (COMMA-SEPARATED)',
                          controller: dislikesCtrl,
                        ),
                        const SizedBox(height: 12),
                        Text('CUSTOMIZABLE RPG STAT BARS',
                            style: FriendexText.badge()),
                        const SizedBox(height: 6),
                        for (int i = 0; i < editableStats.length; i++) ...[
                          Row(
                            children: [
                              SizedBox(
                                width: 92,
                                child: Text(
                                  editableStats[i].name,
                                  style: FriendexText.badge(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Expanded(
                                child: Slider(
                                  value: editableStats[i].value.toDouble(),
                                  min: 10,
                                  max: 100,
                                  divisions: 18,
                                  activeColor: FriendexColors.accentForTone(
                                    editableStats[i].toneKey,
                                  ),
                                  onChanged: (v) => setModalState(() {
                                    editableStats[i] = editableStats[i]
                                        .copyWith(value: v.round());
                                  }),
                                ),
                              ),
                              SizedBox(
                                width: 28,
                                child: Text(
                                  '${editableStats[i].value}',
                                  style: FriendexText.badge(),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        WoodPlankButton(
                          label: 'SAVE CHANGES',
                          tone: WoodTone.crimson,
                          expand: true,
                          height: 46,
                          onPressed: () async {
                            List<String> splitCsv(String s) => s
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList();

                            final parsedAge = int.tryParse(ageCtrl.text.trim());
                            final updated = person.copyWith(
                              name: nameCtrl.text.trim().isEmpty
                                  ? person.name
                                  : nameCtrl.text.trim(),
                              types: splitCsv(typesCtrl.text),
                              birthday: birthday,
                              manualAge: parsedAge,
                              clearManualAge: parsedAge == null,
                              favoriteCake: cakeCtrl.text.trim(),
                              bio: bioCtrl.text.trim(),
                              strength: strCtrl.text.trim(),
                              weakness: weakCtrl.text.trim(),
                              signatureMove: sigCtrl.text.trim(),
                              likes: splitCsv(likesCtrl.text),
                              dislikes: splitCsv(dislikesCtrl.text),
                              rpgStats: editableStats,
                            );
                            await store.updatePerson(updated);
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
        );
      },
    );
  }
}

class _VitalCard extends StatelessWidget {
  const _VitalCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
  });

  final PixelSpec icon;
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return PixelWoodFrame(
      borderBandWidth: 6,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              PixelArtWidget(grid: icon.grid, palette: icon.palette, size: 13),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: FriendexText.badge(color: FriendexColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: FriendexText.headingCard(),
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
    );
  }
}

class _TraitCard extends StatelessWidget {
  const _TraitCard({
    required this.icon,
    required this.tileBg,
    required this.label,
    required this.labelColor,
    required this.text,
    this.cavityColor = FriendexColors.cavity,
  });

  final PixelSpec icon;
  final Color tileBg;
  final String label;
  final Color labelColor;
  final String text;
  final Color cavityColor;

  @override
  Widget build(BuildContext context) {
    return PixelWoodFrame(
      cavityColor: cavityColor,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InlineIconTile(
            spec: icon,
            tileSize: 38,
            iconSize: 18,
            backgroundColor: tileBg,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: FriendexText.sectionTag(color: labelColor)),
                const SizedBox(height: 4),
                Text(text, style: FriendexText.bodySecondary()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PixelTagChip extends StatelessWidget {
  const _PixelTagChip({required this.label, required this.bg});

  final String label;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
      ),
      child: Text(label, style: FriendexText.caption(color: FriendexColors.pixelInk)),
    );
  }
}

class _EditField extends StatelessWidget {
  const _EditField({
    required this.label,
    required this.controller,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: FriendexText.badge(color: FriendexColors.textSecondary)),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: FriendexColors.screenBg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: FriendexText.bodySecondary(),
            decoration: const InputDecoration(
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
