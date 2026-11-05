# arene_api_client.api.FilPourToiApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**feedControllerPage**](FilPourToiApi.md#feedcontrollerpage) | **GET** /feed | 
[**feedControllerRecordViews**](FilPourToiApi.md#feedcontrollerrecordviews) | **POST** /feed/views | 


# **feedControllerPage**
> FeedPageResponse feedControllerPage(limit, mode, cursor)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getFilPourToiApi();
final num limit = 8.14; // num | 
final String mode = mode_example; // String | 
final String cursor = cursor_example; // String | 

try {
    final response = api.feedControllerPage(limit, mode, cursor);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FilPourToiApi->feedControllerPage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 
 **mode** | **String**|  | [optional] 
 **cursor** | **String**|  | [optional] 

### Return type

[**FeedPageResponse**](FeedPageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **feedControllerRecordViews**
> FeedControllerRecordViews200Response feedControllerRecordViews(idempotencyKey, body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getFilPourToiApi();
final String idempotencyKey = idempotencyKey_example; // String | 
final Object body = Object; // Object | 

try {
    final response = api.feedControllerRecordViews(idempotencyKey, body);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FilPourToiApi->feedControllerRecordViews: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **body** | **Object**|  | 

### Return type

[**FeedControllerRecordViews200Response**](FeedControllerRecordViews200Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

