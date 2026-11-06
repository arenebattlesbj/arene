# arene_api_client.api.GloireEtFlairApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**gloryControllerPeopleJury**](GloireEtFlairApi.md#glorycontrollerpeoplejury) | **GET** /glory/jury/battles/{battleId} | 
[**gloryControllerProfile**](GloireEtFlairApi.md#glorycontrollerprofile) | **GET** /glory/profile | 
[**gloryControllerRespondToJuryInvitation**](GloireEtFlairApi.md#glorycontrollerrespondtojuryinvitation) | **POST** /glory/jury/invitations/{invitationId} | 
[**gloryControllerSelectTitle**](GloireEtFlairApi.md#glorycontrollerselecttitle) | **PATCH** /glory/title | 
[**gloryControllerTitles**](GloireEtFlairApi.md#glorycontrollertitles) | **GET** /glory/titles | 


# **gloryControllerPeopleJury**
> gloryControllerPeopleJury(battleId)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getGloireEtFlairApi();
final String battleId = battleId_example; // String | 

try {
    api.gloryControllerPeopleJury(battleId);
} on DioException catch (e) {
    print('Exception when calling GloireEtFlairApi->gloryControllerPeopleJury: $e\n');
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

# **gloryControllerProfile**
> GloryProfileResponse gloryControllerProfile()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getGloireEtFlairApi();

try {
    final response = api.gloryControllerProfile();
    print(response);
} on DioException catch (e) {
    print('Exception when calling GloireEtFlairApi->gloryControllerProfile: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**GloryProfileResponse**](GloryProfileResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **gloryControllerRespondToJuryInvitation**
> JuryInvitationResultResponse gloryControllerRespondToJuryInvitation(invitationId, juryResponseDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getGloireEtFlairApi();
final String invitationId = invitationId_example; // String | 
final JuryResponseDto juryResponseDto = ; // JuryResponseDto | 

try {
    final response = api.gloryControllerRespondToJuryInvitation(invitationId, juryResponseDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GloireEtFlairApi->gloryControllerRespondToJuryInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **invitationId** | **String**|  | 
 **juryResponseDto** | [**JuryResponseDto**](JuryResponseDto.md)|  | 

### Return type

[**JuryInvitationResultResponse**](JuryInvitationResultResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **gloryControllerSelectTitle**
> gloryControllerSelectTitle(selectTitleDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getGloireEtFlairApi();
final SelectTitleDto selectTitleDto = ; // SelectTitleDto | 

try {
    api.gloryControllerSelectTitle(selectTitleDto);
} on DioException catch (e) {
    print('Exception when calling GloireEtFlairApi->gloryControllerSelectTitle: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **selectTitleDto** | [**SelectTitleDto**](SelectTitleDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **gloryControllerTitles**
> TitleCatalogResponse gloryControllerTitles()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getGloireEtFlairApi();

try {
    final response = api.gloryControllerTitles();
    print(response);
} on DioException catch (e) {
    print('Exception when calling GloireEtFlairApi->gloryControllerTitles: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**TitleCatalogResponse**](TitleCatalogResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

