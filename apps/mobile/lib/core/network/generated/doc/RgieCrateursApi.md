# arene_api_client.api.RgieCrateursApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**regieCreatorApplicationsControllerDecide**](RgieCrateursApi.md#regiecreatorapplicationscontrollerdecide) | **POST** /regie/createurs/demandes/{id}/decision | 
[**regieCreatorApplicationsControllerPending**](RgieCrateursApi.md#regiecreatorapplicationscontrollerpending) | **GET** /regie/createurs/demandes | 
[**regieCreatorsControllerList**](RgieCrateursApi.md#regiecreatorscontrollerlist) | **GET** /regie/createurs | 


# **regieCreatorApplicationsControllerDecide**
> CreatorApplicationResponse regieCreatorApplicationsControllerDecide(id, idempotencyKey, creatorApplicationDecisionDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieCrateursApi();
final String id = id_example; // String | 
final String idempotencyKey = idempotencyKey_example; // String | 
final CreatorApplicationDecisionDto creatorApplicationDecisionDto = ; // CreatorApplicationDecisionDto | 

try {
    final response = api.regieCreatorApplicationsControllerDecide(id, idempotencyKey, creatorApplicationDecisionDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RgieCrateursApi->regieCreatorApplicationsControllerDecide: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **creatorApplicationDecisionDto** | [**CreatorApplicationDecisionDto**](CreatorApplicationDecisionDto.md)|  | 

### Return type

[**CreatorApplicationResponse**](CreatorApplicationResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **regieCreatorApplicationsControllerPending**
> regieCreatorApplicationsControllerPending(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieCrateursApi();
final num limit = 8.14; // num | 

try {
    api.regieCreatorApplicationsControllerPending(limit);
} on DioException catch (e) {
    print('Exception when calling RgieCrateursApi->regieCreatorApplicationsControllerPending: $e\n');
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

