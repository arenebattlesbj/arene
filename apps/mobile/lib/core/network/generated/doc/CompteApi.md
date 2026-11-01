# arene_api_client.api.CompteApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**meControllerMe**](CompteApi.md#mecontrollerme) | **GET** /moi | 


# **meControllerMe**
> MeResponse meControllerMe()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getCompteApi();

try {
    final response = api.meControllerMe();
    print(response);
} on DioException catch (e) {
    print('Exception when calling CompteApi->meControllerMe: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**MeResponse**](MeResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

