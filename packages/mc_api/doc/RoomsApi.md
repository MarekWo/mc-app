# mc_api.api.RoomsApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getRoom**](RoomsApi.md#getroom) | **GET** /api/v1/rooms/{public_key} | One room server
[**listRooms**](RoomsApi.md#listrooms) | **GET** /api/v1/rooms | Room servers
[**loginRoom**](RoomsApi.md#loginroom) | **POST** /api/v1/rooms/{public_key}/login | Log in to a room
[**logoutRoom**](RoomsApi.md#logoutroom) | **POST** /api/v1/rooms/{public_key}/logout | Log out of a room
[**updateRoom**](RoomsApi.md#updateroom) | **PATCH** /api/v1/rooms/{public_key} | Saved password, auto-login, what viewers may do, mute


# **getRoom**
> RoomEnvelope getRoom(publicKey)

One room server

404 also for a room not shared with viewers.

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getRoomsApi();
final String publicKey = publicKey_example; // String | 

try {
    final response = api.getRoom(publicKey);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RoomsApi->getRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 

### Return type

[**RoomEnvelope**](RoomEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listRooms**
> RoomList listRooms()

Room servers

Owners: every room server contact. Viewers: the rooms shared with them, without the owner-only fields.

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getRoomsApi();

try {
    final response = api.listRooms();
    print(response);
} on DioException catch (e) {
    print('Exception when calling RoomsApi->listRooms: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RoomList**](RoomList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **loginRoom**
> OperationEnvelope loginRoom(publicKey, roomLogin, xMCRadio)

Log in to a room

Starts a room.login operation; follow it like any other. A wrong password and an unreachable room both fail with RadioTimeout; a room with read-only access may grant the guest role to any password.

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getRoomsApi();
final String publicKey = publicKey_example; // String | 
final RoomLogin roomLogin = ; // RoomLogin | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.loginRoom(publicKey, roomLogin, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RoomsApi->loginRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **roomLogin** | [**RoomLogin**](RoomLogin.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**OperationEnvelope**](OperationEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **logoutRoom**
> RoomEnvelope logoutRoom(publicKey, xMCRadio)

Log out of a room

Local: the room keeps the login and may still push posts (they are stored). Turns auto_login off.

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getRoomsApi();
final String publicKey = publicKey_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.logoutRoom(publicKey, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RoomsApi->logoutRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**RoomEnvelope**](RoomEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateRoom**
> RoomEnvelope updateRoom(publicKey, roomUpdate, xMCRadio)

Saved password, auto-login, what viewers may do, mute

### Example
```dart
import 'package:mc_api/api.dart';
// TODO Configure API key authorization: browserSession
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('browserSession').apiKeyPrefix = 'Bearer';
// TODO Configure API key authorization: deviceToken
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKey = 'YOUR_API_KEY';
// uncomment below to setup prefix (e.g. Bearer) for API key, if needed
//defaultApiClient.getAuthentication<ApiKeyAuth>('deviceToken').apiKeyPrefix = 'Bearer';

final api = McApi().getRoomsApi();
final String publicKey = publicKey_example; // String | 
final RoomUpdate roomUpdate = ; // RoomUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateRoom(publicKey, roomUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RoomsApi->updateRoom: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **roomUpdate** | [**RoomUpdate**](RoomUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**RoomEnvelope**](RoomEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

