# mc_api.api.AuthApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**cancelPairing**](AuthApi.md#cancelpairing) | **DELETE** /api/v1/auth/pairing-codes/current | Cancel open codes
[**changePassword**](AuthApi.md#changepassword) | **PUT** /api/v1/auth/password | Change the owner password
[**createPairingCode**](AuthApi.md#createpairingcode) | **POST** /api/v1/auth/pairing-codes | Issue a pairing code and its QR
[**createWebSessionCode**](AuthApi.md#createwebsessioncode) | **POST** /api/v1/auth/web-session-code | A one-time code that signs the app&#39;s web view in as this device
[**getAuthSettings**](AuthApi.md#getauthsettings) | **GET** /api/v1/auth/settings | Auth settings
[**getMe**](AuthApi.md#getme) | **GET** /api/v1/auth/me | Who the caller is
[**getPairingStatus**](AuthApi.md#getpairingstatus) | **GET** /api/v1/auth/pairing-codes/current | State of the latest code
[**issueToken**](AuthApi.md#issuetoken) | **POST** /api/v1/auth/token | Exchange the owner password for a token
[**joinDemo**](AuthApi.md#joindemo) | **POST** /api/v1/auth/demo-device | Join the public demo: a viewer token without a pairing code
[**listDevices**](AuthApi.md#listdevices) | **GET** /api/v1/auth/devices | Paired app tokens
[**logoutOtherSessions**](AuthApi.md#logoutothersessions) | **POST** /api/v1/auth/sessions/logout-others | End every other browser session
[**pairWithCode**](AuthApi.md#pairwithcode) | **POST** /api/v1/auth/pair | Exchange a one-time pairing code for a token
[**putAuthSettings**](AuthApi.md#putauthsettings) | **PUT** /api/v1/auth/settings | Change auth settings
[**revokeAllDevices**](AuthApi.md#revokealldevices) | **POST** /api/v1/auth/devices/revoke-all | Revoke every device token
[**revokeDevice**](AuthApi.md#revokedevice) | **DELETE** /api/v1/auth/devices/{device_id} | Revoke one device token
[**updateDevice**](AuthApi.md#updatedevice) | **PATCH** /api/v1/auth/devices/{device_id} | Rename a device, change its role or its notification switches


# **cancelPairing**
> Cancelled cancelPairing()

Cancel open codes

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

final api = McApi().getAuthApi();

try {
    final response = api.cancelPairing();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->cancelPairing: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Cancelled**](Cancelled.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **changePassword**
> PasswordChanged changePassword(passwordChange)

Change the owner password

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

final api = McApi().getAuthApi();
final PasswordChange passwordChange = ; // PasswordChange | 

try {
    final response = api.changePassword(passwordChange);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->changePassword: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **passwordChange** | [**PasswordChange**](PasswordChange.md)|  | 

### Return type

[**PasswordChanged**](PasswordChanged.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createPairingCode**
> PairingCodeIssued createPairingCode(pairingCodeRequest)

Issue a pairing code and its QR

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

final api = McApi().getAuthApi();
final PairingCodeRequest pairingCodeRequest = ; // PairingCodeRequest | 

try {
    final response = api.createPairingCode(pairingCodeRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->createPairingCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **pairingCodeRequest** | [**PairingCodeRequest**](PairingCodeRequest.md)|  | 

### Return type

[**PairingCodeIssued**](PairingCodeIssued.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createWebSessionCode**
> WebSessionCode createWebSessionCode()

A one-time code that signs the app's web view in as this device

Revision 8 (feature auth.web_session). Device tokens only: a browser session or the anonymous demo visitor gets 403 token_required. Open the web view at signin_path with code, next (a same-site path such as /repeaters/manage?pubkey=..., default /) and optionally embed=app, theme=light|dark, lang=<code>, as a form POST (application/x-www-form-urlencoded) loaded by the app itself. Since revision 9 a GET or a code in the query string signs nobody in (it only redirects), and a request sent by another site (Sec-Fetch-Site cross-site or same-site, or a foreign Origin) is refused the same way. The server sets its normal session cookie and answers 302 to next. The session has the device's role at every request (owner, viewer; a demo device stays a viewer), lasts 12 hours sliding, and ends when the device is revoked or dropped; a device keeps at most 3 (the oldest ends). The code is single-use, bound to this device and valid for expires_in seconds (60); a bad, used or expired code just redirects without signing in (the page then shows the login, or the demo viewer). A browser already signed in as the owner keeps that session. At most 30 codes per device per 10 minutes, and at most 3 outstanding: a new code voids the device's oldest unused one (429 too_many_attempts with Retry-After past the rate). With MC_AUTH=off a code is still returned and the sign-in page just redirects. Deep links into the web UI and the embed parameters: docs/v3/web-ui-deep-links.md.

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

final api = McApi().getAuthApi();

try {
    final response = api.createWebSessionCode();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->createWebSessionCode: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**WebSessionCode**](WebSessionCode.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getAuthSettings**
> AuthSettings getAuthSettings()

Auth settings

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

final api = McApi().getAuthApi();

try {
    final response = api.getAuthSettings();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->getAuthSettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**AuthSettings**](AuthSettings.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMe**
> Me getMe()

Who the caller is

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

final api = McApi().getAuthApi();

try {
    final response = api.getMe();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->getMe: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Me**](Me.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getPairingStatus**
> PairingStatus getPairingStatus()

State of the latest code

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

final api = McApi().getAuthApi();

try {
    final response = api.getPairingStatus();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->getPairingStatus: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**PairingStatus**](PairingStatus.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **issueToken**
> TokenIssued issueToken(tokenRequest)

Exchange the owner password for a token

### Example
```dart
import 'package:mc_api/api.dart';

final api = McApi().getAuthApi();
final TokenRequest tokenRequest = ; // TokenRequest | 

try {
    final response = api.issueToken(tokenRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->issueToken: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **tokenRequest** | [**TokenRequest**](TokenRequest.md)|  | 

### Return type

[**TokenIssued**](TokenIssued.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **joinDemo**
> DemoDeviceIssued joinDemo(demoDeviceRequest)

Join the public demo: a viewer token without a pairing code

Revision 6 (feature auth.demo_device, advertised only while the server runs as the public demo, MC_DEMO). Elsewhere 404 not_found. The token is a viewer: what an anonymous visitor of the demo web UI may do, with notification switches and client ids of its own (read markers are shared by everyone). A token unused for idle_expiry_seconds (14 days), the least recently used beyond 200 demo devices, and every demo token once the server leaves demo mode, are dropped: the next request is 401 invalid_token. Joins are limited per client address and in total: 429 too_many_attempts with Retry-After.

### Example
```dart
import 'package:mc_api/api.dart';

final api = McApi().getAuthApi();
final DemoDeviceRequest demoDeviceRequest = ; // DemoDeviceRequest | 

try {
    final response = api.joinDemo(demoDeviceRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->joinDemo: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **demoDeviceRequest** | [**DemoDeviceRequest**](DemoDeviceRequest.md)|  | 

### Return type

[**DemoDeviceIssued**](DemoDeviceIssued.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listDevices**
> DeviceList listDevices()

Paired app tokens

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

final api = McApi().getAuthApi();

try {
    final response = api.listDevices();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->listDevices: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**DeviceList**](DeviceList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **logoutOtherSessions**
> Ended logoutOtherSessions()

End every other browser session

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

final api = McApi().getAuthApi();

try {
    final response = api.logoutOtherSessions();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->logoutOtherSessions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Ended**](Ended.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **pairWithCode**
> TokenIssued pairWithCode(pairRequest)

Exchange a one-time pairing code for a token

### Example
```dart
import 'package:mc_api/api.dart';

final api = McApi().getAuthApi();
final PairRequest pairRequest = ; // PairRequest | 

try {
    final response = api.pairWithCode(pairRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->pairWithCode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **pairRequest** | [**PairRequest**](PairRequest.md)|  | 

### Return type

[**TokenIssued**](TokenIssued.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **putAuthSettings**
> AuthSettings putAuthSettings(authSettingsUpdate)

Change auth settings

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

final api = McApi().getAuthApi();
final AuthSettingsUpdate authSettingsUpdate = ; // AuthSettingsUpdate | 

try {
    final response = api.putAuthSettings(authSettingsUpdate);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->putAuthSettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **authSettingsUpdate** | [**AuthSettingsUpdate**](AuthSettingsUpdate.md)|  | 

### Return type

[**AuthSettings**](AuthSettings.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeAllDevices**
> Revoked revokeAllDevices()

Revoke every device token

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

final api = McApi().getAuthApi();

try {
    final response = api.revokeAllDevices();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->revokeAllDevices: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Revoked**](Revoked.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeDevice**
> Revoked revokeDevice(deviceId)

Revoke one device token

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

final api = McApi().getAuthApi();
final int deviceId = 56; // int | 

try {
    final response = api.revokeDevice(deviceId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->revokeDevice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deviceId** | **int**|  | 

### Return type

[**Revoked**](Revoked.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateDevice**
> DeviceEnvelope updateDevice(deviceId, deviceUpdate)

Rename a device, change its role or its notification switches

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

final api = McApi().getAuthApi();
final int deviceId = 56; // int | 
final DeviceUpdate deviceUpdate = ; // DeviceUpdate | 

try {
    final response = api.updateDevice(deviceId, deviceUpdate);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->updateDevice: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deviceId** | **int**|  | 
 **deviceUpdate** | [**DeviceUpdate**](DeviceUpdate.md)|  | 

### Return type

[**DeviceEnvelope**](DeviceEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

