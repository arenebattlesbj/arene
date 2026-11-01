# arene_api_client.api.SaisonsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**seasonsControllerCredits**](SaisonsApi.md#seasonscontrollercredits) | **GET** /seasons/{id}/credits | 
[**seasonsControllerGet**](SaisonsApi.md#seasonscontrollerget) | **GET** /seasons/{id} | 
[**seasonsControllerMatches**](SaisonsApi.md#seasonscontrollermatches) | **GET** /seasons/{id}/matches | 
[**seasonsControllerTribes**](SaisonsApi.md#seasonscontrollertribes) | **GET** /seasons/{id}/tribes | 


# **seasonsControllerCredits**
> seasonsControllerCredits(id, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getSaisonsApi();
final String id = id_example; // String | 
final num limit = 8.14; // num | 

try {
    api.seasonsControllerCredits(id, limit);
} on DioException catch (e) {
    print('Exception when calling SaisonsApi->seasonsControllerCredits: $e\n');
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

# **seasonsControllerGet**
> seasonsControllerGet(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getSaisonsApi();
final String id = id_example; // String | 

try {
    api.seasonsControllerGet(id);
} on DioException catch (e) {
    print('Exception when calling SaisonsApi->seasonsControllerGet: $e\n');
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

# **seasonsControllerMatches**
> seasonsControllerMatches(id, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getSaisonsApi();
final String id = id_example; // String | 
final num limit = 8.14; // num | 

try {
    api.seasonsControllerMatches(id, limit);
} on DioException catch (e) {
    print('Exception when calling SaisonsApi->seasonsControllerMatches: $e\n');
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

# **seasonsControllerTribes**
> seasonsControllerTribes(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getSaisonsApi();
final String id = id_example; // String | 

try {
    api.seasonsControllerTribes(id);
} on DioException catch (e) {
    print('Exception when calling SaisonsApi->seasonsControllerTribes: $e\n');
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

