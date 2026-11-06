# arene_api_client.api.SaisonsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**seasonsControllerCreators**](SaisonsApi.md#seasonscontrollercreators) | **GET** /seasons/{id}/creators | 
[**seasonsControllerCredits**](SaisonsApi.md#seasonscontrollercredits) | **GET** /seasons/{id}/credits | 
[**seasonsControllerCurrent**](SaisonsApi.md#seasonscontrollercurrent) | **GET** /seasons/current | 
[**seasonsControllerGet**](SaisonsApi.md#seasonscontrollerget) | **GET** /seasons/{id} | 
[**seasonsControllerMatches**](SaisonsApi.md#seasonscontrollermatches) | **GET** /seasons/{id}/matches | 
[**seasonsControllerTribes**](SaisonsApi.md#seasonscontrollertribes) | **GET** /seasons/{id}/tribes | 
[**seasonsControllerVoters**](SaisonsApi.md#seasonscontrollervoters) | **GET** /seasons/{id}/voters | 


# **seasonsControllerCreators**
> seasonsControllerCreators(id, period)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getSaisonsApi();
final String id = id_example; // String | 
final String period = period_example; // String | 

try {
    api.seasonsControllerCreators(id, period);
} on DioException catch (e) {
    print('Exception when calling SaisonsApi->seasonsControllerCreators: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **period** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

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

# **seasonsControllerCurrent**
> seasonsControllerCurrent()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getSaisonsApi();

try {
    api.seasonsControllerCurrent();
} on DioException catch (e) {
    print('Exception when calling SaisonsApi->seasonsControllerCurrent: $e\n');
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
> seasonsControllerTribes(id, period)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getSaisonsApi();
final String id = id_example; // String | 
final String period = period_example; // String | 

try {
    api.seasonsControllerTribes(id, period);
} on DioException catch (e) {
    print('Exception when calling SaisonsApi->seasonsControllerTribes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **period** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **seasonsControllerVoters**
> seasonsControllerVoters(id, period)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getSaisonsApi();
final String id = id_example; // String | 
final String period = period_example; // String | 

try {
    api.seasonsControllerVoters(id, period);
} on DioException catch (e) {
    print('Exception when calling SaisonsApi->seasonsControllerVoters: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **period** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

