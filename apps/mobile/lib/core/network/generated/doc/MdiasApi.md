# arene_api_client.api.MdiasApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**mediaControllerComplete**](MdiasApi.md#mediacontrollercomplete) | **POST** /media/{id}/complete | 
[**mediaControllerCreateUpload**](MdiasApi.md#mediacontrollercreateupload) | **POST** /media/uploads | 
[**mediaControllerModerate**](MdiasApi.md#mediacontrollermoderate) | **POST** /media/{id}/moderation | 
[**mediaControllerModerationPreview**](MdiasApi.md#mediacontrollermoderationpreview) | **GET** /media/{id}/moderation-preview | 
[**mediaControllerModerationQueue**](MdiasApi.md#mediacontrollermoderationqueue) | **GET** /media/moderation-queue | 
[**mediaControllerStatus**](MdiasApi.md#mediacontrollerstatus) | **GET** /media/{id} | 


# **mediaControllerComplete**
> CompleteUploadResponse mediaControllerComplete(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getMdiasApi();
final String id = id_example; // String | 

try {
    final response = api.mediaControllerComplete(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MdiasApi->mediaControllerComplete: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**CompleteUploadResponse**](CompleteUploadResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mediaControllerCreateUpload**
> UploadUrlResponse mediaControllerCreateUpload(idempotencyKey, createMediaDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getMdiasApi();
final String idempotencyKey = idempotencyKey_example; // String | 
final CreateMediaDto createMediaDto = ; // CreateMediaDto | 

try {
    final response = api.mediaControllerCreateUpload(idempotencyKey, createMediaDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MdiasApi->mediaControllerCreateUpload: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createMediaDto** | [**CreateMediaDto**](CreateMediaDto.md)|  | 

### Return type

[**UploadUrlResponse**](UploadUrlResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mediaControllerModerate**
> MediaStatusResponse mediaControllerModerate(id, moderateMediaDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getMdiasApi();
final String id = id_example; // String | 
final ModerateMediaDto moderateMediaDto = ; // ModerateMediaDto | 

try {
    final response = api.mediaControllerModerate(id, moderateMediaDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MdiasApi->mediaControllerModerate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **moderateMediaDto** | [**ModerateMediaDto**](ModerateMediaDto.md)|  | 

### Return type

[**MediaStatusResponse**](MediaStatusResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mediaControllerModerationPreview**
> ModerationPreviewResponse mediaControllerModerationPreview(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getMdiasApi();
final String id = id_example; // String | 

try {
    final response = api.mediaControllerModerationPreview(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MdiasApi->mediaControllerModerationPreview: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**ModerationPreviewResponse**](ModerationPreviewResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mediaControllerModerationQueue**
> ModerationQueueResponse mediaControllerModerationQueue(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getMdiasApi();
final num limit = 8.14; // num | 

try {
    final response = api.mediaControllerModerationQueue(limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MdiasApi->mediaControllerModerationQueue: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 

### Return type

[**ModerationQueueResponse**](ModerationQueueResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **mediaControllerStatus**
> MediaStatusResponse mediaControllerStatus(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getMdiasApi();
final String id = id_example; // String | 

try {
    final response = api.mediaControllerStatus(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling MdiasApi->mediaControllerStatus: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**MediaStatusResponse**](MediaStatusResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

