import 'package:arene_api_client/arene_api_client.dart'
    show PublicLiveBattleResponse, PublicUpcomingBattleResponse;

import '../../../core/network/arene_network_client.dart';

class LiveAnnouncements {
  const LiveAnnouncements({required this.live, required this.upcoming});

  final List<PublicLiveBattleResponse> live;
  final List<PublicUpcomingBattleResponse> upcoming;
}

class LiveAnnouncementsRepository {
  const LiveAnnouncementsRepository(this.client);

  final Future<AreneNetworkClient> client;

  Future<LiveAnnouncements> load() async {
    final apiClient = await client;
    try {
      final api = apiClient.api.getBataillesApi();
      final liveResponse = await api.battlesControllerListLive();
      final upcomingResponse = await api.battlesControllerListUpcoming();
      final live = liveResponse.data;
      final upcoming = upcomingResponse.data;
      if (live == null || upcoming == null) {
        throw StateError('Le serveur n’a pas fourni les annonces de directs.');
      }
      return LiveAnnouncements(live: live, upcoming: upcoming);
    } on Exception catch (error) {
      throw LiveAnnouncementsException(
        'Impossible de charger les annonces de directs : $error',
      );
    }
  }
}

class LiveAnnouncementsException implements Exception {
  const LiveAnnouncementsException(this.message);

  final String message;

  @override
  String toString() => message;
}
