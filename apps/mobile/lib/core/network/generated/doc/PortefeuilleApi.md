# arene_api_client.api.PortefeuilleApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**walletControllerHistory**](PortefeuilleApi.md#walletcontrollerhistory) | **GET** /wallet/transactions | 
[**walletControllerPurchaseGift**](PortefeuilleApi.md#walletcontrollerpurchasegift) | **POST** /wallet/gifts | 
[**walletControllerRechargeWithGooglePlay**](PortefeuilleApi.md#walletcontrollerrechargewithgoogleplay) | **POST** /wallet/recharges/google-play | 
[**walletControllerSnapshot**](PortefeuilleApi.md#walletcontrollersnapshot) | **GET** /wallet | 


# **walletControllerHistory**
> WalletHistoryResponse walletControllerHistory(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPortefeuilleApi();
final num limit = 8.14; // num | 

try {
    final response = api.walletControllerHistory(limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PortefeuilleApi->walletControllerHistory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 

### Return type

[**WalletHistoryResponse**](WalletHistoryResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **walletControllerPurchaseGift**
> GiftPurchaseResponse walletControllerPurchaseGift(giftPurchaseDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPortefeuilleApi();
final GiftPurchaseDto giftPurchaseDto = ; // GiftPurchaseDto | 

try {
    final response = api.walletControllerPurchaseGift(giftPurchaseDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PortefeuilleApi->walletControllerPurchaseGift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **giftPurchaseDto** | [**GiftPurchaseDto**](GiftPurchaseDto.md)|  | 

### Return type

[**GiftPurchaseResponse**](GiftPurchaseResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **walletControllerRechargeWithGooglePlay**
> GooglePlayRechargeResponse walletControllerRechargeWithGooglePlay(googlePlayRechargeDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPortefeuilleApi();
final GooglePlayRechargeDto googlePlayRechargeDto = ; // GooglePlayRechargeDto | 

try {
    final response = api.walletControllerRechargeWithGooglePlay(googlePlayRechargeDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PortefeuilleApi->walletControllerRechargeWithGooglePlay: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **googlePlayRechargeDto** | [**GooglePlayRechargeDto**](GooglePlayRechargeDto.md)|  | 

### Return type

[**GooglePlayRechargeResponse**](GooglePlayRechargeResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **walletControllerSnapshot**
> WalletControllerResponse walletControllerSnapshot()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPortefeuilleApi();

try {
    final response = api.walletControllerSnapshot();
    print(response);
} on DioException catch (e) {
    print('Exception when calling PortefeuilleApi->walletControllerSnapshot: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**WalletControllerResponse**](WalletControllerResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

