import 'package:flutter/material.dart';
import '../theme/friendex_theme.dart';

/// Responsive handheld Pokédex shell wrapping the pixel sky & meadow backdrop.
/// On mobile PWA viewports it fills edge-to-edge; on desktop browsers it frames
/// cleanly as a centered 430px retro handheld unit.
class SkyScaffold extends StatelessWidget {
  const SkyScaffold({
    super.key,
    required this.header,
    required this.body,
    this.bottomBar,
    this.floatingAction,
  });

  final Widget header;
  final Widget body;
  final Widget? bottomBar;
  final Widget? floatingAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FriendexColors.desktopBackdrop,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktopFrame = constraints.maxWidth > 480;
          final content = Stack(
            children: [
              // Unified pixel sky, matching clouds, ocean & bottom meadow background
              const Positioned.fill(
                child: Image(
                  image: AssetImage('assets/images/bg_sky_meadow.jpg'),
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              Column(
                children: [
                  header,
                  Expanded(child: body),
                  if (bottomBar != null) bottomBar!,
                ],
              ),
              if (floatingAction != null)
                Positioned(
                  right: 16,
                  bottom: bottomBar != null ? 86 : 18,
                  child: floatingAction!,
                ),
            ],
          );

          if (!isDesktopFrame) {
            return content;
          }

          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              child: Container(
                width: 420,
                constraints: const BoxConstraints(maxHeight: 900),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: FriendexColors.pixelInk,
                    width: 4,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: content,
              ),
            ),
          );
        },
      ),
    );
  }
}
