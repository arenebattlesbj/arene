# arene_api_client.api.FilPourToiApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**feedControllerPage**](FilPourToiApi.md#feedcontrollerpage) | **GET** /feed | 


# **feedControllerPage**
> FeedPageResponse feedControllerPage(limit, cursor)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getFilPourToiApi();
final num limit = 8.14; // num | 
final String cursor = cursor_example; // String | 

try {
    final response = api.feedControllerPage(limit, cursor);
    print(response);
} on DioException catch (e) {
    print('Exception when calling FilPourToiApi->feedControllerPage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 
 **cursor** | **String**|  | [optional] 

### Return type

[**FeedPageResponse**](FeedPageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

