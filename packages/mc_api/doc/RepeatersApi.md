# mc_api.api.RepeatersApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addRepeater**](RepeatersApi.md#addrepeater) | **POST** /api/v1/repeaters | Add a repeater or room server contact
[**deleteRepeater**](RepeatersApi.md#deleterepeater) | **DELETE** /api/v1/repeaters/{public_key} | Take it off the list, with its password
[**getRepeater**](RepeatersApi.md#getrepeater) | **GET** /api/v1/repeaters/{public_key} | One of them
[**getRepeaterSession**](RepeatersApi.md#getrepeatersession) | **GET** /api/v1/repeaters/{public_key}/session | The session with any repeater (revision 7)
[**listRepeaterSessions**](RepeatersApi.md#listrepeatersessions) | **GET** /api/v1/repeaters/sessions | Every open session (revision 7)
[**listRepeaters**](RepeatersApi.md#listrepeaters) | **GET** /api/v1/repeaters | Repeaters and rooms the owner administers
[**updateRepeater**](RepeatersApi.md#updaterepeater) | **PATCH** /api/v1/repeaters/{public_key} | Save or forget the password


# **addRepeater**
> RepeaterEnvelope addRepeater(repeaterCreate, xMCRadio)

Add a repeater or room server contact

400: the contact is of another type; 404: no such contact; 409 repeater_exists.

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

final api = McApi().getRepeatersApi();
final RepeaterCreate repeaterCreate = ; // RepeaterCreate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.addRepeater(repeaterCreate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RepeatersApi->addRepeater: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **repeaterCreate** | [**RepeaterCreate**](RepeaterCreate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**RepeaterEnvelope**](RepeaterEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteRepeater**
> RepeaterDeleted deleteRepeater(publicKey, xMCRadio)

Take it off the list, with its password

The contact and the session stay.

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

final api = McApi().getRepeatersApi();
final String publicKey = publicKey_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.deleteRepeater(publicKey, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RepeatersApi->deleteRepeater: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**RepeaterDeleted**](RepeaterDeleted.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getRepeater**
> RepeaterEnvelope getRepeater(publicKey)

One of them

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

final api = McApi().getRepeatersApi();
final String publicKey = publicKey_example; // String | 

try {
    final response = api.getRepeater(publicKey);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RepeatersApi->getRepeater: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 

### Return type

[**RepeaterEnvelope**](RepeaterEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getRepeaterSession**
> RepeaterSessionInfo getRepeaterSession(publicKey)

The session with any repeater (revision 7)

Feature repeaters.sessions. Any repeater or room server known as a contact, saved in the list or not; logged_in false when there is no session. 404: no such contact, or one of another type.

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

final api = McApi().getRepeatersApi();
final String publicKey = publicKey_example; // String | 

try {
    final response = api.getRepeaterSession(publicKey);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RepeatersApi->getRepeaterSession: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 

### Return type

[**RepeaterSessionInfo**](RepeaterSessionInfo.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listRepeaterSessions**
> RepeaterSessionList listRepeaterSessions()

Every open session (revision 7)

Feature repeaters.sessions. The repeaters and room servers this radio is logged in to, saved in the list or not (a login without save is not in GET /repeaters). In memory, nothing is sent.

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

final api = McApi().getRepeatersApi();

try {
    final response = api.listRepeaterSessions();
    print(response);
} on DioException catch (e) {
    print('Exception when calling RepeatersApi->listRepeaterSessions: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RepeaterSessionList**](RepeaterSessionList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listRepeaters**
> RepeaterList listRepeaters()

Repeaters and rooms the owner administers

The stored list and the sessions in memory; nothing is sent. Changes: repeater.changed (also at a login and a logout) and repeater.removed. A session that ends with the connection or a restart has no event.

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

final api = McApi().getRepeatersApi();

try {
    final response = api.listRepeaters();
    print(response);
} on DioException catch (e) {
    print('Exception when calling RepeatersApi->listRepeaters: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**RepeaterList**](RepeaterList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateRepeater**
> RepeaterEnvelope updateRepeater(publicKey, repeaterUpdate, xMCRadio)

Save or forget the password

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

final api = McApi().getRepeatersApi();
final String publicKey = publicKey_example; // String | 
final RepeaterUpdate repeaterUpdate = ; // RepeaterUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateRepeater(publicKey, repeaterUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling RepeatersApi->updateRepeater: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **repeaterUpdate** | [**RepeaterUpdate**](RepeaterUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**RepeaterEnvelope**](RepeaterEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

