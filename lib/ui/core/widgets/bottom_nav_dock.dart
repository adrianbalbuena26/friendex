import 'package:flutter/material.dart';
import '../theme/friendex_theme.dart';
import 'pixel_art.dart';

enum FriendexTab { home, people, timeline, personal }

/// Flat 2D 4-tab retro pixel bottom navigation bar (48px+ touch targets, zero shadows).
class BottomNavDock extends StatelessWidget {
  const BottomNavDock({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
  });

  final FriendexTab activeTab;
  final ValueChanged<FriendexTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: FriendexColors.cardWarm,
        border: Border(
          top: BorderSide(color: FriendexColors.pixelInk, width: 2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
          child: Row(
            children: [
              _NavItem(
                label: 'HOME',
                icon: PixelSprites.navHome,
                isActive: activeTab == FriendexTab.home,
                onTap: () => onTabSelected(FriendexTab.home),
              ),
              const SizedBox(width: 6),
              _NavItem(
                label: 'FRIENDS',
                icon: PixelSprites.navPeople,
                isActive: activeTab == FriendexTab.people,
                onTap: () => onTabSelected(FriendexTab.people),
              ),
              const SizedBox(width: 6),
              _NavItem(
                label: 'TIMELINE',
                icon: PixelSprites.navTimeline,
                isActive: activeTab == FriendexTab.timeline,
                onTap: () => onTabSelected(FriendexTab.timeline),
              ),
              const SizedBox(width: 6),
              _NavItem(
                label: 'PERSONAL',
                icon: PixelSprites.scroll,
                isActive: activeTab == FriendexTab.personal,
                onTap: () => onTabSelected(FriendexTab.personal),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final PixelSpec icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: isActive,
        label: label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: isActive ? FriendexColors.card : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: isActive
                    ? Border.all(color: FriendexColors.pixelInk, width: 2)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PixelArtWidget(
                    grid: icon.grid,
                    palette: icon.palette,
                    width: 20,
                    height: 16,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FriendexText.badge(
                      color: isActive
                          ? FriendexColors.textCrimson
                          : FriendexColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
