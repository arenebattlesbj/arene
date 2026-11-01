# arene_api_client.api.StoriesApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**storiesControllerCreate**](StoriesApi.md#storiescontrollercreate) | **POST** /stories | 
[**storiesControllerGet**](StoriesApi.md#storiescontrollerget) | **GET** /stories/{id} | 
[**storiesControllerList**](StoriesApi.md#storiescontrollerlist) | **GET** /stories | 
[**storiesControllerReact**](StoriesApi.md#storiescontrollerreact) | **POST** /stories/{id}/reactions | 
[**storiesControllerView**](StoriesApi.md#storiescontrollerview) | **POST** /stories/{id}/view | 
[**storiesControllerWithdraw**](StoriesApi.md#storiescontrollerwithdraw) | **DELETE** /stories/{id} | 
[**storiesControllerWithdrawComment**](StoriesApi.md#storiescontrollerwithdrawcomment) | **DELETE** /stories/comments/{id} | 


# **storiesControllerCreate**
> StoryResponse storiesControllerCreate(idempotencyKey, createStoryDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getStoriesApi();
final String idempotencyKey = idempotencyKey_example; // String | 
final CreateStoryDto createStoryDto = ; // CreateStoryDto | 

try {
    final response = api.storiesControllerCreate(idempotencyKey, createStoryDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling StoriesApi->storiesControllerCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createStoryDto** | [**CreateStoryDto**](CreateStoryDto.md)|  | 

### Return type

[**StoryResponse**](StoryResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **storiesControllerGet**
> StoryResponse storiesControllerGet(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getStoriesApi();
final String id = id_example; // String | 

try {
    final response = api.storiesControllerGet(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling StoriesApi->storiesControllerGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**StoryResponse**](StoryResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **storiesControllerList**
> StoryPageResponse storiesControllerList(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getStoriesApi();
final num limit = 8.14; // num | 

try {
    final response = api.storiesControllerList(limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling StoriesApi->storiesControllerList: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 

### Return type

[**StoryPageResponse**](StoryPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **storiesControllerReact**
> storiesControllerReact(id, storyReactionDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getStoriesApi();
final String id = id_example; // String | 
final StoryReactionDto storyReactionDto = ; // StoryReactionDto | 

try {
    api.storiesControllerReact(id, storyReactionDto);
} on DioException catch (e) {
    print('Exception when calling StoriesApi->storiesControllerReact: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **storyReactionDto** | [**StoryReactionDto**](StoryReactionDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **storiesControllerView**
> storiesControllerView(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getStoriesApi();
final String id = id_example; // String | 

try {
    api.storiesControllerView(id);
} on DioException catch (e) {
    print('Exception when calling StoriesApi->storiesControllerView: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **storiesControllerWithdraw**
> storiesControllerWithdraw(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getStoriesApi();
final String id = id_example; // String | 

try {
    api.storiesControllerWithdraw(id);
} on DioException catch (e) {
    print('Exception when calling StoriesApi->storiesControllerWithdraw: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **storiesControllerWithdrawComment**
> storiesControllerWithdrawComment(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getStoriesApi();
final String id = id_example; // String | 

try {
    api.storiesControllerWithdrawComment(id);
} on DioException catch (e) {
    print('Exception when calling StoriesApi->storiesControllerWithdrawComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

