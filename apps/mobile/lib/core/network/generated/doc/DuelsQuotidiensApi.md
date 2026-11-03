# arene_api_client.api.DuelsQuotidiensApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**duelsControllerGet**](DuelsQuotidiensApi.md#duelscontrollerget) | **GET** /duels/{id} | 
[**duelsControllerPage**](DuelsQuotidiensApi.md#duelscontrollerpage) | **GET** /duels | 
[**duelsControllerPronostic**](DuelsQuotidiensApi.md#duelscontrollerpronostic) | **POST** /duels/{id}/pronostics | 
[**duelsControllerVote**](DuelsQuotidiensApi.md#duelscontrollervote) | **POST** /duels/{id}/votes | 


# **duelsControllerGet**
> Object duelsControllerGet(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDuelsQuotidiensApi();
final String id = id_example; // String | 

try {
    final response = api.duelsControllerGet(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DuelsQuotidiensApi->duelsControllerGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

**Object**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **duelsControllerPage**
> DuelPageResponse duelsControllerPage(limit, cursor)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDuelsQuotidiensApi();
final num limit = 8.14; // num | 
final String cursor = cursor_example; // String | 

try {
    final response = api.duelsControllerPage(limit, cursor);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DuelsQuotidiensApi->duelsControllerPage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 
 **cursor** | **String**|  | [optional] 

### Return type

[**DuelPageResponse**](DuelPageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **duelsControllerPronostic**
> DuelsControllerPronostic201Response duelsControllerPronostic(id, pronosticDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDuelsQuotidiensApi();
final String id = id_example; // String | 
final PronosticDto pronosticDto = ; // PronosticDto | 

try {
    final response = api.duelsControllerPronostic(id, pronosticDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DuelsQuotidiensApi->duelsControllerPronostic: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **pronosticDto** | [**PronosticDto**](PronosticDto.md)|  | 

### Return type

[**DuelsControllerPronostic201Response**](DuelsControllerPronostic201Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **duelsControllerVote**
> VoteResponse duelsControllerVote(id, idempotencyKey, voteDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDuelsQuotidiensApi();
final String id = id_example; // String | 
final String idempotencyKey = idempotencyKey_example; // String | 
final VoteDto voteDto = ; // VoteDto | 

try {
    final response = api.duelsControllerVote(id, idempotencyKey, voteDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling DuelsQuotidiensApi->duelsControllerVote: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **voteDto** | [**VoteDto**](VoteDto.md)|  | 

### Return type

[**VoteResponse**](VoteResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

