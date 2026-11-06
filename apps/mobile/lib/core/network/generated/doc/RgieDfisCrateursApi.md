# arene_api_client.api.RgieDfisCrateursApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**regieCreatorChallengesControllerQueue**](RgieDfisCrateursApi.md#regiecreatorchallengescontrollerqueue) | **GET** /regie/creator-challenges | 
[**regieCreatorChallengesControllerSchedule**](RgieDfisCrateursApi.md#regiecreatorchallengescontrollerschedule) | **POST** /regie/creator-challenges/{id}/schedule | 


# **regieCreatorChallengesControllerQueue**
> regieCreatorChallengesControllerQueue()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDfisCrateursApi();

try {
    api.regieCreatorChallengesControllerQueue();
} on DioException catch (e) {
    print('Exception when calling RgieDfisCrateursApi->regieCreatorChallengesControllerQueue: $e\n');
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

# **regieCreatorChallengesControllerSchedule**
> regieCreatorChallengesControllerSchedule(id, scheduleCreatorChallengeDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getRgieDfisCrateursApi();
final String id = id_example; // String | 
final ScheduleCreatorChallengeDto scheduleCreatorChallengeDto = ; // ScheduleCreatorChallengeDto | 

try {
    api.regieCreatorChallengesControllerSchedule(id, scheduleCreatorChallengeDto);
} on DioException catch (e) {
    print('Exception when calling RgieDfisCrateursApi->regieCreatorChallengesControllerSchedule: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **scheduleCreatorChallengeDto** | [**ScheduleCreatorChallengeDto**](ScheduleCreatorChallengeDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

