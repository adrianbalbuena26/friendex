import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../domain/models/friend_group.dart';
import '../../../domain/models/person.dart';
import '../../core/state/friendex_store.dart';
import '../../core/theme/friendex_theme.dart';
import '../../core/widgets/pixel_art.dart';
import '../../core/widgets/pixel_avatar.dart';
import '../../core/widgets/pixel_wood_frame.dart';
import '../../core/widgets/plan_dialogs.dart';
import '../../core/widgets/type_pill.dart';
import '../../core/widgets/wood_plank_button.dart';
import '../../core/widgets/wood_signboard.dart';
import 'group_detail_screen.dart';

enum _PeopleSort { recent, meetups, streak, dex }

class PeopleListScreen extends StatefulWidget {
  const PeopleListScreen({
    super.key,
    required this.onOpenPerson,
    required this.onOpenGroup,
    required this.onOpenQuickCapture,
  });

  final ValueChanged<String> onOpenPerson;
  final ValueChanged<String> onOpenGroup;
  final VoidCallback onOpenQuickCapture;

  @override
  State<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends State<PeopleListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedType = 'ALL';
  _PeopleSort _sort = _PeopleSort.recent;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final query = _searchCtrl.text.trim().toLowerCase();

    // Collect distinct types
    final allTypes = <String>{'Close Friend', 'Family', 'Work', 'Coffee', 'College'};
    for (final p in store.people) {
      allTypes.addAll(p.types);
    }

