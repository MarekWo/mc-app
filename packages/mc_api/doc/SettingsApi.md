# mc_api.api.SettingsApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**clearDefaultAnalyzer**](SettingsApi.md#cleardefaultanalyzer) | **DELETE** /api/v1/analyzers/default | No default analyzer
[**createAnalyzer**](SettingsApi.md#createanalyzer) | **POST** /api/v1/analyzers | Add a packet analyzer link
[**createObserverBroker**](SettingsApi.md#createobserverbroker) | **POST** /api/v1/observer/brokers | Add an MQTT broker
[**deleteAnalyzer**](SettingsApi.md#deleteanalyzer) | **DELETE** /api/v1/analyzers/{analyzer_id} | Remove an analyzer
[**deleteObserverBroker**](SettingsApi.md#deleteobserverbroker) | **DELETE** /api/v1/observer/brokers/{broker_id} | Remove an MQTT broker
[**getChatSettings**](SettingsApi.md#getchatsettings) | **GET** /api/v1/settings/chat | Chat settings (revision 7)
[**getObserver**](SettingsApi.md#getobserver) | **GET** /api/v1/observer | The MQTT observer: settings, live status, brokers and presets
[**getSettings**](SettingsApi.md#getsettings) | **GET** /api/v1/settings | Settings of this server
[**setDefaultAnalyzer**](SettingsApi.md#setdefaultanalyzer) | **PUT** /api/v1/analyzers/default | Choose the default analyzer
[**updateAnalyzer**](SettingsApi.md#updateanalyzer) | **PATCH** /api/v1/analyzers/{analyzer_id} | Rename, change the link or switch an analyzer on or off
[**updateChatSettings**](SettingsApi.md#updatechatsettings) | **PATCH** /api/v1/settings/chat | Change the chat settings (revision 7)
[**updateObserverBroker**](SettingsApi.md#updateobserverbroker) | **PATCH** /api/v1/observer/brokers/{broker_id} | Change an MQTT broker
[**updateObserverSettings**](SettingsApi.md#updateobserversettings) | **PATCH** /api/v1/observer/settings | Change the observer settings
[**updateSettings**](SettingsApi.md#updatesettings) | **PATCH** /api/v1/settings | Change settings of this server


# **clearDefaultAnalyzer**
> AnalyzerList clearDefaultAnalyzer(xMCRadio)

No default analyzer

Revision 10. Answers all analyzers, switched-off ones included.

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

final api = McApi().getSettingsApi();
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.clearDefaultAnalyzer(xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->clearDefaultAnalyzer: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**AnalyzerList**](AnalyzerList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createAnalyzer**
> AnalyzerEnvelope createAnalyzer(analyzerCreate, xMCRadio)

Add a packet analyzer link

Revision 10 (feature analyzers.write). 400: a missing or bad field. 409 conflict: the name is taken. An analyzer.changed event follows.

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

final api = McApi().getSettingsApi();
final AnalyzerCreate analyzerCreate = ; // AnalyzerCreate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.createAnalyzer(analyzerCreate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->createAnalyzer: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **analyzerCreate** | [**AnalyzerCreate**](AnalyzerCreate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**AnalyzerEnvelope**](AnalyzerEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createObserverBroker**
> ObserverBrokerEnvelope createObserverBroker(observerBrokerCreate, xMCRadio)

Add an MQTT broker

Revision 10. A preset ({\"preset\": \"<id>\"}) or a broker typed in by hand (name, host...). 409 conflict: the name is taken. It connects in the background: watch connected and last_error.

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

final api = McApi().getSettingsApi();
final ObserverBrokerCreate observerBrokerCreate = ; // ObserverBrokerCreate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.createObserverBroker(observerBrokerCreate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->createObserverBroker: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **observerBrokerCreate** | [**ObserverBrokerCreate**](ObserverBrokerCreate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ObserverBrokerEnvelope**](ObserverBrokerEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteAnalyzer**
> AnalyzerList deleteAnalyzer(analyzerId, xMCRadio)

Remove an analyzer

Revision 10. Answers all analyzers, switched-off ones included.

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

final api = McApi().getSettingsApi();
final int analyzerId = 56; // int | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.deleteAnalyzer(analyzerId, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->deleteAnalyzer: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **analyzerId** | **int**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**AnalyzerList**](AnalyzerList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteObserverBroker**
> ObserverBrokerList deleteObserverBroker(brokerId, xMCRadio)

Remove an MQTT broker

Revision 10. Answers the brokers left.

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

final api = McApi().getSettingsApi();
final int brokerId = 56; // int | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.deleteObserverBroker(brokerId, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->deleteObserverBroker: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **brokerId** | **int**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ObserverBrokerList**](ObserverBrokerList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getChatSettings**
> ChatSettingsEnvelope getChatSettings()

Chat settings (revision 7)

Feature settings.chat. What the web UI uses when quoting and showing routes, for clients that want to do the same. A change is a setting.changed with the id chat.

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

final api = McApi().getSettingsApi();

try {
    final response = api.getChatSettings();
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->getChatSettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ChatSettingsEnvelope**](ChatSettingsEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getObserver**
> Observer getObserver()

The MQTT observer: settings, live status, brokers and presets

Revision 10 (feature observer). The web UI's Settings > Observer. Live state: the observer_status frame of /ws (owners, revision 10) carries the ObserverLive fields and per broker id, connected and last_error, when they change (not the packet counters alone); no replay, so read this when a screen opens and after a reconnect. Configuration changes come as events: observer_broker.changed and .removed (id: the broker id), setting.changed with id observer_settings. Passwords and tokens are never returned (has_password).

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

final api = McApi().getSettingsApi();

try {
    final response = api.getObserver();
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->getObserver: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Observer**](Observer.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getSettings**
> SettingsEnvelope getSettings()

Settings of this server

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

final api = McApi().getSettingsApi();

try {
    final response = api.getSettings();
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->getSettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**SettingsEnvelope**](SettingsEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setDefaultAnalyzer**
> AnalyzerList setDefaultAnalyzer(analyzerDefault, xMCRadio)

Choose the default analyzer

Revision 10. At most one is the default. Answers all analyzers, switched-off ones included.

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

final api = McApi().getSettingsApi();
final AnalyzerDefault analyzerDefault = ; // AnalyzerDefault | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.setDefaultAnalyzer(analyzerDefault, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->setDefaultAnalyzer: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **analyzerDefault** | [**AnalyzerDefault**](AnalyzerDefault.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**AnalyzerList**](AnalyzerList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateAnalyzer**
> AnalyzerEnvelope updateAnalyzer(analyzerId, analyzerUpdate, xMCRadio)

Rename, change the link or switch an analyzer on or off

Revision 10. 409 conflict: the name is taken. A switched-off analyzer keeps is_default but is not offered for message links.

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

final api = McApi().getSettingsApi();
final int analyzerId = 56; // int | 
final AnalyzerUpdate analyzerUpdate = ; // AnalyzerUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateAnalyzer(analyzerId, analyzerUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->updateAnalyzer: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **analyzerId** | **int**|  | 
 **analyzerUpdate** | [**AnalyzerUpdate**](AnalyzerUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**AnalyzerEnvelope**](AnalyzerEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateChatSettings**
> ChatSettingsEnvelope updateChatSettings(chatSettingsUpdate, xMCRadio)

Change the chat settings (revision 7)

What is absent stays; an unknown field or a bad value changes nothing (400). The web UI sees the change at its next start.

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

final api = McApi().getSettingsApi();
final ChatSettingsUpdate chatSettingsUpdate = ; // ChatSettingsUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateChatSettings(chatSettingsUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->updateChatSettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **chatSettingsUpdate** | [**ChatSettingsUpdate**](ChatSettingsUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ChatSettingsEnvelope**](ChatSettingsEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateObserverBroker**
> ObserverBrokerEnvelope updateObserverBroker(brokerId, observerBrokerUpdate, xMCRadio)

Change an MQTT broker

Revision 10. Partial; the password stays unless sent. 409 conflict: the name is taken.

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

final api = McApi().getSettingsApi();
final int brokerId = 56; // int | 
final ObserverBrokerUpdate observerBrokerUpdate = ; // ObserverBrokerUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateObserverBroker(brokerId, observerBrokerUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->updateObserverBroker: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **brokerId** | **int**|  | 
 **observerBrokerUpdate** | [**ObserverBrokerUpdate**](ObserverBrokerUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ObserverBrokerEnvelope**](ObserverBrokerEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateObserverSettings**
> ObserverSettingsEnvelope updateObserverSettings(observerSettingsUpdate, xMCRadio)

Change the observer settings

Revision 10. Applied at once, without a restart (the brokers reconnect in the background).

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

final api = McApi().getSettingsApi();
final ObserverSettingsUpdate observerSettingsUpdate = ; // ObserverSettingsUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateObserverSettings(observerSettingsUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->updateObserverSettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **observerSettingsUpdate** | [**ObserverSettingsUpdate**](ObserverSettingsUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ObserverSettingsEnvelope**](ObserverSettingsEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateSettings**
> SettingsEnvelope updateSettings(settingsUpdate, xMCRadio)

Change settings of this server

What is absent stays. All or nothing: an unknown field, a bad value (400) or a failure of the radio changes no setting here. Only contacts.manual_approval needs the radio: 503 not connected; 502 refused; 504 no answer, then the radio may have taken it: send it again, or read contacts.manual_approval after the next connection or read of the radio, which it follows then. One setting.changed per group.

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

final api = McApi().getSettingsApi();
final SettingsUpdate settingsUpdate = ; // SettingsUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateSettings(settingsUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->updateSettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **settingsUpdate** | [**SettingsUpdate**](SettingsUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**SettingsEnvelope**](SettingsEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

