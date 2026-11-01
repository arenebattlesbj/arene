# arene_api_client.api.CampagnesSponsorisesApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**sponsorCampaignsRegieControllerCreate**](CampagnesSponsorisesApi.md#sponsorcampaignsregiecontrollercreate) | **POST** /regie/campagnes | 
[**sponsorCampaignsRegieControllerList**](CampagnesSponsorisesApi.md#sponsorcampaignsregiecontrollerlist) | **GET** /regie/campagnes | 
[**sponsorCampaignsRegieControllerUpdate**](CampagnesSponsorisesApi.md#sponsorcampaignsregiecontrollerupdate) | **PATCH** /regie/campagnes | 


# **sponsorCampaignsRegieControllerCreate**
> SponsorCampaignResponse sponsorCampaignsRegieControllerCreate(createSponsorCampaignDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getCampagnesSponsorisesApi();
final CreateSponsorCampaignDto createSponsorCampaignDto = ; // CreateSponsorCampaignDto | 

try {
    final response = api.sponsorCampaignsRegieControllerCreate(createSponsorCampaignDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CampagnesSponsorisesApi->sponsorCampaignsRegieControllerCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createSponsorCampaignDto** | [**CreateSponsorCampaignDto**](CreateSponsorCampaignDto.md)|  | 

### Return type

[**SponsorCampaignResponse**](SponsorCampaignResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sponsorCampaignsRegieControllerList**
> SponsorCampaignPageResponse sponsorCampaignsRegieControllerList()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getCampagnesSponsorisesApi();

try {
    final response = api.sponsorCampaignsRegieControllerList();
    print(response);
} on DioException catch (e) {
    print('Exception when calling CampagnesSponsorisesApi->sponsorCampaignsRegieControllerList: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SponsorCampaignPageResponse**](SponsorCampaignPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sponsorCampaignsRegieControllerUpdate**
> SponsorCampaignResponse sponsorCampaignsRegieControllerUpdate(updateSponsorCampaignDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getCampagnesSponsorisesApi();
final UpdateSponsorCampaignDto updateSponsorCampaignDto = ; // UpdateSponsorCampaignDto | 

try {
    final response = api.sponsorCampaignsRegieControllerUpdate(updateSponsorCampaignDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling CampagnesSponsorisesApi->sponsorCampaignsRegieControllerUpdate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **updateSponsorCampaignDto** | [**UpdateSponsorCampaignDto**](UpdateSponsorCampaignDto.md)|  | 

### Return type

[**SponsorCampaignResponse**](SponsorCampaignResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

