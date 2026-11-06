# arene_api_client.api.ProfilsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**creatorApplicationControllerMine**](ProfilsApi.md#creatorapplicationcontrollermine) | **GET** /profiles/me/creator-application | 
[**creatorApplicationControllerSubmit**](ProfilsApi.md#creatorapplicationcontrollersubmit) | **POST** /profiles/me/creator-application | 
[**profilesControllerById**](ProfilsApi.md#profilescontrollerbyid) | **GET** /profiles/{id} | 
[**profilesControllerCommunities**](ProfilsApi.md#profilescontrollercommunities) | **GET** /profiles/communities | 
[**profilesControllerFollow**](ProfilsApi.md#profilescontrollerfollow) | **POST** /profiles/{id}/follow | 
[**profilesControllerFollowers**](ProfilsApi.md#profilescontrollerfollowers) | **GET** /profiles/{id}/followers | 
[**profilesControllerFollowing**](ProfilsApi.md#profilescontrollerfollowing) | **GET** /profiles/{id}/following | 
[**profilesControllerJoinTribe**](ProfilsApi.md#profilescontrollerjointribe) | **POST** /profiles/{id}/tribe-membership | 
[**profilesControllerLeaveTribe**](ProfilsApi.md#profilescontrollerleavetribe) | **DELETE** /profiles/{id}/tribe-membership | 
[**profilesControllerMe**](ProfilsApi.md#profilescontrollerme) | **GET** /profiles/me | 
[**profilesControllerTribe**](ProfilsApi.md#profilescontrollertribe) | **GET** /profiles/{id}/tribe | 
[**profilesControllerUnfollow**](ProfilsApi.md#profilescontrollerunfollow) | **DELETE** /profiles/{id}/follow | 
[**profilesControllerUpdate**](ProfilsApi.md#profilescontrollerupdate) | **PATCH** /profiles/me | 


# **creatorApplicationControllerMine**
> creatorApplicationControllerMine()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();

try {
    api.creatorApplicationControllerMine();
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->creatorApplicationControllerMine: $e\n');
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

# **creatorApplicationControllerSubmit**
> CreatorApplicationResponse creatorApplicationControllerSubmit(idempotencyKey, submitCreatorApplicationDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String idempotencyKey = idempotencyKey_example; // String | 
final SubmitCreatorApplicationDto submitCreatorApplicationDto = ; // SubmitCreatorApplicationDto | 

try {
    final response = api.creatorApplicationControllerSubmit(idempotencyKey, submitCreatorApplicationDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->creatorApplicationControllerSubmit: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **submitCreatorApplicationDto** | [**SubmitCreatorApplicationDto**](SubmitCreatorApplicationDto.md)|  | 

### Return type

[**CreatorApplicationResponse**](CreatorApplicationResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **profilesControllerById**
> ProfileResponse profilesControllerById(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String id = id_example; // String | 

try {
    final response = api.profilesControllerById(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerById: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**ProfileResponse**](ProfileResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **profilesControllerCommunities**
> profilesControllerCommunities()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();

try {
    api.profilesControllerCommunities();
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerCommunities: $e\n');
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

# **profilesControllerFollow**
> ProfileResponse profilesControllerFollow(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String id = id_example; // String | 

try {
    final response = api.profilesControllerFollow(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerFollow: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**ProfileResponse**](ProfileResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **profilesControllerFollowers**
> ProfileConnectionsPageResponse profilesControllerFollowers(id, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String id = id_example; // String | 
final num limit = 8.14; // num | 

try {
    final response = api.profilesControllerFollowers(id, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerFollowers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **limit** | **num**|  | 

### Return type

[**ProfileConnectionsPageResponse**](ProfileConnectionsPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **profilesControllerFollowing**
> ProfileConnectionsPageResponse profilesControllerFollowing(id, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String id = id_example; // String | 
final num limit = 8.14; // num | 

try {
    final response = api.profilesControllerFollowing(id, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerFollowing: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **limit** | **num**|  | 

### Return type

[**ProfileConnectionsPageResponse**](ProfileConnectionsPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **profilesControllerJoinTribe**
> profilesControllerJoinTribe(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String id = id_example; // String | 

try {
    api.profilesControllerJoinTribe(id);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerJoinTribe: $e\n');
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

# **profilesControllerLeaveTribe**
> profilesControllerLeaveTribe(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String id = id_example; // String | 

try {
    api.profilesControllerLeaveTribe(id);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerLeaveTribe: $e\n');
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

# **profilesControllerMe**
> ProfileResponse profilesControllerMe()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();

try {
    final response = api.profilesControllerMe();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerMe: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ProfileResponse**](ProfileResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **profilesControllerTribe**
> profilesControllerTribe(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String id = id_example; // String | 

try {
    api.profilesControllerTribe(id);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerTribe: $e\n');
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

# **profilesControllerUnfollow**
> ProfileResponse profilesControllerUnfollow(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final String id = id_example; // String | 

try {
    final response = api.profilesControllerUnfollow(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerUnfollow: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**ProfileResponse**](ProfileResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **profilesControllerUpdate**
> ProfileResponse profilesControllerUpdate(updateProfileDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getProfilsApi();
final UpdateProfileDto updateProfileDto = ; // UpdateProfileDto | 

try {
    final response = api.profilesControllerUpdate(updateProfileDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfilsApi->profilesControllerUpdate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **updateProfileDto** | [**UpdateProfileDto**](UpdateProfileDto.md)|  | 

### Return type

[**ProfileResponse**](ProfileResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

