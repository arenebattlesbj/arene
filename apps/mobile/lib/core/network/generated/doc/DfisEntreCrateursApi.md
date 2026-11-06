# arene_api_client.api.DfisEntreCrateursApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**creatorChallengesControllerCreate**](DfisEntreCrateursApi.md#creatorchallengescontrollercreate) | **POST** /creator-challenges/{targetId} | 
[**creatorChallengesControllerMine**](DfisEntreCrateursApi.md#creatorchallengescontrollermine) | **GET** /creator-challenges | 
[**creatorChallengesControllerRespond**](DfisEntreCrateursApi.md#creatorchallengescontrollerrespond) | **POST** /creator-challenges/{id}/response | 


# **creatorChallengesControllerCreate**
> creatorChallengesControllerCreate(targetId, idempotencyKey, createCreatorChallengeDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEntreCrateursApi();
final String targetId = targetId_example; // String | 
final String idempotencyKey = idempotencyKey_example; // String | 
final CreateCreatorChallengeDto createCreatorChallengeDto = ; // CreateCreatorChallengeDto | 

try {
    api.creatorChallengesControllerCreate(targetId, idempotencyKey, createCreatorChallengeDto);
} on DioException catch (e) {
    print('Exception when calling DfisEntreCrateursApi->creatorChallengesControllerCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **targetId** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **createCreatorChallengeDto** | [**CreateCreatorChallengeDto**](CreateCreatorChallengeDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **creatorChallengesControllerMine**
> creatorChallengesControllerMine()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEntreCrateursApi();

try {
    api.creatorChallengesControllerMine();
} on DioException catch (e) {
    print('Exception when calling DfisEntreCrateursApi->creatorChallengesControllerMine: $e\n');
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

# **creatorChallengesControllerRespond**
> creatorChallengesControllerRespond(id, respondCreatorChallengeDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getDfisEntreCrateursApi();
final String id = id_example; // String | 
final RespondCreatorChallengeDto respondCreatorChallengeDto = ; // RespondCreatorChallengeDto | 

try {
    api.creatorChallengesControllerRespond(id, respondCreatorChallengeDto);
} on DioException catch (e) {
    print('Exception when calling DfisEntreCrateursApi->creatorChallengesControllerRespond: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **respondCreatorChallengeDto** | [**RespondCreatorChallengeDto**](RespondCreatorChallengeDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

