# arene_api_client.api.BataillesApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**battlesControllerAddReminder**](BataillesApi.md#battlescontrolleraddreminder) | **POST** /battles/{id}/reminder | 
[**battlesControllerConfirmGift**](BataillesApi.md#battlescontrollerconfirmgift) | **POST** /battles/{id}/gifts | 
[**battlesControllerCreate**](BataillesApi.md#battlescontrollercreate) | **POST** /battles | 
[**battlesControllerEnd**](BataillesApi.md#battlescontrollerend) | **POST** /battles/{id}/end | 
[**battlesControllerEvents**](BataillesApi.md#battlescontrollerevents) | **GET** /battles/{id}/events | 
[**battlesControllerIssueVideoToken**](BataillesApi.md#battlescontrollerissuevideotoken) | **POST** /battles/{id}/video-token | 
[**battlesControllerListForRegie**](BataillesApi.md#battlescontrollerlistforregie) | **GET** /battles | 
[**battlesControllerListLive**](BataillesApi.md#battlescontrollerlistlive) | **GET** /battles/live | 
[**battlesControllerListUpcoming**](BataillesApi.md#battlescontrollerlistupcoming) | **GET** /battles/upcoming | 
[**battlesControllerOpenPreparation**](BataillesApi.md#battlescontrolleropenpreparation) | **POST** /battles/{id}/preparation | 
[**battlesControllerOpenVote**](BataillesApi.md#battlescontrolleropenvote) | **POST** /battles/{id}/vote/open | 
[**battlesControllerPause**](BataillesApi.md#battlescontrollerpause) | **POST** /battles/{id}/pause | 
[**battlesControllerReplay**](BataillesApi.md#battlescontrollerreplay) | **POST** /battles/{id}/replay | 
[**battlesControllerResume**](BataillesApi.md#battlescontrollerresume) | **POST** /battles/{id}/resume | 
[**battlesControllerReveal**](BataillesApi.md#battlescontrollerreveal) | **POST** /battles/{id}/reveal | 
[**battlesControllerSendGiftFromInventory**](BataillesApi.md#battlescontrollersendgiftfrominventory) | **POST** /battles/{id}/gifts/send | 
[**battlesControllerStart**](BataillesApi.md#battlescontrollerstart) | **POST** /battles/{id}/start | 
[**battlesControllerStartPerformance**](BataillesApi.md#battlescontrollerstartperformance) | **POST** /battles/{id}/performances | 
[**battlesControllerStartRound**](BataillesApi.md#battlescontrollerstartround) | **POST** /battles/{id}/rounds | 
[**battlesControllerSubmitJuryScore**](BataillesApi.md#battlescontrollersubmitjuryscore) | **POST** /battles/{id}/jury | 
[**battlesControllerTriggerMoment**](BataillesApi.md#battlescontrollertriggermoment) | **POST** /battles/{id}/moments | 


# **battlesControllerAddReminder**
> BattleReminderResponse battlesControllerAddReminder(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    final response = api.battlesControllerAddReminder(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerAddReminder: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**BattleReminderResponse**](BattleReminderResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerConfirmGift**
> OfficialEvent battlesControllerConfirmGift(id, giftDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 
final GiftDto giftDto = ; // GiftDto | 

try {
    final response = api.battlesControllerConfirmGift(id, giftDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerConfirmGift: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **giftDto** | [**GiftDto**](GiftDto.md)|  | 

### Return type

[**OfficialEvent**](OfficialEvent.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerCreate**
> CreateBattleResponse battlesControllerCreate(createBattleDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final CreateBattleDto createBattleDto = ; // CreateBattleDto | 

try {
    final response = api.battlesControllerCreate(createBattleDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **createBattleDto** | [**CreateBattleDto**](CreateBattleDto.md)|  | 

### Return type

[**CreateBattleResponse**](CreateBattleResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerEnd**
> battlesControllerEnd(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    api.battlesControllerEnd(id);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerEnd: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerEvents**
> List<OfficialEvent> battlesControllerEvents(id, after)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 
final num after = 8.14; // num | 

try {
    final response = api.battlesControllerEvents(id, after);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerEvents: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **after** | **num**|  | 

### Return type

[**List&lt;OfficialEvent&gt;**](OfficialEvent.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerIssueVideoToken**
> BattleVideoTokenResponse battlesControllerIssueVideoToken(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    final response = api.battlesControllerIssueVideoToken(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerIssueVideoToken: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**BattleVideoTokenResponse**](BattleVideoTokenResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerListForRegie**
> battlesControllerListForRegie()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();

try {
    api.battlesControllerListForRegie();
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerListForRegie: $e\n');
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

# **battlesControllerListLive**
> List<PublicLiveBattleResponse> battlesControllerListLive()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();

try {
    final response = api.battlesControllerListLive();
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerListLive: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;PublicLiveBattleResponse&gt;**](PublicLiveBattleResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerListUpcoming**
> List<PublicUpcomingBattleResponse> battlesControllerListUpcoming()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();

try {
    final response = api.battlesControllerListUpcoming();
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerListUpcoming: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;PublicUpcomingBattleResponse&gt;**](PublicUpcomingBattleResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerOpenPreparation**
> battlesControllerOpenPreparation(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    api.battlesControllerOpenPreparation(id);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerOpenPreparation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerOpenVote**
> battlesControllerOpenVote(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    api.battlesControllerOpenVote(id);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerOpenVote: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerPause**
> battlesControllerPause(id, pauseDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 
final PauseDto pauseDto = ; // PauseDto | 

try {
    api.battlesControllerPause(id, pauseDto);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerPause: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **pauseDto** | [**PauseDto**](PauseDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerReplay**
> battlesControllerReplay(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    api.battlesControllerReplay(id);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerReplay: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerResume**
> battlesControllerResume(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    api.battlesControllerResume(id);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerResume: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerReveal**
> RoundResultResponse battlesControllerReveal(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    final response = api.battlesControllerReveal(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerReveal: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**RoundResultResponse**](RoundResultResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerSendGiftFromInventory**
> GiftSendResponse battlesControllerSendGiftFromInventory(id, giftSendDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 
final GiftSendDto giftSendDto = ; // GiftSendDto | 

try {
    final response = api.battlesControllerSendGiftFromInventory(id, giftSendDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerSendGiftFromInventory: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **giftSendDto** | [**GiftSendDto**](GiftSendDto.md)|  | 

### Return type

[**GiftSendResponse**](GiftSendResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerStart**
> battlesControllerStart(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    api.battlesControllerStart(id);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerStart: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerStartPerformance**
> battlesControllerStartPerformance(id, sideDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 
final SideDto sideDto = ; // SideDto | 

try {
    api.battlesControllerStartPerformance(id, sideDto);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerStartPerformance: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **sideDto** | [**SideDto**](SideDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerStartRound**
> battlesControllerStartRound(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 

try {
    api.battlesControllerStartRound(id);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerStartRound: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerSubmitJuryScore**
> battlesControllerSubmitJuryScore(id, juryScoreDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 
final JuryScoreDto juryScoreDto = ; // JuryScoreDto | 

try {
    api.battlesControllerSubmitJuryScore(id, juryScoreDto);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerSubmitJuryScore: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **juryScoreDto** | [**JuryScoreDto**](JuryScoreDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **battlesControllerTriggerMoment**
> battlesControllerTriggerMoment(id, momentDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getBataillesApi();
final String id = id_example; // String | 
final MomentDto momentDto = ; // MomentDto | 

try {
    api.battlesControllerTriggerMoment(id, momentDto);
} on DioException catch (e) {
    print('Exception when calling BataillesApi->battlesControllerTriggerMoment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **momentDto** | [**MomentDto**](MomentDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

