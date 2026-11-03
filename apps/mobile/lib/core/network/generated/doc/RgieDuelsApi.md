# arene_api_client.api.RgieDuelsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**duelsRegieListControllerList**](RgieDuelsApi.md#duelsregielistcontrollerlist) | **GET** /regie/duels | 


# **duelsRegieListControllerList**
> duelsRegieListControllerList()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDuelsApi();

try {
    api.duelsRegieListControllerList();
} on DioException catch (e) {
    print('Exception when calling RgieDuelsApi->duelsRegieListControllerList: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

