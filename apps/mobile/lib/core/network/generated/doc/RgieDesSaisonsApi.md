# arene_api_client.api.RgieDesSaisonsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**seasonsRegieControllerCreate**](RgieDesSaisonsApi.md#seasonsregiecontrollercreate) | **POST** /regie/seasons | 


# **seasonsRegieControllerCreate**
> seasonsRegieControllerCreate(body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDesSaisonsApi();
final Object body = Object; // Object | 

try {
    api.seasonsRegieControllerCreate(body);
} on DioException catch (e) {
    print('Exception when calling RgieDesSaisonsApi->seasonsRegieControllerCreate: $e\n');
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

