import 'package:flutter/material.dart';

import 'ui/core/state/friendex_store.dart';
import 'ui/core/theme/friendex_theme.dart';
import 'ui/core/widgets/bottom_nav_dock.dart';
import 'ui/core/widgets/pixel_wood_frame.dart';
import 'ui/core/widgets/pokedex_header.dart';
import 'ui/core/widgets/sky_scaffold.dart';
import 'ui/features/capture/save_moment_sheet.dart';
import 'ui/features/home/home_screen.dart';
import 'ui/features/people/group_detail_screen.dart';
import 'ui/features/people/people_list_screen.dart';
import 'ui/features/people/person_detail_screen.dart';
import 'ui/features/personal/personal_screen.dart';
import 'ui/features/recap/month_recap_screen.dart';
import 'ui/features/timeline/timeline_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FriendexApp());
}

class FriendexApp extends StatefulWidget {
  const FriendexApp({super.key, this.store});

  final FriendexStore? store;

  @override
  State<FriendexApp> createState() => _FriendexAppState();
}

class _FriendexAppState extends State<FriendexApp> {
  late final FriendexStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? FriendexStore();
    if (!_store.isReady) {
      _store.initialize();
    }
  }

  @override
  void dispose() {
    if (widget.store == null) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FriendexScope(
      store: _store,
      child: MaterialApp(
        title: 'Friendex',
        debugShowCheckedModeBanner: false,
        theme: buildFriendexTheme(),
        home: const _FriendexShell(),
      ),
    );
  }
}

class _FriendexShell extends StatefulWidget {
  const _FriendexShell();

  @override
  State<_FriendexShell> createState() => _FriendexShellState();
}

class _FriendexShellState extends State<_FriendexShell> {
  FriendexTab _activeTab = FriendexTab.home;

  void _openQuickCapture({String? initialPersonId, String? initialGroupId}) {
    Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => SaveMomentScreen(
          initialPersonId: initialPersonId,
          initialGroupId: initialGroupId,
        ),
      ),
    );
  }

  void _openPersonDetail(String personId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PersonDetailScreen(
          personId: personId,
          onLogMomentForPerson: (pid) =>
              _openQuickCapture(initialPersonId: pid),
          onOpenGroup: _openGroupDetail,
          onSwitchTab: (tab) => setState(() => _activeTab = tab),
        ),
      ),
    );
  }

  void _openGroupDetail(String groupId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => GroupDetailScreen(
          groupId: groupId,
          onOpenPerson: _openPersonDetail,
          onLogMomentForGroup: (gid) => _openQuickCapture(initialGroupId: gid),
          onSwitchTab: (tab) => setState(() => _activeTab = tab),
        ),
      ),
    );
  }

  void _openMonthRecap() {
    final now = DateTime.now();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MonthRecapScreen(
          initialYear: now.year,
          initialMonth: now.month,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = FriendexScope.of(context);

    if (!store.isReady) {
      return SkyScaffold(
        header: const PokedexHeader.home(onZipPressed: null),
        body: Center(
          child: PixelWoodFrame(
            child: Text('LOADING FRIENDEX...', style: FriendexText.headingCard()),
          ),
        ),
      );
    }

    return SkyScaffold(
      header: PokedexHeader.home(
        onZipPressed: () => showZipBackupModal(context),
      ),
      bottomBar: BottomNavDock(
        activeTab: _activeTab,
        onTabSelected: (tab) => setState(() => _activeTab = tab),
      ),
      body: IndexedStack(
        index: _activeTab.index,
        children: [
          HomeScreen(
            onOpenPerson: _openPersonDetail,
            onOpenGroup: _openGroupDetail,
            onOpenPeopleTab: () => setState(() => _activeTab = FriendexTab.people),
            onOpenTimelineTab: () =>
                setState(() => _activeTab = FriendexTab.timeline),
            onOpenMonthRecap: _openMonthRecap,
            onOpenQuickCapture: () => _openQuickCapture(),
          ),
          PeopleListScreen(
            onOpenPerson: _openPersonDetail,
            onOpenGroup: _openGroupDetail,
            onOpenQuickCapture: () => _openQuickCapture(),
          ),
          TimelineScreen(
            onOpenPerson: _openPersonDetail,
            onOpenGroup: _openGroupDetail,
            onOpenMonthRecap: _openMonthRecap,
            onOpenQuickCapture: () => _openQuickCapture(),
          ),
          const PersonalScreen(),
        ],
      ),
    );
  }
}
