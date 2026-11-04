# arene_api_client.api.PublicationsApi

## Load the API package
```dart
import 'package:arene_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**postsControllerAddComment**](PublicationsApi.md#postscontrolleraddcomment) | **POST** /posts/{id}/comments | 
[**postsControllerCommentReplies**](PublicationsApi.md#postscontrollercommentreplies) | **GET** /posts/comments/{id}/replies | 
[**postsControllerComments**](PublicationsApi.md#postscontrollercomments) | **GET** /posts/{id}/comments | 
[**postsControllerCreate**](PublicationsApi.md#postscontrollercreate) | **POST** /posts | 
[**postsControllerFeed**](PublicationsApi.md#postscontrollerfeed) | **GET** /posts | 
[**postsControllerGet**](PublicationsApi.md#postscontrollerget) | **GET** /posts/{id} | 
[**postsControllerLike**](PublicationsApi.md#postscontrollerlike) | **POST** /posts/{id}/like | 
[**postsControllerLikeComment**](PublicationsApi.md#postscontrollerlikecomment) | **POST** /posts/comments/{id}/like | 
[**postsControllerNewPostsCount**](PublicationsApi.md#postscontrollernewpostscount) | **GET** /posts/nouveautes | 
[**postsControllerPinComment**](PublicationsApi.md#postscontrollerpincomment) | **POST** /posts/comments/{id}/pin | 
[**postsControllerSave**](PublicationsApi.md#postscontrollersave) | **POST** /posts/{id}/save | 
[**postsControllerSaved**](PublicationsApi.md#postscontrollersaved) | **GET** /posts/saved | 
[**postsControllerUnlike**](PublicationsApi.md#postscontrollerunlike) | **DELETE** /posts/{id}/like | 
[**postsControllerUnlikeComment**](PublicationsApi.md#postscontrollerunlikecomment) | **DELETE** /posts/comments/{id}/like | 
[**postsControllerUnpinComment**](PublicationsApi.md#postscontrollerunpincomment) | **DELETE** /posts/comments/{id}/pin | 
[**postsControllerUnsave**](PublicationsApi.md#postscontrollerunsave) | **DELETE** /posts/{id}/save | 
[**postsControllerWithdraw**](PublicationsApi.md#postscontrollerwithdraw) | **DELETE** /posts/{id} | 
[**postsControllerWithdrawComment**](PublicationsApi.md#postscontrollerwithdrawcomment) | **DELETE** /posts/comments/{id} | 


# **postsControllerAddComment**
> CommentResponse postsControllerAddComment(id, idempotencyKey, createCommentDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 
final String idempotencyKey = idempotencyKey_example; // String | 
final CreateCommentDto createCommentDto = ; // CreateCommentDto | 

try {
    final response = api.postsControllerAddComment(id, idempotencyKey, createCommentDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerAddComment: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **idempotencyKey** | **String**|  | 
 **createCommentDto** | [**CreateCommentDto**](CreateCommentDto.md)|  | 

### Return type

[**CommentResponse**](CommentResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerCommentReplies**
> CommentPageResponse postsControllerCommentReplies(id, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 
final num limit = 8.14; // num | 

try {
    final response = api.postsControllerCommentReplies(id, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerCommentReplies: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **limit** | **num**|  | 

### Return type

[**CommentPageResponse**](CommentPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerComments**
> CommentPageResponse postsControllerComments(id, limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 
final num limit = 8.14; // num | 

try {
    final response = api.postsControllerComments(id, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerComments: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 
 **limit** | **num**|  | 

### Return type

[**CommentPageResponse**](CommentPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerCreate**
> PostResponse postsControllerCreate(idempotencyKey, createPostDto)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String idempotencyKey = idempotencyKey_example; // String | 
final CreatePostDto createPostDto = ; // CreatePostDto | 

try {
    final response = api.postsControllerCreate(idempotencyKey, createPostDto);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerCreate: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **idempotencyKey** | **String**|  | 
 **createPostDto** | [**CreatePostDto**](CreatePostDto.md)|  | 

### Return type

[**PostResponse**](PostResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerFeed**
> ContentPageResponse postsControllerFeed(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final num limit = 8.14; // num | 

try {
    final response = api.postsControllerFeed(limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerFeed: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 

### Return type

[**ContentPageResponse**](ContentPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerGet**
> PostResponse postsControllerGet(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    final response = api.postsControllerGet(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerGet: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**PostResponse**](PostResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerLike**
> LikeResponse postsControllerLike(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    final response = api.postsControllerLike(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerLike: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**LikeResponse**](LikeResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerLikeComment**
> postsControllerLikeComment(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    api.postsControllerLikeComment(id);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerLikeComment: $e\n');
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

# **postsControllerNewPostsCount**
> NewPostsCountResponse postsControllerNewPostsCount()



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();

try {
    final response = api.postsControllerNewPostsCount();
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerNewPostsCount: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NewPostsCountResponse**](NewPostsCountResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerPinComment**
> postsControllerPinComment(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    api.postsControllerPinComment(id);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerPinComment: $e\n');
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

# **postsControllerSave**
> SaveResponse postsControllerSave(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    final response = api.postsControllerSave(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerSave: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**SaveResponse**](SaveResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerSaved**
> ContentPageResponse postsControllerSaved(limit)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final num limit = 8.14; // num | 

try {
    final response = api.postsControllerSaved(limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerSaved: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **num**|  | 

### Return type

[**ContentPageResponse**](ContentPageResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerUnlike**
> LikeResponse postsControllerUnlike(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    final response = api.postsControllerUnlike(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerUnlike: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**LikeResponse**](LikeResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerUnlikeComment**
> postsControllerUnlikeComment(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    api.postsControllerUnlikeComment(id);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerUnlikeComment: $e\n');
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

# **postsControllerUnpinComment**
> postsControllerUnpinComment(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    api.postsControllerUnpinComment(id);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerUnpinComment: $e\n');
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

# **postsControllerUnsave**
> SaveResponse postsControllerUnsave(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    final response = api.postsControllerUnsave(id);
    print(response);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerUnsave: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **id** | **String**|  | 

### Return type

[**SaveResponse**](SaveResponse.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **postsControllerWithdraw**
> postsControllerWithdraw(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    api.postsControllerWithdraw(id);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerWithdraw: $e\n');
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

# **postsControllerWithdrawComment**
> postsControllerWithdrawComment(id)



### Example
```dart
import 'package:arene_api_client/api.dart';

final api = AreneApiClient().getPublicationsApi();
final String id = id_example; // String | 

try {
    api.postsControllerWithdrawComment(id);
} on DioException catch (e) {
    print('Exception when calling PublicationsApi->postsControllerWithdrawComment: $e\n');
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

