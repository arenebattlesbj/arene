# arene_api_client.api.ScuritDuCompteApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**accountSecurityControllerAlerts**](ScuritDuCompteApi.md#accountsecuritycontrolleralerts) | **GET** /moi/securite/alertes | 
[**accountSecurityControllerChangePassword**](ScuritDuCompteApi.md#accountsecuritycontrollerchangepassword) | **POST** /moi/securite/mot-de-passe | 
[**accountSecurityControllerConfirmEmailChange**](ScuritDuCompteApi.md#accountsecuritycontrollerconfirmemailchange) | **POST** /moi/securite/email/confirmer | 
[**accountSecurityControllerConfirmationCode**](ScuritDuCompteApi.md#accountsecuritycontrollerconfirmationcode) | **POST** /moi/securite/confirmation-code | 
[**accountSecurityControllerCreatorVerificationState**](ScuritDuCompteApi.md#accountsecuritycontrollercreatorverificationstate) | **GET** /moi/securite/verification-createur | 
[**accountSecurityControllerDeleteAccount**](ScuritDuCompteApi.md#accountsecuritycontrollerdeleteaccount) | **DELETE** /moi/securite/compte | 
[**accountSecurityControllerDeletionCode**](ScuritDuCompteApi.md#accountsecuritycontrollerdeletioncode) | **POST** /moi/securite/suppression/code | 
[**accountSecurityControllerDevices**](ScuritDuCompteApi.md#accountsecuritycontrollerdevices) | **GET** /moi/securite/appareils | 
[**accountSecurityControllerLinkIdentity**](ScuritDuCompteApi.md#accountsecuritycontrollerlinkidentity) | **POST** /moi/securite/comptes-lies/{provider} | 
[**accountSecurityControllerOverview**](ScuritDuCompteApi.md#accountsecuritycontrolleroverview) | **GET** /moi/securite | 
[**accountSecurityControllerReportUnknownDevice**](ScuritDuCompteApi.md#accountsecuritycontrollerreportunknowndevice) | **POST** /moi/securite/alertes/{id}/non-moi | 
[**accountSecurityControllerRequestCreatorVerification**](ScuritDuCompteApi.md#accountsecuritycontrollerrequestcreatorverification) | **POST** /moi/securite/verification-createur | 
[**accountSecurityControllerRevokeDevice**](ScuritDuCompteApi.md#accountsecuritycontrollerrevokedevice) | **DELETE** /moi/securite/appareils/{id} | 
[**accountSecurityControllerRevokeOtherDevices**](ScuritDuCompteApi.md#accountsecuritycontrollerrevokeotherdevices) | **DELETE** /moi/securite/appareils | 
[**accountSecurityControllerSetTwoFactor**](ScuritDuCompteApi.md#accountsecuritycontrollersettwofactor) | **PATCH** /moi/securite/deux-etapes | 
[**accountSecurityControllerStartEmailChange**](ScuritDuCompteApi.md#accountsecuritycontrollerstartemailchange) | **POST** /moi/securite/email/demander | 
[**accountSecurityControllerUnlinkIdentity**](ScuritDuCompteApi.md#accountsecuritycontrollerunlinkidentity) | **DELETE** /moi/securite/comptes-lies/{provider} | 
[**accountSecurityControllerUpdatePhone**](ScuritDuCompteApi.md#accountsecuritycontrollerupdatephone) | **PATCH** /moi/securite/telephone | 


# **accountSecurityControllerAlerts**
> List<SecurityAlertResponse> accountSecurityControllerAlerts()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();

try {
    final response = api.accountSecurityControllerAlerts();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerAlerts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;SecurityAlertResponse&gt;**](SecurityAlertResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerChangePassword**
> accountSecurityControllerChangePassword(passwordChangeDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final PasswordChangeDto passwordChangeDto = ; // PasswordChangeDto | 

try {
    api.accountSecurityControllerChangePassword(passwordChangeDto);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerChangePassword: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **passwordChangeDto** | [**PasswordChangeDto**](PasswordChangeDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerConfirmEmailChange**
> accountSecurityControllerConfirmEmailChange(codeDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final CodeDto codeDto = ; // CodeDto | 

try {
    api.accountSecurityControllerConfirmEmailChange(codeDto);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerConfirmEmailChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **codeDto** | [**CodeDto**](CodeDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerConfirmationCode**
> accountSecurityControllerConfirmationCode()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();

try {
    api.accountSecurityControllerConfirmationCode();
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerConfirmationCode: $e\n');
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

# **accountSecurityControllerCreatorVerificationState**
> CreatorVerificationStateResponse accountSecurityControllerCreatorVerificationState()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();

try {
    final response = api.accountSecurityControllerCreatorVerificationState();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerCreatorVerificationState: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CreatorVerificationStateResponse**](CreatorVerificationStateResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerDeleteAccount**
> accountSecurityControllerDeleteAccount(deleteAccountDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final DeleteAccountDto deleteAccountDto = ; // DeleteAccountDto | 

try {
    api.accountSecurityControllerDeleteAccount(deleteAccountDto);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerDeleteAccount: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deleteAccountDto** | [**DeleteAccountDto**](DeleteAccountDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerDeletionCode**
> accountSecurityControllerDeletionCode()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();

try {
    api.accountSecurityControllerDeletionCode();
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerDeletionCode: $e\n');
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

# **accountSecurityControllerDevices**
> List<SecurityDeviceResponse> accountSecurityControllerDevices()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();

try {
    final response = api.accountSecurityControllerDevices();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerDevices: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**List&lt;SecurityDeviceResponse&gt;**](SecurityDeviceResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerLinkIdentity**
> accountSecurityControllerLinkIdentity(provider, identityLinkDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final String provider = provider_example; // String | 
final IdentityLinkDto identityLinkDto = ; // IdentityLinkDto | 

try {
    api.accountSecurityControllerLinkIdentity(provider, identityLinkDto);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerLinkIdentity: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **provider** | **String**|  | 
 **identityLinkDto** | [**IdentityLinkDto**](IdentityLinkDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerOverview**
> SecurityOverviewResponse accountSecurityControllerOverview()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();

try {
    final response = api.accountSecurityControllerOverview();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerOverview: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SecurityOverviewResponse**](SecurityOverviewResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerReportUnknownDevice**
> accountSecurityControllerReportUnknownDevice(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final String id = id_example; // String | 

try {
    api.accountSecurityControllerReportUnknownDevice(id);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerReportUnknownDevice: $e\n');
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

# **accountSecurityControllerRequestCreatorVerification**
> CreatorVerificationRequestResponse accountSecurityControllerRequestCreatorVerification(creatorVerificationDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final CreatorVerificationDto creatorVerificationDto = ; // CreatorVerificationDto | 

try {
    final response = api.accountSecurityControllerRequestCreatorVerification(creatorVerificationDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerRequestCreatorVerification: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **creatorVerificationDto** | [**CreatorVerificationDto**](CreatorVerificationDto.md)|  | 

### Return type

[**CreatorVerificationRequestResponse**](CreatorVerificationRequestResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerRevokeDevice**
> accountSecurityControllerRevokeDevice(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final String id = id_example; // String | 

try {
    api.accountSecurityControllerRevokeDevice(id);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerRevokeDevice: $e\n');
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

# **accountSecurityControllerRevokeOtherDevices**
> accountSecurityControllerRevokeOtherDevices()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();

try {
    api.accountSecurityControllerRevokeOtherDevices();
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerRevokeOtherDevices: $e\n');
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

# **accountSecurityControllerSetTwoFactor**
> accountSecurityControllerSetTwoFactor(twoFactorDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final TwoFactorDto twoFactorDto = ; // TwoFactorDto | 

try {
    api.accountSecurityControllerSetTwoFactor(twoFactorDto);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerSetTwoFactor: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **twoFactorDto** | [**TwoFactorDto**](TwoFactorDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerStartEmailChange**
> accountSecurityControllerStartEmailChange(emailChangeDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final EmailChangeDto emailChangeDto = ; // EmailChangeDto | 

try {
    api.accountSecurityControllerStartEmailChange(emailChangeDto);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerStartEmailChange: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **emailChangeDto** | [**EmailChangeDto**](EmailChangeDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerUnlinkIdentity**
> accountSecurityControllerUnlinkIdentity(provider, reauthenticationDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final String provider = provider_example; // String | 
final ReauthenticationDto reauthenticationDto = ; // ReauthenticationDto | 

try {
    api.accountSecurityControllerUnlinkIdentity(provider, reauthenticationDto);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerUnlinkIdentity: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **provider** | **String**|  | 
 **reauthenticationDto** | [**ReauthenticationDto**](ReauthenticationDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **accountSecurityControllerUpdatePhone**
> accountSecurityControllerUpdatePhone(phoneDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getScuritDuCompteApi();
final PhoneDto phoneDto = ; // PhoneDto | 

try {
    api.accountSecurityControllerUpdatePhone(phoneDto);
} on DioException catch (e) {
    print('Exception when calling ScuritDuCompteApi->accountSecurityControllerUpdatePhone: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **phoneDto** | [**PhoneDto**](PhoneDto.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

