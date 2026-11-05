import '../../../core/design/arene_palette.dart';

import 'dart:async';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/settings/gift_sounds_preference.dart';
import '../../../core/widgets/arene_card.dart';
import '../../auth/auth_session_provider.dart';
import '../notifications_provider.dart';
import '../push_notifications.dart';
import 'notification_destination.dart';

enum _NotificationFilter { all, duels, communities, system }

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  var _selectedFilter = _NotificationFilter.all;

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(notificationInboxProvider);
    final data = inbox.asData?.value;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Notifications'),
        titleTextStyle: AreneText.titleLarge.copyWith(
          fontFamily: AreneText.family,
          color: context.palette.text,
        ),
        actions: [
          if (data?.hasUnread == true)
            IconButton(
              tooltip: 'Tout marquer comme lu',
              onPressed: data!.isMarkingAllRead ? null : _markAllRead,
              icon: data.isMarkingAllRead
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.done_all),
            ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space12,
              ),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Toutes',
                    value: _NotificationFilter.all,
                    selected: _selectedFilter,
                    onSelected: _select,
                  ),
                  _FilterChip(
                    label: 'Duels',
                    value: _NotificationFilter.duels,
                    selected: _selectedFilter,
                    onSelected: _select,
                  ),
                  _FilterChip(
                    label: 'Communautés',
                    value: _NotificationFilter.communities,
                    selected: _selectedFilter,
                    onSelected: _select,
                  ),
                  _FilterChip(
                    label: 'Système',
                    value: _NotificationFilter.system,
                    selected: _selectedFilter,
                    onSelected: _select,
                  ),
                ],
              ),
            ),
          ),
          _NotificationPreferencesSection(
            onGiftSoundsChanged: _setGiftSoundsEnabled,
          ),
          Expanded(
            child: inbox.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _ErrorState(
                message: _errorMessage(error),
                onRetry: () =>
                    ref.read(notificationInboxProvider.notifier).retry(),
              ),
              data: _buildInbox,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInbox(NotificationInboxState state) {
    final notifications = state.items;
    final extraRows =
        (state.nextCursor == null ? 0 : 1) +
        (state.loadMoreError == null ? 0 : 1);
    final visibleCount = notifications.isEmpty ? 1 : notifications.length;
    final emptyMessage = state.items.isEmpty
        ? 'Rien de neuf pour l’instant.'
        : 'Aucune notification dans cette catégorie.';
    return Column(
      children: [
        if (state.actionError case final error?)
          _InlineError(message: areneErrorMessage(error)),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AreneTokens.space12),
            itemCount: visibleCount + extraRows,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AreneTokens.space8),
            itemBuilder: (context, index) {
              if (index < visibleCount) {
                if (notifications.isEmpty) {
                  return _EmptyState(message: emptyMessage);
                }
                final notification = notifications[index];
                return _NotificationRow(
                  notification: notification,
                  isRead:
                      notification.readAt != null ||
                      state.locallyReadIds.contains(notification.id),
                  onTap: () => unawaited(_open(notification)),
                );
              }
              if (state.loadMoreError != null && index == visibleCount) {
                return _LoadMoreError(
                  message: state.loadMoreError!,
                  onRetry: _loadMore,
                );
              }
              return _LoadMoreButton(
                isLoading: state.isLoadingMore,
                onPressed: _loadMore,
              );
            },
          ),
        ),
      ],
    );
  }

  void _select(_NotificationFilter filter) {
    setState(() => _selectedFilter = filter);
    unawaited(
      ref.read(notificationInboxProvider.notifier).setFilter(switch (filter) {
        _NotificationFilter.all => 'all',
        _NotificationFilter.duels => 'duels',
        _NotificationFilter.communities => 'communities',
        _NotificationFilter.system => 'system',
      }),
    );
  }

  Future<void> _open(NotificationResponse notification) async {
    final destination = notificationDestination(
      routeType: notification.routeType,
      routeId: notification.routeId,
    );
    if (destination == null) {
      _showMessage('Cette destination n’est pas disponible.');
      return;
    }
    final marked = await ref
        .read(notificationInboxProvider.notifier)
        .markRead(notification.id);
    if (!mounted) return;
    if (!marked) {
      _showMessage(
        ref.read(notificationInboxProvider).asData?.value.actionError ??
            'Impossible de marquer cette notification comme lue.',
      );
      return;
    }
    ref.invalidate(notificationUnreadCountProvider);
    final rejection = notification.routeType == 'moderation'
        ? ModerationRejectionNotice.fromNotification(
            routeId: notification.routeId,
            body: notification.body,
          )
        : null;
    context.push(destination, extra: rejection);
  }

  Future<void> _markAllRead() async {
    final marked = await ref
        .read(notificationInboxProvider.notifier)
        .markAllRead();
    if (!mounted) return;
    if (marked) {
      ref.invalidate(notificationUnreadCountProvider);
      return;
    }
    _showMessage(
      areneErrorMessage(
        ref.read(notificationInboxProvider).asData?.value.actionError ??
            'Une erreur est survenue. Réessaie.',
      ),
    );
  }

  Future<void> _loadMore() =>
      ref.read(notificationInboxProvider.notifier).loadMore();

  Future<void> _setGiftSoundsEnabled(bool enabled) async {
    try {
      await ref.read(giftSoundsEnabledProvider.notifier).setEnabled(enabled);
    } on Exception catch (error, stackTrace) {
      if (!mounted) return;
      debugPrint('Échec du réglage des sons : $error\n$stackTrace');
      _showMessage(areneErrorMessage(error));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final _NotificationFilter value;
  final _NotificationFilter selected;
  final ValueChanged<_NotificationFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selected;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space2),
        child: InkWell(
          borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
          onTap: () => onSelected(value),
          child: Container(
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? context.palette.activeTabBackground
                  : context.palette.card,
              border: Border.all(
                color: isSelected
                    ? context.palette.activeTabBackground
                    : context.palette.line,
              ),
              borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? context.palette.activeTabForeground
                      : context.palette.text,
                  fontWeight: isSelected ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.notification,
    required this.isRead,
    required this.onTap,
  });

  final NotificationResponse notification;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        onTap: onTap,
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: context.palette.cardRelief,
              child: notification.sourceAvatarUrl == null
                  ? Icon(
                      _notificationIcon(notification.category),
                      color: AreneColors.action,
                    )
                  : ClipOval(
                      child: Image.network(
                        notification.sourceAvatarUrl!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          _notificationIcon(notification.category),
                          color: AreneColors.action,
                        ),
                      ),
                    ),
            ),
            const SizedBox(width: AreneTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: isRead ? null : FontWeight.bold),
                  ),
                  const SizedBox(height: AreneTokens.space4),
                  if (notification.sourceUserName != null &&
                      notification.sourceUserName!.isNotEmpty) ...[
                    Text(
                      notification.sourceUserName!,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: context.palette.secondaryText),
                    ),
                    const SizedBox(height: AreneTokens.space4),
                  ],
                  Text(
                    notification.body,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AreneTokens.space4),
                  Text(
                    _timeLabel(notification.createdAt),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.palette.secondaryText),
                  ),
                ],
              ),
            ),
            if (!isRead) ...[
              const SizedBox(width: AreneTokens.space8),
              const Icon(Icons.circle, size: 9, color: AreneColors.action),
            ],
            Icon(Icons.chevron_right, color: context.palette.secondaryText),
          ],
        ),
      ),
    );
  }
}

