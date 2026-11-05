# arene_api_client.api.NotificationsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**notificationsControllerInbox**](NotificationsApi.md#notificationscontrollerinbox) | **GET** /notifications | 
[**notificationsControllerMarkAllRead**](NotificationsApi.md#notificationscontrollermarkallread) | **POST** /notifications/read-all | 
[**notificationsControllerMarkRead**](NotificationsApi.md#notificationscontrollermarkread) | **POST** /notifications/{id}/read | 
[**notificationsControllerPreferences**](NotificationsApi.md#notificationscontrollerpreferences) | **GET** /notifications/preferences | 
[**notificationsControllerRegisterToken**](NotificationsApi.md#notificationscontrollerregistertoken) | **POST** /notifications/tokens | 
[**notificationsControllerSetPreference**](NotificationsApi.md#notificationscontrollersetpreference) | **PATCH** /notifications/preferences | 
[**notificationsControllerUnreadCount**](NotificationsApi.md#notificationscontrollerunreadcount) | **GET** /notifications/unread-count | 
[**notificationsControllerUnregisterToken**](NotificationsApi.md#notificationscontrollerunregistertoken) | **DELETE** /notifications/tokens | 


# **notificationsControllerInbox**
> NotificationPageResponse notificationsControllerInbox(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getNotificationsApi();
final num limit = 8.14; // num | 

try {
    final response = api.notificationsControllerInbox(limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->notificationsControllerInbox: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 

### Return type

[**NotificationPageResponse**](NotificationPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **notificationsControllerMarkAllRead**
> NotificationsControllerMarkAllRead200Response notificationsControllerMarkAllRead()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getNotificationsApi();

try {
    final response = api.notificationsControllerMarkAllRead();
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->notificationsControllerMarkAllRead: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NotificationsControllerMarkAllRead200Response**](NotificationsControllerMarkAllRead200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **notificationsControllerMarkRead**
> NotificationsControllerMarkRead200Response notificationsControllerMarkRead(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getNotificationsApi();
final String id = id_example; // String | 

try {
    final response = api.notificationsControllerMarkRead(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->notificationsControllerMarkRead: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**NotificationsControllerMarkRead200Response**](NotificationsControllerMarkRead200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **notificationsControllerPreferences**
> NotificationPreferencesResponse notificationsControllerPreferences()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getNotificationsApi();

try {
    final response = api.notificationsControllerPreferences();
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->notificationsControllerPreferences: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NotificationPreferencesResponse**](NotificationPreferencesResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **notificationsControllerRegisterToken**
> notificationsControllerRegisterToken(registerPushTokenDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getNotificationsApi();
final RegisterPushTokenDto registerPushTokenDto = ; // RegisterPushTokenDto | 

try {
    api.notificationsControllerRegisterToken(registerPushTokenDto);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->notificationsControllerRegisterToken: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **registerPushTokenDto** | [**RegisterPushTokenDto**](RegisterPushTokenDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **notificationsControllerSetPreference**
> notificationsControllerSetPreference(notificationPreferenceDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getNotificationsApi();
final NotificationPreferenceDto notificationPreferenceDto = ; // NotificationPreferenceDto | 

try {
    api.notificationsControllerSetPreference(notificationPreferenceDto);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->notificationsControllerSetPreference: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **notificationPreferenceDto** | [**NotificationPreferenceDto**](NotificationPreferenceDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **notificationsControllerUnreadCount**
> NotificationsControllerUnreadCount200Response notificationsControllerUnreadCount()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getNotificationsApi();

try {
    final response = api.notificationsControllerUnreadCount();
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->notificationsControllerUnreadCount: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NotificationsControllerUnreadCount200Response**](NotificationsControllerUnreadCount200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **notificationsControllerUnregisterToken**
> notificationsControllerUnregisterToken()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getNotificationsApi();

try {
    api.notificationsControllerUnregisterToken();
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->notificationsControllerUnregisterToken: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

