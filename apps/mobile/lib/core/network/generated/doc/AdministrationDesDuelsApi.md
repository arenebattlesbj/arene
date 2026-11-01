# arene_api_client.api.AdministrationDesDuelsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**duelsRegieControllerCreate**](AdministrationDesDuelsApi.md#duelsregiecontrollercreate) | **POST** /duels | 


# **duelsRegieControllerCreate**
> duelsRegieControllerCreate(createDuelDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAdministrationDesDuelsApi();
final CreateDuelDto createDuelDto = ; // CreateDuelDto | 

try {
    api.duelsRegieControllerCreate(createDuelDto);
} on DioException catch (e) {
    print('Exception when calling AdministrationDesDuelsApi->duelsRegieControllerCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createDuelDto** | [**CreateDuelDto**](CreateDuelDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