class _NotificationPreferencesSection extends ConsumerWidget {
  const _NotificationPreferencesSection({required this.onGiftSoundsChanged});

  final ValueChanged<bool> onGiftSoundsChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(notificationPreferencesProvider);
    final registration = ref.watch(pushRegistrationProvider);
    final giftSounds = ref.watch(giftSoundsEnabledProvider);
    final userId = ref.watch(authSessionProvider).user?.id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space12),
      child: AreneCard(
        padding: EdgeInsets.zero,
        child: Material(
          color: context.palette.card,
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          child: ExpansionTile(
            leading: const Icon(Icons.tune),
            title: const Text('Préférences de notifications'),
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.volume_up_outlined),
                title: const Text('Cris des cadeaux'),
                subtitle: Text(
                  giftSounds.when(
                    data: (enabled) => enabled
                        ? 'Sons et annonce vocale pendant les directs'
                        : 'Sons et annonce vocale coupés',
                    loading: () => 'Chargement du réglage…',
                    error: (_, _) => 'Réglage momentanément indisponible',
                  ),
                ),
                value: giftSounds.asData?.value ?? false,
                onChanged: giftSounds.hasValue ? onGiftSoundsChanged : null,
              ),
              if (giftSounds.hasError)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => ref.invalidate(giftSoundsEnabledProvider),
                    child: const Text('Réessayer'),
                  ),
                ),
              SwitchListTile(
                title: const Text('Notifications sur ce téléphone'),
                subtitle: Text(
                  userId == null
                      ? 'Connecte-toi pour activer les notifications.'
                      : 'Reçois les alertes choisies même quand l’application est fermée.',
                ),
                value: registration.isEnabled,
                onChanged: userId == null || registration.isBusy
                    ? null
                    : (enabled) => unawaited(
                        enabled
                            ? ref
                                  .read(pushRegistrationProvider.notifier)
                                  .enableForUser(userId)
                            : ref
                                  .read(pushRegistrationProvider.notifier)
                                  .disableForUser(userId),
                      ),
                secondary: registration.isBusy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
              ),
              if (registration.errorMessage case final error?)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space16,
                  ),
                  child: _InlineError(message: error),
                ),
              preferences.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AreneTokens.space16),
                  child: CircularProgressIndicator(),
                ),
                error: (error, stackTrace) => _PreferenceError(
                  message: _errorMessage(error),
                  onRetry: () => ref
                      .read(notificationPreferencesProvider.notifier)
                      .retry(),
                ),
                data: (state) => Column(
                  children: [
                    if (state.errorMessage case final error?)
                      _InlineError(message: error),
                    for (final preference in state.items)
                      SwitchListTile(
                        title: Text(_preferenceLabel(preference.category)),
                        value: preference.pushEnabled,
                        onChanged: state.savingCategory == null
                            ? (enabled) => unawaited(
                                ref
                                    .read(
                                      notificationPreferencesProvider.notifier,
                                    )
                                    .setPreference(
                                      category: preference.category,
                                      pushEnabled: enabled,
                                    ),
                              )
                            : null,
                        secondary: state.savingCategory == preference.category
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : null,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AreneTokens.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AreneTokens.space12),
          FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
        ],
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(padding: const EdgeInsets.all(24), child: Text(message)),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AreneTokens.space12),
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: AreneColors.error),
    ),
  );
}

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const CircularProgressIndicator()
          : const Text('Charger la suite'),
    ),
  );
}

