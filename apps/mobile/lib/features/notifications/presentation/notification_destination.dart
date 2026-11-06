class ModerationRejectionNotice {
  const ModerationRejectionNotice({required this.postId, required this.reason});

  final String postId;
  final String reason;

  static ModerationRejectionNotice? fromNotification({
    required String routeId,
    required String body,
  }) {
    const prefix = "Ta publication n'a pas été acceptée : ";
    final separator = routeId.indexOf(':');
    if (separator <= 0 ||
        routeId.substring(0, separator) != 'post' ||
        separator == routeId.length - 1 ||
        !body.startsWith(prefix)) {
      return null;
    }
    final reason = body.substring(prefix.length).trim();
    if (reason.isEmpty) return null;
    return ModerationRejectionNotice(
      postId: routeId.substring(separator + 1),
      reason: reason,
    );
  }
}

String? notificationDestination({
  required String routeType,
  required String routeId,
}) {
  final id = Uri.encodeComponent(routeId);
  if (routeId.isEmpty && routeType != 'challenge') return null;
  return switch (routeType) {
    'duel' => '/duel/$id',
    'profile' => '/createur/$id',
    'post' => '/publication/$id',
    'moderation' => _moderationDestination(routeId),
    'challenge' => '/defis',
    'creator_challenge' => '/defis-createurs',
    'challenge_results' => '/defis/vote/$id',
    'battle' => '/direct/$id',
    'ceremony' => '/ceremonie/$id',
    'verdict_today' => '/verdict',
    _ => null,
  };
}

String? _moderationDestination(String routeId) {
  final separator = routeId.indexOf(':');
  if (separator <= 0 ||
      routeId.substring(0, separator) != 'post' ||
      separator == routeId.length - 1) {
    return null;
  }
  return '/publication-refusee/${Uri.encodeComponent(routeId.substring(separator + 1))}';
}
