# arene_api_client.api.RgieMdiasDesCrateursApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**regieCreatorMediaControllerList**](RgieMdiasDesCrateursApi.md#regiecreatormediacontrollerlist) | **GET** /regie/createurs/{id}/medias | 


# **regieCreatorMediaControllerList**
> regieCreatorMediaControllerList(id, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieMdiasDesCrateursApi();
final String id = id_example; // String | 
final num limit = 8.14; // num | 

try {
    api.regieCreatorMediaControllerList(id, limit);
} on DioException catch (e) {
    print('Exception when calling RgieMdiasDesCrateursApi->regieCreatorMediaControllerList: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **limit** | **num**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

