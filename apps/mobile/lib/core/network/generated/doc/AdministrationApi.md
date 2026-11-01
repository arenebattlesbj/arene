# arene_api_client.api.AdministrationApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**creatorVerificationAdminControllerDecide**](AdministrationApi.md#creatorverificationadmincontrollerdecide) | **POST** /admin/createurs/verifications/{id}/decision | 


# **creatorVerificationAdminControllerDecide**
> creatorVerificationAdminControllerDecide(id, creatorDecisionDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAdministrationApi();
final String id = id_example; // String | 
final CreatorDecisionDto creatorDecisionDto = ; // CreatorDecisionDto | 

try {
    api.creatorVerificationAdminControllerDecide(id, creatorDecisionDto);
} on DioException catch (e) {
    print('Exception when calling AdministrationApi->creatorVerificationAdminControllerDecide: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **creatorDecisionDto** | [**CreatorDecisionDto**](CreatorDecisionDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

