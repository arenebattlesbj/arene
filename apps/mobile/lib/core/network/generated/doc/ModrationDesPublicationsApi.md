# arene_api_client.api.ModrationDesPublicationsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**postsModerationControllerModerate**](ModrationDesPublicationsApi.md#postsmoderationcontrollermoderate) | **POST** /posts/moderation/{kind}/{id} | 
[**postsModerationControllerQueue**](ModrationDesPublicationsApi.md#postsmoderationcontrollerqueue) | **GET** /posts/moderation/{kind} | 


# **postsModerationControllerModerate**
> postsModerationControllerModerate(kind, id, moderateContentDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getModrationDesPublicationsApi();
final String kind = kind_example; // String | 
final String id = id_example; // String | 
final ModerateContentDto moderateContentDto = ; // ModerateContentDto | 

try {
    api.postsModerationControllerModerate(kind, id, moderateContentDto);
} on DioException catch (e) {
    print('Exception when calling ModrationDesPublicationsApi->postsModerationControllerModerate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | **String**|  | 
 **id** | **String**|  | 
 **moderateContentDto** | [**ModerateContentDto**](ModerateContentDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsModerationControllerQueue**
> postsModerationControllerQueue(kind, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getModrationDesPublicationsApi();
final String kind = kind_example; // String | 
final num limit = 8.14; // num | 

try {
    api.postsModerationControllerQueue(kind, limit);
} on DioException catch (e) {
    print('Exception when calling ModrationDesPublicationsApi->postsModerationControllerQueue: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **kind** | **String**|  | 
 **limit** | **num**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

