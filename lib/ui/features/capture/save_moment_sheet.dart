import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../domain/models/person.dart';
import '../../core/state/friendex_store.dart';
import '../../core/theme/friendex_theme.dart';
import '../../core/widgets/pixel_art.dart';
import '../../core/widgets/pixel_avatar.dart';
import '../../core/widgets/pixel_wood_frame.dart';
import '../../core/widgets/plan_dialogs.dart';
import '../../core/widgets/pokedex_header.dart';
import '../../core/widgets/sky_scaffold.dart';
import '../../core/widgets/type_pill.dart';
import '../../core/widgets/wood_plank_button.dart';

/// 05 / Save a Moment — Quick Capture
/// Choose who you saw (people or a friend circle, instant ghost completion +
/// floating participant pills), tap Location / Photos / Plan right inside the
/// floating card without leaving the keyboard, and save immediately to Friendex
/// & Timeline.
class SaveMomentScreen extends StatefulWidget {
  const SaveMomentScreen({
    super.key,
    this.initialPersonId,
    this.initialGroupId,
  });

  final String? initialPersonId;
  final String? initialGroupId;

  @override
  State<SaveMomentScreen> createState() => _SaveMomentScreenState();
}

class _SaveMomentScreenState extends State<SaveMomentScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _locationCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();
  final TextEditingController _planCtrl = TextEditingController();
  final FocusNode _nameFocus = FocusNode();

  final List<String> _selectedPersonIds = [];
  final List<String> _newStubNames = [];
  final List<Uint8List> _attachedPhotos = [];
  String? _selectedGroupId;
  bool _initializedGroup = false;

  bool _isInPerson = true; // ON by default per Friendex spec
  bool _showLocationInput = false;
  bool _showPlanInput = false;
  DateTime? _planDate;
  bool _saving = false;
  bool _justSaved = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPersonId != null) {
      _selectedPersonIds.add(widget.initialPersonId!);
    }
    _selectedGroupId = widget.initialGroupId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedGroup && _selectedGroupId != null) {
      _initializedGroup = true;
      final store = FriendexScope.of(context);
      final group = store.groupById(_selectedGroupId);
      if (group != null) {
        for (final mid in group.memberIds) {
          if (!_selectedPersonIds.contains(mid)) {
            _selectedPersonIds.add(mid);
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _noteCtrl.dispose();
    _planCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _acceptGhostOrCreateStub(FriendexStore store) {
    final typed = _nameCtrl.text.trim();
    if (typed.isEmpty) return;

    final match = store.matchGhostPerson(typed, _selectedPersonIds.toSet());
    if (match != null) {
      setState(() {
        _selectedPersonIds.add(match.id);
        _nameCtrl.clear();
      });
    } else {
      // Auto-create stub entry on save
      if (!_newStubNames.any((n) => n.toLowerCase() == typed.toLowerCase())) {
        setState(() {
          _newStubNames.add(typed);
          _nameCtrl.clear();
        });
      }
    }
    _nameFocus.requestFocus();
  }

  Future<void> _pickPhoto(FriendexStore store) async {
    if (_attachedPhotos.length >= 4) return;
    final bytes = await store.pickImageFromDevice();
    if (bytes == null) return;
    setState(() => _attachedPhotos.add(bytes));
  }

  Future<void> _handleSave(FriendexStore store) async {
    // Also commit whatever is currently in the name input
    if (_nameCtrl.text.trim().isNotEmpty) {
      _acceptGhostOrCreateStub(store);
    }
    if (_selectedPersonIds.isEmpty &&
        _newStubNames.isEmpty &&
        _selectedGroupId == null) {
      return;
    }

    setState(() => _saving = true);
    await store.saveMoment(
      existingPersonIds: _selectedPersonIds,
      newStubNames: _newStubNames,
      groupId: _selectedGroupId,
      isInPerson: _isInPerson,
      note: _noteCtrl.text,
      location: _locationCtrl.text,
      attachedPhotoBytes: _attachedPhotos,
      planDate: _planDate,
      planTitle: _planCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _justSaved = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);
    final typed = _nameCtrl.text;
    final ghostMatch = store.matchGhostPerson(typed, _selectedPersonIds.toSet());
    final ghostRemainder = (ghostMatch != null &&
            typed.isNotEmpty &&
            ghostMatch.name.toLowerCase().startsWith(typed.toLowerCase()))
        ? '${ghostMatch.name.substring(typed.length)}  ${ghostMatch.formattedDexNumber}'
        : '';

    final canSave = _selectedPersonIds.isNotEmpty ||
        _newStubNames.isNotEmpty ||
        _selectedGroupId != null ||
        _nameCtrl.text.trim().isNotEmpty;

    final selectedGroup = store.groupById(_selectedGroupId);
    final firstPerson = _selectedPersonIds.isNotEmpty
        ? store.personById(_selectedPersonIds.first)
        : null;
    final streakText = _isInPerson
        ? (selectedGroup != null
            ? 'Counts in-person meetup for ${selectedGroup.name} & updates streaks'
            : (firstPerson != null
                ? "Counts meetup & updates ${firstPerson.name.split(' ').first}'s streak"
                : 'Counts in-person meetup & consecutive-day streak'))
        : 'Saves memory note without changing meetup count or streak';

    return SkyScaffold(
      header: PokedexHeader.modal(
        title: 'SAVE A MOMENT',
        subtitle: 'Jot in seconds • Local only',
        onBackPressed: () => Navigator.of(context).pop(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          if (_justSaved) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: SkyPill(
                label: 'SAVED TO FRIENDEX & MEMORY LOG',
                backgroundColor: FriendexColors.mintTint,
                textColor: FriendexColors.textEmerald,
                leading: PixelArtWidget(
                  grid: PixelSprites.checkGreen.grid,
                  palette: PixelSprites.checkGreen.palette,
                  width: 14,
                  height: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Floating Quick-Capture Card inside Wooden-Gold Frame
          PixelWoodFrame(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'WHO DID YOU SEE?',
                  style: FriendexText.badge(color: FriendexColors.textSecondary),
                ),
                const SizedBox(height: 8),

                // Optional Circle of Friends Quick Picker
                if (store.groups.isNotEmpty) ...[
                  Text(
                    'OR PICK A CIRCLE OF FRIENDS',
                    style: FriendexText.badge(
                      color: FriendexColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final g in store.groups)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (_selectedGroupId == g.id) {
                                _selectedGroupId = null;
                              } else {
                                _selectedGroupId = g.id;
                                for (final mid in g.memberIds) {
                                  if (!_selectedPersonIds.contains(mid)) {
                                    _selectedPersonIds.add(mid);
                                  }
                                }
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _selectedGroupId == g.id
                                  ? groupToneColor(g.toneKey)
                                  : FriendexColors.cardWarm,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: FriendexColors.pixelInk,
                                width: _selectedGroupId == g.id ? 2 : 1.5,
                              ),
                            ),
                            child: Text(
                              _selectedGroupId == g.id
                                  ? 'CIRCLE: ${g.name.toUpperCase()}  ×'
                                  : '+ ${g.name.toUpperCase()}',
                              style: FriendexText.badge(
                                color: _selectedGroupId == g.id
                                    ? FriendexColors.textInverse
                                    : FriendexColors.pixelInk,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],

                // Floating Participant Pills
                if (_selectedPersonIds.isNotEmpty || _newStubNames.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final id in _selectedPersonIds)
                        _ParticipantPill(
                          label:
                              '${store.personById(id)?.formattedDexNumber ?? ""} ${store.personById(id)?.name.split(" ").first.toUpperCase() ?? "FRIEND"}  ×',
                          bg: FriendexColors.mintTint,
                          onRemove: () =>
                              setState(() => _selectedPersonIds.remove(id)),
                        ),
                      for (final stub in _newStubNames)
                        _ParticipantPill(
                          label: '+ NEW: ${stub.toUpperCase()}  ×',
                          bg: FriendexColors.accentGold,
                          onRemove: () =>
                              setState(() => _newStubNames.remove(stub)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],

                // Instant Ghost-Completion Name Input
                Container(
                  height: 44,
                  padding: const EdgeInsets.only(left: 10, right: 8),
                  decoration: BoxDecoration(
                    color: FriendexColors.screenBg,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: FriendexColors.pixelInk,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            // Ghost completion text sitting cleanly behind live text
                            if (ghostRemainder.isNotEmpty)
                              IgnorePointer(
                                child: RichText(
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: typed,
                                        style: FriendexText.bodyPrimary(
                                          color: Colors.transparent,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ghostRemainder,
                                        style: FriendexText.bodyPrimary(
                                          color: FriendexColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            TextField(
                              controller: _nameCtrl,
                              focusNode: _nameFocus,
                              autofocus: widget.initialPersonId == null &&
                                  widget.initialGroupId == null,
                              style: FriendexText.bodyPrimary(),
                              cursorColor: FriendexColors.accentCrimson,
                              textInputAction: TextInputAction.done,
                              onChanged: (_) => setState(() {}),
                              onSubmitted: (_) =>
                                  _acceptGhostOrCreateStub(store),
                              decoration: InputDecoration(
                                hintText: 'Type a name (ghost completes)...',
                                hintStyle: FriendexText.bodySecondary(
                                  color: FriendexColors.textMuted,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (typed.trim().isNotEmpty)
                        GestureDetector(
                          onTap: () => _acceptGhostOrCreateStub(store),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: FriendexColors.cardWarm,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: FriendexColors.pixelInk,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              ghostMatch != null ? 'TAP' : '+ NEW',
                              style: FriendexText.badge(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Quick tap suggestions when input is empty
                if (typed.isEmpty && _selectedPersonIds.length < 3) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final Person p in store.people
                          .where((p) => !_selectedPersonIds.contains(p.id))
                          .take(4))
                        GestureDetector(
                          onTap: () =>
                              setState(() => _selectedPersonIds.add(p.id)),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: FriendexColors.cardWarm,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: FriendexColors.pixelInk,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              '+ ${p.name.split(" ").first.toUpperCase()}',
                              style: FriendexText.badge(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),

                // In-Person (ON by default) vs Note Only Wooden Plank Toggle
                Row(
                  children: [
                    Expanded(
                      child: WoodPlankButton(
                        label: _isInPerson ? 'IN-PERSON (ON)' : 'IN-PERSON',
                        tone: _isInPerson ? WoodTone.emerald : WoodTone.oak,
                        expand: true,
                        height: 44,
                        onPressed: () => setState(() => _isInPerson = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: WoodPlankButton(
                        label: !_isInPerson ? 'NOTE ONLY (ON)' : 'NOTE ONLY',
                        tone: !_isInPerson ? WoodTone.gold : WoodTone.oak,
                        expand: true,
                        height: 44,
                        onPressed: () => setState(() => _isInPerson = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  streakText,
                  style: FriendexText.caption(
                    color: _isInPerson
                        ? FriendexColors.textEmerald
                        : FriendexColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),

                // Inline Detail Chips (Location, Photos 0/4, Plan)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _InlineChipButton(
                      icon: PixelSprites.pin,
                      label: _locationCtrl.text.trim().isNotEmpty
                          ? _locationCtrl.text.trim().toUpperCase()
                          : 'LOCATION',
                      active: _showLocationInput ||
                          _locationCtrl.text.trim().isNotEmpty,
                      onTap: () => setState(
                          () => _showLocationInput = !_showLocationInput),
                    ),
                    _InlineChipButton(
                      icon: PixelSprites.camera,
                      label: 'PHOTOS ${_attachedPhotos.length}/4',
                      active: _attachedPhotos.isNotEmpty,
                      onTap: () => _pickPhoto(store),
                    ),
                    _InlineChipButton(
                      icon: PixelSprites.bell,
                      label: _planDate != null
                          ? 'PLAN ${_planDate!.month}/${_planDate!.day}'
                          : 'PLAN',
                      active: _showPlanInput || _planDate != null,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _planDate ??
                              DateTime.now().add(const Duration(days: 3)),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() {
                            _planDate = picked;
                            _showPlanInput = true;
                          });
                        }
                      },
                    ),
                  ],
                ),

                if (_showLocationInput) ...[
                  const SizedBox(height: 10),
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
                      controller: _locationCtrl,
                      onChanged: (_) => setState(() {}),
                      style: FriendexText.bodySecondary(),
                      decoration: InputDecoration(
                        hintText: 'Where did you meet? (e.g. Kissa Coffee)',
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

                if (_showPlanInput && _planDate != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: FriendexColors.cardWarm,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: FriendexColors.pixelInk,
                        width: 1.5,
                      ),
                    ),
                    child: TextField(
                      controller: _planCtrl,
                      style: FriendexText.bodySecondary(),
                      decoration: InputDecoration(
                        hintText: 'Plan title / note (optional)...',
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

                const SizedBox(height: 10),

                // Inline Note Input (always ready right inside the card!)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: FriendexColors.screenBg,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: FriendexColors.pixelInk,
                      width: 1.5,
                    ),
                  ),
                  child: TextField(
                    controller: _noteCtrl,
                    minLines: 2,
                    maxLines: 4,
                    style: FriendexText.bodySecondary(),
                    decoration: InputDecoration(
                      hintText:
                          'What mattered? Favorite drink, big week at work, book rec...',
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

                // Attached Photos Row (up to 4) + Save to Phone CTA
                Row(
                  children: [
                    for (int i = 0; i < _attachedPhotos.length; i++) ...[
                      GestureDetector(
                        onTap: () => setState(() => _attachedPhotos.removeAt(i)),
                        child: Stack(
                          children: [
                            MomentPhotoThumb(
                              rawBytes: _attachedPhotos[i],
                              width: 46,
                              height: 46,
                            ),
                            Positioned(
                              right: 2,
                              top: 2,
                              child: Container(
                                color: FriendexColors.pixelInk,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                  vertical: 1,
                                ),
                                child: Text(
                                  'x',
                                  style: FriendexText.badge(
                                    color: FriendexColors.textInverse,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (_attachedPhotos.length < 4) ...[
                      GestureDetector(
                        onTap: () => _pickPhoto(store),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: FriendexColors.screenBg,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: FriendexColors.pixelInk,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('+', style: FriendexText.headingCard()),
                              Text(
                                '${_attachedPhotos.length}/4',
                                style: FriendexText.badge(
                                  color: FriendexColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: WoodPlankButton(
                        label: _saving ? 'SAVING...' : 'SAVE TO PHONE',
                        tone: WoodTone.crimson,
                        expand: true,
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        onPressed:
                            (!canSave || _saving) ? null : () => _handleSave(store),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantPill extends StatelessWidget {
  const _ParticipantPill({
    required this.label,
    required this.bg,
    required this.onRemove,
  });

  final String label;
  final Color bg;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onRemove,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
          ),
          child: Text(label, style: FriendexText.badge()),
        ),
      ),
    );
  }
}

class _InlineChipButton extends StatelessWidget {
  const _InlineChipButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final PixelSpec icon;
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
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: active ? FriendexColors.surfaceTan : FriendexColors.screenBg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: FriendexColors.pixelInk, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelArtWidget(grid: icon.grid, palette: icon.palette, size: 13),
              const SizedBox(width: 5),
              Text(label, style: FriendexText.badge()),
            ],
          ),
        ),
      ),
    );
  }
}
