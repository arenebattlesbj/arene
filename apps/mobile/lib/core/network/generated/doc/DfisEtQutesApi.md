# arene_api_client.api.DfisEtQutesApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**challengesControllerActive**](DfisEtQutesApi.md#challengescontrolleractive) | **GET** /challenges/active | 
[**challengesControllerCamp**](DfisEtQutesApi.md#challengescontrollercamp) | **GET** /challenges/camps/{weekStart} | 
[**challengesControllerCreateShare**](DfisEtQutesApi.md#challengescontrollercreateshare) | **POST** /challenges/shares | 
[**challengesControllerCurrentCamp**](DfisEtQutesApi.md#challengescontrollercurrentcamp) | **GET** /challenges/camps/current | 
[**challengesControllerDaily**](DfisEtQutesApi.md#challengescontrollerdaily) | **GET** /challenges/daily | 
[**challengesControllerEntries**](DfisEtQutesApi.md#challengescontrollerentries) | **GET** /challenges/{id}/entries | 
[**challengesControllerJoinCamp**](DfisEtQutesApi.md#challengescontrollerjoincamp) | **POST** /challenges/camps/{weekStart}/join | 
[**challengesControllerOpenShare**](DfisEtQutesApi.md#challengescontrolleropenshare) | **POST** /challenges/shares/open | 
[**challengesControllerSubmit**](DfisEtQutesApi.md#challengescontrollersubmit) | **POST** /challenges/{id}/submissions | 
[**challengesControllerVote**](DfisEtQutesApi.md#challengescontrollervote) | **POST** /challenges/{id}/votes | 
[**challengesControllerWinners**](DfisEtQutesApi.md#challengescontrollerwinners) | **GET** /challenges/{id}/winners | 


# **challengesControllerActive**
> challengesControllerActive()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();

try {
    api.challengesControllerActive();
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerActive: $e\n');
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

# **challengesControllerCamp**
> challengesControllerCamp(weekStart)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();
final String weekStart = weekStart_example; // String | 

try {
    api.challengesControllerCamp(weekStart);
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerCamp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **weekStart** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **challengesControllerCreateShare**
> challengesControllerCreateShare()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();

try {
    api.challengesControllerCreateShare();
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerCreateShare: $e\n');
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

# **challengesControllerCurrentCamp**
> challengesControllerCurrentCamp()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();

try {
    api.challengesControllerCurrentCamp();
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerCurrentCamp: $e\n');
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

# **challengesControllerDaily**
> challengesControllerDaily()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();

try {
    api.challengesControllerDaily();
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerDaily: $e\n');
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

# **challengesControllerEntries**
> challengesControllerEntries(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();
final String id = id_example; // String | 

try {
    api.challengesControllerEntries(id);
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerEntries: $e\n');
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

# **challengesControllerJoinCamp**
> challengesControllerJoinCamp(weekStart, body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();
final String weekStart = weekStart_example; // String | 
final Object body = Object; // Object | 

try {
    api.challengesControllerJoinCamp(weekStart, body);
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerJoinCamp: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **weekStart** | **String**|  | 
 **body** | **Object**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **challengesControllerOpenShare**
> challengesControllerOpenShare(body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();
final Object body = Object; // Object | 

try {
    api.challengesControllerOpenShare(body);
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerOpenShare: $e\n');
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

# **challengesControllerSubmit**
> challengesControllerSubmit(id, body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();
final String id = id_example; // String | 
final Object body = Object; // Object | 

try {
    api.challengesControllerSubmit(id, body);
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerSubmit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **body** | **Object**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **challengesControllerVote**
> challengesControllerVote(id, body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();
final String id = id_example; // String | 
final Object body = Object; // Object | 

try {
    api.challengesControllerVote(id, body);
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerVote: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **body** | **Object**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **challengesControllerWinners**
> challengesControllerWinners(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEtQutesApi();
final String id = id_example; // String | 

try {
    api.challengesControllerWinners(id);
} on DioException catch (e) {
    print('Exception when calling DfisEtQutesApi->challengesControllerWinners: $e\n');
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

