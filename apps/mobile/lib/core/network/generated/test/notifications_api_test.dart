import 'package:test/test.dart';
import 'package:arene_api_client/arene_api_client.dart';


/// tests for NotificationsApi
void main() {
  final instance = AreneApiClient().getNotificationsApi();

  group(NotificationsApi, () {
    //Future<NotificationPageResponse> notificationsControllerInbox(num limit) async
    test('test notificationsControllerInbox', () async {
      // TODO
    });

    //Future<NotificationsControllerMarkAllRead200Response> notificationsControllerMarkAllRead() async
    test('test notificationsControllerMarkAllRead', () async {
      // TODO
    });

    //Future<NotificationsControllerMarkRead200Response> notificationsControllerMarkRead(String id) async
    test('test notificationsControllerMarkRead', () async {
      // TODO
    });

    //Future<NotificationPreferencesResponse> notificationsControllerPreferences() async
    test('test notificationsControllerPreferences', () async {
      // TODO
    });

    //Future notificationsControllerRegisterToken(RegisterPushTokenDto registerPushTokenDto) async
    test('test notificationsControllerRegisterToken', () async {
      // TODO
    });

    //Future notificationsControllerSetPreference(NotificationPreferenceDto notificationPreferenceDto) async
    test('test notificationsControllerSetPreference', () async {
      // TODO
    });

    //Future notificationsControllerUnregisterToken() async
    test('test notificationsControllerUnregisterToken', () async {
      // TODO
    });

  });
}
