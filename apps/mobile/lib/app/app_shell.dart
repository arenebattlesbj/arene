import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/arene_bottom_bar.dart';
import '../core/state/home_refresh.dart';
import '../features/challenges/presentation/challenge_providers.dart';
import '../features/duels/presentation/feed_controller.dart';

class AreneShell extends ConsumerWidget {
  const AreneShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newItemsCount = ref.watch(feedControllerProvider).state.newItemsCount;
    // Navigation at the top, like Facebook (founder's choice, 7 Nov. 2026).
    final tabs = AreneTopTabs(
      currentIndex: navigationShell.currentIndex,
      homeNewCount: newItemsCount,
      onDestinationSelected: (index) {
        if (index == 2) ref.invalidate(dailyChallengesProvider);
        if (index == 0 && navigationShell.currentIndex == 0) {
          final request = ref.read(homeRefreshRequestProvider);
          ref.read(homeRefreshRequestProvider.notifier).state = request + 1;
          return;
        }
        navigationShell.goBranch(index);
      },
      onPublish: () => context.push('/publier'),
    );
    return Scaffold(
      body: Column(
        children: [
          tabs,
          Expanded(
            // The tabs already take the status bar: pages must not add it again.
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: navigationShell,
            ),
          ),
        ],
      ),
    );
  }
}
