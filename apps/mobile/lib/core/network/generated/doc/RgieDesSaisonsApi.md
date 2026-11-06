# arene_api_client.api.RgieDesSaisonsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**seasonsRegieControllerAttachDuel**](RgieDesSaisonsApi.md#seasonsregiecontrollerattachduel) | **POST** /regie/seasons/{seasonId}/matches/{matchId}/duel | 
[**seasonsRegieControllerCreate**](RgieDesSaisonsApi.md#seasonsregiecontrollercreate) | **POST** /regie/seasons | 


# **seasonsRegieControllerAttachDuel**
> seasonsRegieControllerAttachDuel(seasonId, matchId, body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDesSaisonsApi();
final String seasonId = seasonId_example; // String | 
final String matchId = matchId_example; // String | 
final Object body = Object; // Object | 

try {
    api.seasonsRegieControllerAttachDuel(seasonId, matchId, body);
} on DioException catch (e) {
    print('Exception when calling RgieDesSaisonsApi->seasonsRegieControllerAttachDuel: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **seasonId** | **String**|  | 
 **matchId** | **String**|  | 
 **body** | **Object**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **seasonsRegieControllerCreate**
> seasonsRegieControllerCreate(body)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDesSaisonsApi();
final Object body = Object; // Object | 

try {
    api.seasonsRegieControllerCreate(body);
} on DioException catch (e) {
    print('Exception when calling RgieDesSaisonsApi->seasonsRegieControllerCreate: $e\n');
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

