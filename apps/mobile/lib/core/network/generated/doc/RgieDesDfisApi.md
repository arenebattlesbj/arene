# arene_api_client.api.RgieDesDfisApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**challengesRegieControllerCreateChallenge**](RgieDesDfisApi.md#challengesregiecontrollercreatechallenge) | **POST** /regie/challenges | 
[**challengesRegieControllerCreateWeeklyCamp**](RgieDesDfisApi.md#challengesregiecontrollercreateweeklycamp) | **POST** /regie/challenges/weekly-camps | 


# **challengesRegieControllerCreateChallenge**
> challengesRegieControllerCreateChallenge(body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDesDfisApi();
final Object body = Object; // Object | 

try {
    api.challengesRegieControllerCreateChallenge(body);
} on DioException catch (e) {
    print('Exception when calling RgieDesDfisApi->challengesRegieControllerCreateChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **body** | **Object**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **challengesRegieControllerCreateWeeklyCamp**
> challengesRegieControllerCreateWeeklyCamp(body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDesDfisApi();
final Object body = Object; // Object | 

try {
    api.challengesRegieControllerCreateWeeklyCamp(body);
} on DioException catch (e) {
    print('Exception when calling RgieDesDfisApi->challengesRegieControllerCreateWeeklyCamp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **body** | **Object**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

