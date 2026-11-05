# arene_api_client.api.RechercheApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**searchControllerPage**](RechercheApi.md#searchcontrollerpage) | **GET** /search | 


# **searchControllerPage**
> SearchControllerPage200Response searchControllerPage(q, limit, cursor, type)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRechercheApi();
final String q = q_example; // String | 
final num limit = 8.14; // num | 
final String cursor = cursor_example; // String | 
final String type = type_example; // String | 

try {
    final response = api.searchControllerPage(q, limit, cursor, type);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RechercheApi->searchControllerPage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**|  | 
 **limit** | **num**|  | [optional] 
 **cursor** | **String**|  | [optional] 
 **type** | **String**|  | [optional] 

### Return type

[**SearchControllerPage200Response**](SearchControllerPage200Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

