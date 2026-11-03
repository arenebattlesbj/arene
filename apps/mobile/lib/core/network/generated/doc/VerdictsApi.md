# arene_api_client.api.VerdictsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**verdictControllerGet**](VerdictsApi.md#verdictcontrollerget) | **GET** /verdicts/{id} | 
[**verdictControllerGetBySource**](VerdictsApi.md#verdictcontrollergetbysource) | **GET** /verdicts/source/{sourceType}/{sourceId} | 
[**verdictControllerGetToday**](VerdictsApi.md#verdictcontrollergettoday) | **GET** /verdicts/today | 
[**verdictControllerTriggerBattleTruth**](VerdictsApi.md#verdictcontrollertriggerbattletruth) | **POST** /verdicts/battles/{battleId}/truth | 


# **verdictControllerGet**
> VerdictControllerGetBySource200Response verdictControllerGet(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getVerdictsApi();
final String id = id_example; // String | 

try {
    final response = api.verdictControllerGet(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VerdictsApi->verdictControllerGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**VerdictControllerGetBySource200Response**](VerdictControllerGetBySource200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verdictControllerGetBySource**
> VerdictControllerGetBySource200Response verdictControllerGetBySource(sourceType, sourceId)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getVerdictsApi();
final String sourceType = sourceType_example; // String | 
final String sourceId = sourceId_example; // String | Identifiant UUID du duel ou du Grand direct.

try {
    final response = api.verdictControllerGetBySource(sourceType, sourceId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VerdictsApi->verdictControllerGetBySource: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **sourceType** | **String**|  | 
 **sourceId** | **String**| Identifiant UUID du duel ou du Grand direct. | 

### Return type

[**VerdictControllerGetBySource200Response**](VerdictControllerGetBySource200Response.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verdictControllerGetToday**
> TodayVerdictsResponse verdictControllerGetToday(cursor, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getVerdictsApi();
final String cursor = cursor_example; // String | Curseur opaque de la page précédente.
final num limit = 8.14; // num | Taille de page (1 à 50).

try {
    final response = api.verdictControllerGetToday(cursor, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VerdictsApi->verdictControllerGetToday: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cursor** | **String**| Curseur opaque de la page précédente. | [optional] 
 **limit** | **num**| Taille de page (1 à 50). | [optional] 

### Return type

[**TodayVerdictsResponse**](TodayVerdictsResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **verdictControllerTriggerBattleTruth**
> BattleTruthResponse verdictControllerTriggerBattleTruth(battleId)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getVerdictsApi();
final String battleId = battleId_example; // String | 

try {
    final response = api.verdictControllerTriggerBattleTruth(battleId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling VerdictsApi->verdictControllerTriggerBattleTruth: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **battleId** | **String**|  | 

### Return type

[**BattleTruthResponse**](BattleTruthResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