class _LoadMoreError extends StatelessWidget {
  const _LoadMoreError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _InlineError(message: message),
      TextButton(onPressed: onRetry, child: const Text('Réessayer')),
    ],
  );
}

class _PreferenceError extends StatelessWidget {
  const _PreferenceError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _InlineError(message: message),
      TextButton(onPressed: onRetry, child: const Text('Réessayer')),
    ],
  );
}

String _errorMessage(Object error) => areneErrorMessage(error);

String _preferenceLabel(String category) => switch (category) {
  'duel_verdict' => 'Verdict des duels',
  'decisive_vote' => 'Voix décisive',
  'badge' => 'Badges',
  'challenge' => 'Défis',
  'follow' => 'Abonnements',
  'comment' => 'Commentaires',
  'live' => 'Directs',
  'moderation' => 'Modération',
  _ => category,
};

IconData _notificationIcon(NotificationResponseCategoryEnum category) =>
    switch (category) {
      NotificationResponseCategoryEnum.duelVerdict =>
        Icons.emoji_events_outlined,
      NotificationResponseCategoryEnum.decisiveVote => Icons.bolt,
      NotificationResponseCategoryEnum.badge => Icons.military_tech_outlined,
      NotificationResponseCategoryEnum.challenge => Icons.groups_outlined,
      NotificationResponseCategoryEnum.follow => Icons.person_add_alt_1,
      NotificationResponseCategoryEnum.comment => Icons.chat_bubble_outline,
      NotificationResponseCategoryEnum.live => Icons.play_circle_outline,
      NotificationResponseCategoryEnum.moderation => Icons.shield_outlined,
    };

String _timeLabel(DateTime createdAt) {
  final elapsed = DateTime.now().difference(createdAt);
  if (elapsed.isNegative || elapsed.inMinutes < 1) return 'À l’instant';
  if (elapsed.inHours < 1) return 'Il y a ${elapsed.inMinutes} min';
  if (elapsed.inDays < 1) return 'Il y a ${elapsed.inHours} h';
  if (elapsed.inDays < 7) return 'Il y a ${elapsed.inDays} j';
  return 'Le ${createdAt.toLocal().day}/${createdAt.toLocal().month}';
}
