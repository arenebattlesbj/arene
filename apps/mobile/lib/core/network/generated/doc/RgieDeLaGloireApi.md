# arene_api_client.api.RgieDeLaGloireApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**gloryRegieControllerDrawPeopleJury**](RgieDeLaGloireApi.md#gloryregiecontrollerdrawpeoplejury) | **POST** /regie/glory/jury/battles/{battleId}/draw | 


# **gloryRegieControllerDrawPeopleJury**
> gloryRegieControllerDrawPeopleJury(battleId)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDeLaGloireApi();
final String battleId = battleId_example; // String | 

try {
    api.gloryRegieControllerDrawPeopleJury(battleId);
} on DioException catch (e) {
    print('Exception when calling RgieDeLaGloireApi->gloryRegieControllerDrawPeopleJury: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **battleId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

