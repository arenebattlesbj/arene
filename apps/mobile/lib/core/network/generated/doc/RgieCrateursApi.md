# arene_api_client.api.RgieCrateursApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**regieCreatorsControllerList**](RgieCrateursApi.md#regiecreatorscontrollerlist) | **GET** /regie/createurs | 


# **regieCreatorsControllerList**
> regieCreatorsControllerList(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieCrateursApi();
final num limit = 8.14; // num | 

try {
    api.regieCreatorsControllerList(limit);
} on DioException catch (e) {
    print('Exception when calling RgieCrateursApi->regieCreatorsControllerList: $e\n');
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

