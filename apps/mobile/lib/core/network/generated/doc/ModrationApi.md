# arene_api_client.api.ModrationApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**moderationControllerBlock**](ModrationApi.md#moderationcontrollerblock) | **POST** /moderation/blocks/{userId} | 
[**moderationControllerDecide**](ModrationApi.md#moderationcontrollerdecide) | **POST** /moderation/reports/{id}/decision | 
[**moderationControllerListBlocks**](ModrationApi.md#moderationcontrollerlistblocks) | **GET** /moderation/blocks | 
[**moderationControllerReport**](ModrationApi.md#moderationcontrollerreport) | **POST** /moderation/reports | 
[**moderationControllerReports**](ModrationApi.md#moderationcontrollerreports) | **GET** /moderation/reports | 
[**moderationControllerUnblock**](ModrationApi.md#moderationcontrollerunblock) | **POST** /moderation/blocks/{userId}/unblock | 


# **moderationControllerBlock**
> moderationControllerBlock(userId)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getModrationApi();
final String userId = userId_example; // String | 

try {
    api.moderationControllerBlock(userId);
} on DioException catch (e) {
    print('Exception when calling ModrationApi->moderationControllerBlock: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationControllerDecide**
> moderationControllerDecide(id, moderationDecisionDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getModrationApi();
final String id = id_example; // String | 
final ModerationDecisionDto moderationDecisionDto = ; // ModerationDecisionDto | 

try {
    api.moderationControllerDecide(id, moderationDecisionDto);
} on DioException catch (e) {
    print('Exception when calling ModrationApi->moderationControllerDecide: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **moderationDecisionDto** | [**ModerationDecisionDto**](ModerationDecisionDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationControllerListBlocks**
> List<BlockResponse> moderationControllerListBlocks()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getModrationApi();

try {
    final response = api.moderationControllerListBlocks();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ModrationApi->moderationControllerListBlocks: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;BlockResponse&gt;**](BlockResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationControllerReport**
> moderationControllerReport(createReportDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getModrationApi();
final CreateReportDto createReportDto = ; // CreateReportDto | 

try {
    api.moderationControllerReport(createReportDto);
} on DioException catch (e) {
    print('Exception when calling ModrationApi->moderationControllerReport: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createReportDto** | [**CreateReportDto**](CreateReportDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationControllerReports**
> moderationControllerReports(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getModrationApi();
final num limit = 8.14; // num | 

try {
    api.moderationControllerReports(limit);
} on DioException catch (e) {
    print('Exception when calling ModrationApi->moderationControllerReports: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moderationControllerUnblock**
> moderationControllerUnblock(userId)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getModrationApi();
final String userId = userId_example; // String | 

try {
    api.moderationControllerUnblock(userId);
} on DioException catch (e) {
    print('Exception when calling ModrationApi->moderationControllerUnblock: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

