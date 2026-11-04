# arene_api_client.api.AuthentificationApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**authControllerFacebook**](AuthentificationApi.md#authcontrollerfacebook) | **POST** /auth/facebook | 
[**authControllerForgotPassword**](AuthentificationApi.md#authcontrollerforgotpassword) | **POST** /auth/mot-de-passe-oublie | 
[**authControllerGoogle**](AuthentificationApi.md#authcontrollergoogle) | **POST** /auth/google | 
[**authControllerLogin**](AuthentificationApi.md#authcontrollerlogin) | **POST** /auth/connexion | 
[**authControllerLogout**](AuthentificationApi.md#authcontrollerlogout) | **POST** /auth/deconnexion | 
[**authControllerRefresh**](AuthentificationApi.md#authcontrollerrefresh) | **POST** /auth/renouveler | 
[**authControllerRegister**](AuthentificationApi.md#authcontrollerregister) | **POST** /auth/inscription | 
[**authControllerResendVerification**](AuthentificationApi.md#authcontrollerresendverification) | **POST** /auth/verification/renvoyer | 
[**authControllerResetPassword**](AuthentificationApi.md#authcontrollerresetpassword) | **POST** /auth/nouveau-mot-de-passe | 
[**authControllerRestoreAccount**](AuthentificationApi.md#authcontrollerrestoreaccount) | **POST** /auth/restaurer | 
[**authControllerVerify**](AuthentificationApi.md#authcontrollerverify) | **POST** /auth/verification | 
[**authControllerVerifyLoginChallenge**](AuthentificationApi.md#authcontrollerverifyloginchallenge) | **POST** /auth/connexion/verification | 


# **authControllerFacebook**
> AuthControllerLogin201Response authControllerFacebook(socialLoginDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final SocialLoginDto socialLoginDto = ; // SocialLoginDto | 

try {
    final response = api.authControllerFacebook(socialLoginDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerFacebook: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **socialLoginDto** | [**SocialLoginDto**](SocialLoginDto.md)|  | 

### Return type

[**AuthControllerLogin201Response**](AuthControllerLogin201Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerForgotPassword**
> MessageResponse authControllerForgotPassword(forgotPasswordDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final ForgotPasswordDto forgotPasswordDto = ; // ForgotPasswordDto | 

try {
    final response = api.authControllerForgotPassword(forgotPasswordDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerForgotPassword: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **forgotPasswordDto** | [**ForgotPasswordDto**](ForgotPasswordDto.md)|  | 

### Return type

[**MessageResponse**](MessageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerGoogle**
> AuthControllerLogin201Response authControllerGoogle(socialLoginDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final SocialLoginDto socialLoginDto = ; // SocialLoginDto | 

try {
    final response = api.authControllerGoogle(socialLoginDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerGoogle: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **socialLoginDto** | [**SocialLoginDto**](SocialLoginDto.md)|  | 

### Return type

[**AuthControllerLogin201Response**](AuthControllerLogin201Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerLogin**
> AuthControllerLogin201Response authControllerLogin(loginDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final LoginDto loginDto = ; // LoginDto | 

try {
    final response = api.authControllerLogin(loginDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerLogin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **loginDto** | [**LoginDto**](LoginDto.md)|  | 

### Return type

[**AuthControllerLogin201Response**](AuthControllerLogin201Response.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerLogout**
> authControllerLogout(logoutDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final LogoutDto logoutDto = ; // LogoutDto | 

try {
    api.authControllerLogout(logoutDto);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerLogout: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **logoutDto** | [**LogoutDto**](LogoutDto.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerRefresh**
> AuthTokensResponse authControllerRefresh(refreshDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final RefreshDto refreshDto = ; // RefreshDto | 

try {
    final response = api.authControllerRefresh(refreshDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerRefresh: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **refreshDto** | [**RefreshDto**](RefreshDto.md)|  | 

### Return type

[**AuthTokensResponse**](AuthTokensResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerRegister**
> MessageResponse authControllerRegister(registerDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final RegisterDto registerDto = ; // RegisterDto | 

try {
    final response = api.authControllerRegister(registerDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerRegister: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **registerDto** | [**RegisterDto**](RegisterDto.md)|  | 

### Return type

[**MessageResponse**](MessageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerResendVerification**
> MessageResponse authControllerResendVerification(resendVerificationDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final ResendVerificationDto resendVerificationDto = ; // ResendVerificationDto | 

try {
    final response = api.authControllerResendVerification(resendVerificationDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerResendVerification: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **resendVerificationDto** | [**ResendVerificationDto**](ResendVerificationDto.md)|  | 

### Return type

[**MessageResponse**](MessageResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerResetPassword**
> authControllerResetPassword(resetPasswordDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final ResetPasswordDto resetPasswordDto = ; // ResetPasswordDto | 

try {
    api.authControllerResetPassword(resetPasswordDto);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerResetPassword: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **resetPasswordDto** | [**ResetPasswordDto**](ResetPasswordDto.md)|  | 

### Return type

void (empty response body)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerRestoreAccount**
> AuthTokensResponse authControllerRestoreAccount(restoreAccountDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final RestoreAccountDto restoreAccountDto = ; // RestoreAccountDto | 

try {
    final response = api.authControllerRestoreAccount(restoreAccountDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerRestoreAccount: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **restoreAccountDto** | [**RestoreAccountDto**](RestoreAccountDto.md)|  | 

### Return type

[**AuthTokensResponse**](AuthTokensResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerVerify**
> AuthTokensResponse authControllerVerify(verificationDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final VerificationDto verificationDto = ; // VerificationDto | 

try {
    final response = api.authControllerVerify(verificationDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerVerify: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **verificationDto** | [**VerificationDto**](VerificationDto.md)|  | 

### Return type

[**AuthTokensResponse**](AuthTokensResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **authControllerVerifyLoginChallenge**
> AuthTokensResponse authControllerVerifyLoginChallenge(loginChallengeDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getAuthentificationApi();
final LoginChallengeDto loginChallengeDto = ; // LoginChallengeDto | 

try {
    final response = api.authControllerVerifyLoginChallenge(loginChallengeDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthentificationApi->authControllerVerifyLoginChallenge: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **loginChallengeDto** | [**LoginChallengeDto**](LoginChallengeDto.md)|  | 

### Return type

[**AuthTokensResponse**](AuthTokensResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

