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
    'challenge' => '/defis',
    'battle' => '/direct/$id',
    _ => null,
  };
}