    final filtered = store.people.where((p) {
      if (_selectedType != 'ALL' &&
          !p.types.any((t) => t.toLowerCase() == _selectedType.toLowerCase())) {
        return false;
      }
      if (query.isEmpty) return true;
      final haystack = [
        p.name,
        p.formattedDexNumber,
        p.favoriteCake,
        p.strength,
        p.weakness,
        p.signatureMove,
        p.bio,
        ...p.likes,
        ...p.dislikes,
        ...p.types,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();

    filtered.sort((a, b) {
      return switch (_sort) {
        _PeopleSort.dex => a.dexNumber.compareTo(b.dexNumber),
        _PeopleSort.meetups =>
          store.meetupCount(b.id).compareTo(store.meetupCount(a.id)),
        _PeopleSort.streak =>
          store.currentStreak(b.id).compareTo(store.currentStreak(a.id)),
        _PeopleSort.recent => _lastSeenAt(store, b.id)
            .compareTo(_lastSeenAt(store, a.id)),
      };
    });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // Top Title Pill + New Entry Button
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
                decoration: BoxDecoration(
                  color: FriendexColors.cavity,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: FriendexColors.pixelInk, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FRIENDEX', style: FriendexText.headingScreen()),
                    Text(
                      '${store.people.length} entries  •  ${store.groups.length} circles',
                      style: FriendexText.caption(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            WoodPlankButton(
              label: '+ NEW ENTRY',
              tone: WoodTone.crimson,
              height: 46,
              onPressed: () => _showCreatePersonModal(context),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Wooden-Gold Search Bar
        PixelWoodFrame(
          borderBandWidth: 6,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: Row(
            children: [
              PixelArtWidget(
                grid: PixelSprites.search.grid,
                palette: PixelSprites.search.palette,
                size: 16,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  style: FriendexText.bodySecondary(),
                  decoration: InputDecoration(
                    hintText: 'Search name, cake, likes, move...',
                    hintStyle: FriendexText.bodySecondary(
                      color: FriendexColors.textMuted,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              if (_searchCtrl.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _searchCtrl.clear();
                    setState(() {});
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Text('X', style: FriendexText.badge()),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Type Filter Chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FilterChip(
              label: 'ALL (${store.people.length})',
              active: _selectedType == 'ALL',
              onTap: () => setState(() => _selectedType = 'ALL'),
            ),
            for (final type in allTypes.take(5))
              _FilterChip(
                label: type.toUpperCase(),
                active: _selectedType.toLowerCase() == type.toLowerCase(),
                onTap: () => setState(() => _selectedType = type),
              ),
          ],
        ),
        const SizedBox(height: 14),

        // 3-up Summary Strip
        Row(
          children: [
            Expanded(
              child: _SummaryBox(
                icon: PixelSprites.navPeople,
                label: 'ENTRIES',
                value: '${store.people.length}',
                valueColor: FriendexColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryBox(
                icon: PixelSprites.cake,
                label: 'MEETUPS',
                value: '${store.totalMeetups}',
                valueColor: FriendexColors.textEmerald,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryBox(
                icon: PixelSprites.starAmber,
                label: 'STREAK',
                value: '${store.topActiveStreak}D',
                valueColor: FriendexColors.textAmber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Circle of Friends / Groups Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'CIRCLE OF FRIENDS'),
            SkyPill(
              label: '+ NEW GROUP',
              onTap: () => showCreateOrEditGroupModal(context),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (store.groups.isEmpty)
          PixelWoodFrame(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Group people by your circle of friends (e.g. Barkada, Coffee Crew, Family) to set group plans and moments.',
                  style: FriendexText.bodySecondary(
                    color: FriendexColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                WoodPlankButton(
                  label: '+ CREATE FRIEND GROUP',
                  tone: WoodTone.gold,
                  expand: true,
                  height: 42,
                  onPressed: () => showCreateOrEditGroupModal(context),
                ),
              ],
            ),
          )
        else
          for (final g in store.groups) ...[
            _FriendGroupRow(
              group: g,
              memberNames: g.memberIds
                  .map((id) => store.personById(id)?.name.split(' ').first)
                  .whereType<String>()
                  .toList(),
              activePlans:
                  store.plansForGroup(g.id).where((p) => !p.isDone).length,
              momentCount: store.momentsForGroup(g.id).length,
              onTap: () => widget.onOpenGroup(g.id),
            ),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 16),

        // Friends Header + Sort Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const WoodSignboard(title: 'FRIENDS'),
            SkyPill(
              label: 'SORT: ${_sortLabel(_sort)}',
              onTap: () {
                setState(() {
                  final next = (_sort.index + 1) % _PeopleSort.values.length;
                  _sort = _PeopleSort.values[next];
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (store.people.isEmpty)
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const InlineIconTile(
                      spec: PixelSprites.navPeople,
                      tileSize: 40,
                      iconSize: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'START YOUR FRIENDEX',
                            style: FriendexText.headingCard(),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'No people saved yet. Add someone to build their custom pixel RPG stats card, birthday, and favorite cake.',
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
                  label: '+ ADD YOUR FIRST PERSON',
                  tone: WoodTone.crimson,
                  expand: true,
                  height: 44,
                  onPressed: () => _showCreatePersonModal(context),
                ),
              ],
            ),
          )
        else if (filtered.isEmpty)
          PixelWoodFrame(
            child: Text(
              'No matching entries in your Pokédex. Try clearing filters or tap + NEW ENTRY.',
              style: FriendexText.bodySecondary(
                color: FriendexColors.textSecondary,
              ),
            ),
          )
        else
          for (final p in filtered) ...[
            _PersonListRow(
              person: p,
              meetups: store.meetupCount(p.id),
              streak: store.currentStreak(p.id),
              onTap: () => widget.onOpenPerson(p.id),
              onRemove: () => confirmRemovePerson(
                context,
                person: p,
                onConfirm: () => store.deletePerson(p.id),
              ),
            ),
            const SizedBox(height: 10),
          ],

        const SizedBox(height: 6),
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

  DateTime _lastSeenAt(FriendexStore store, String personId) {
    for (final m in store.moments) {
      if (m.personIds.contains(personId)) return m.timestamp;
    }
    return DateTime(2000);
  }

  String _sortLabel(_PeopleSort s) => switch (s) {
        _PeopleSort.recent => 'RECENT',
        _PeopleSort.meetups => 'MOST MET',
        _PeopleSort.streak => 'STREAK',
        _PeopleSort.dex => '# DEX',
      };

  Future<void> _showCreatePersonModal(BuildContext context) async {
    final store = FriendexScope.of(context);
    final nameCtrl = TextEditingController();
    final cakeCtrl = TextEditingController();
    final bioCtrl = TextEditingController();
    final selectedTypes = <String>{'Close Friend'};
    DateTime? birthday;
    Uint8List? pickedRaw;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Dialog(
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
                            Text('NEW FRIEND',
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
                        // Direct Photo Upload / Take Photo (displayed as-is!)
                        Row(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: FriendexColors.cardWarm,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: FriendexColors.pixelInk,
                                  width: 2,
                                ),
                              ),
                              clipBehavior: Clip.hardEdge,
                              alignment: Alignment.center,
                              child: pickedRaw != null
                                  ? Image.memory(
                                      pickedRaw!,
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                      filterQuality: FilterQuality.medium,
                                    )
                                  : PixelArtWidget(
                                      grid: PixelSprites
                                          .portraits['silhouette']!.grid,
                                      palette: PixelSprites
                                          .portraits['silhouette']!.palette,
                                      size: 48,
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  WoodPlankButton(
                                    label: pickedRaw == null
                                        ? 'UPLOAD / TAKE PHOTO'
                                        : 'CHANGE PHOTO',
                                    tone: WoodTone.gold,
                                    height: 40,
                                    onPressed: () async {
                                      final bytes =
                                          await store.pickImageFromDevice();
                                      if (bytes == null) return;
                                      setModalState(() => pickedRaw = bytes);
                                    },
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Displayed as-is • saved privately on phone',
                                    style: FriendexText.caption(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _ModalField(
                          label: 'NAME *',
                          controller: nameCtrl,
                          hint: 'e.g. Tara Reyes',
                        ),
                        const SizedBox(height: 10),
                        _ModalField(
                          label: 'FAVORITE CAKE',
                          controller: cakeCtrl,
                          hint: 'e.g. Ube Tres Leches',
                        ),
                        const SizedBox(height: 10),
                        _ModalField(
                          label: 'HOW WE MET',
                          controller: bioCtrl,
                          hint: 'Short Pokédex flavor note...',
                          maxLines: 2,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              birthday == null
                                  ? 'BIRTHDAY: NOT SET'
                                  : 'BDAY: ${birthday!.month}/${birthday!.day}/${birthday!.year}',
                              style: FriendexText.badge(),
                            ),
                            WoodPlankButton(
                              label: 'PICK DATE',
                              height: 36,
                              onPressed: () async {
                                final d = await showDatePicker(
                                  context: ctx,
                                  initialDate: DateTime(2000, 6, 15),
                                  firstDate: DateTime(1920),
                                  lastDate: DateTime.now(),
                                );
                                if (d != null) {
                                  setModalState(() => birthday = d);
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text('TYPE TAGS', style: FriendexText.badge()),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final t in const [
                              'Close Friend',
                              'Family',
                              'Work',
                              'Coffee',
                              'College',
                            ])
                              _FilterChip(
                                label: t.toUpperCase(),
                                active: selectedTypes.contains(t),
                                onTap: () {
                                  setModalState(() {
                                    if (selectedTypes.contains(t)) {
                                      selectedTypes.remove(t);
                                    } else {
                                      selectedTypes.add(t);
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        WoodPlankButton(
                          label: 'ADD TO FRIENDEX',
                          tone: WoodTone.crimson,
                          expand: true,
                          height: 46,
                          onPressed: () async {
                            if (nameCtrl.text.trim().isEmpty) return;
                            final created = await store.createPerson(
                              name: nameCtrl.text,
                              types: selectedTypes.toList(),
                              birthday: birthday,
                              favoriteCake: cakeCtrl.text,
                              bio: bioCtrl.text,
                              rawPhotoBytes: pickedRaw,
                            );
                            if (ctx.mounted) {
                              Navigator.of(ctx).pop();
                              widget.onOpenPerson(created.id);
                            }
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active ? FriendexColors.pixelInk : FriendexColors.card,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
          ),
          child: Text(
            label,
            style: FriendexText.badge(
              color:
                  active ? FriendexColors.textInverse : FriendexColors.pixelInk,
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final PixelSpec icon;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return PixelWoodFrame(
      borderBandWidth: 6,
      cavityColor: FriendexColors.cardWarm,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PixelArtWidget(
                grid: icon.grid,
                palette: icon.palette,
                size: 13,
              ),
              const SizedBox(width: 5),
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
          Text(value, style: FriendexText.headingScreen(color: valueColor)),
        ],
      ),
    );
  }
}

class _PersonListRow extends StatelessWidget {
  const _PersonListRow({
    required this.person,
    required this.meetups,
    required this.streak,
    required this.onTap,
    required this.onRemove,
  });

  final Person person;
  final int meetups;
  final int streak;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final subtitle = person.favoriteCake.isNotEmpty
        ? 'Fav cake: ${person.favoriteCake}'
        : (person.bio.isNotEmpty ? person.bio : 'Tap to flesh out RPG stats');

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: PixelWoodFrame(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              PixelAvatar(person: person, size: 62),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          person.formattedDexNumber,
                          style: FriendexText.badge(
                            color: FriendexColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            person.name.toUpperCase(),
                            style: FriendexText.headingCard(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (streak > 0) StreakPill(days: streak),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final t in person.types.take(2)) TypePill(label: t),
                        if (person.isStub)
                          const TypePill(
                            label: 'STUB',
                            backgroundColor: FriendexColors.accentGold,
                            textColor: FriendexColors.pixelInk,
                          ),
                        Text(
                          '$meetups MET',
                          style: FriendexText.badge(
                            color: FriendexColors.textEmerald,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: FriendexText.caption(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              WoodPlankButton(
                label: 'DEL',
                tone: WoodTone.crimson,
                width: 44,
                height: 40,
                padding: EdgeInsets.zero,
                textStyle: FriendexText.badge(color: FriendexColors.textInverse),
                semanticLabel: 'Remove ${person.name}',
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalField extends StatelessWidget {
  const _ModalField({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: FriendexText.badge(color: FriendexColors.textSecondary)),
        const SizedBox(height: 4),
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
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  FriendexText.bodySecondary(color: FriendexColors.textMuted),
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

class _FriendGroupRow extends StatelessWidget {
  const _FriendGroupRow({
    required this.group,
    required this.memberNames,
    required this.activePlans,
    required this.momentCount,
    required this.onTap,
  });

  final FriendGroup group;
  final List<String> memberNames;
  final int activePlans;
  final int momentCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeColor = groupToneColor(group.toneKey);
    final preview = memberNames.isEmpty
        ? 'No members selected yet'
        : (memberNames.length <= 4
            ? memberNames.join(', ')
            : '${memberNames.take(4).join(', ')} +${memberNames.length - 4}');

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: PixelWoodFrame(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: FriendexColors.pixelInk,
                    width: 2,
                  ),
                ),
                child: Text(
                  '${group.memberIds.length}',
                  style: FriendexText.headingCard(
                    color: FriendexColors.textInverse,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          group.name.toUpperCase(),
                          style: FriendexText.headingCard(),
                        ),
                        TypePill(
                          label: 'CIRCLE',
                          backgroundColor: badgeColor,
                          textColor: FriendexColors.textInverse,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      preview,
                      style: FriendexText.caption(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$activePlans plans  •  $momentCount moments',
                      style: FriendexText.badge(
                        color: FriendexColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text('>', style: FriendexText.headingCard()),
            ],
          ),
        ),
      ),
    );
  }
}
