# mc_api.api.NotificationsApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createNotificationProfile**](NotificationsApi.md#createnotificationprofile) | **POST** /api/v1/notification-profiles | Add a notification profile
[**deleteNotificationProfile**](NotificationsApi.md#deletenotificationprofile) | **DELETE** /api/v1/notification-profiles/{profile_id} | Delete a notification profile
[**getNotifySettings**](NotificationsApi.md#getnotifysettings) | **GET** /api/v1/notifications/settings | The caller&#39;s own notification switches
[**listMissedNotifications**](NotificationsApi.md#listmissednotifications) | **GET** /api/v1/notifications | Alerts since a cursor
[**listNotificationProfiles**](NotificationsApi.md#listnotificationprofiles) | **GET** /api/v1/notification-profiles | The shared notification profiles
[**updateNotificationProfile**](NotificationsApi.md#updatenotificationprofile) | **PUT** /api/v1/notification-profiles/{profile_id} | Replace a notification profile
[**updateNotifySettings**](NotificationsApi.md#updatenotifysettings) | **PATCH** /api/v1/notifications/settings | Change the caller&#39;s own notification switches (paired devices only)


# **createNotificationProfile**
> NotificationProfileEnvelope createNotificationProfile(notificationProfileWrite, xMCRadio)

Add a notification profile

The last in the list. 409 profile_exists: one has that name. 409 too_many_profiles: 50 are there. Every change is a setting.changed with the id notification_profiles.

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

final api = McApi().getNotificationsApi();
final NotificationProfileWrite notificationProfileWrite = ; // NotificationProfileWrite | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.createNotificationProfile(notificationProfileWrite, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->createNotificationProfile: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **notificationProfileWrite** | [**NotificationProfileWrite**](NotificationProfileWrite.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**NotificationProfileEnvelope**](NotificationProfileEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteNotificationProfile**
> NotificationProfileDeleted deleteNotificationProfile(profileId, xMCRadio)

Delete a notification profile

Channels that used it go back to every message: a channel.prefs_changed each.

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

final api = McApi().getNotificationsApi();
final String profileId = profileId_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.deleteNotificationProfile(profileId, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->deleteNotificationProfile: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **profileId** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**NotificationProfileDeleted**](NotificationProfileDeleted.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getNotifySettings**
> NotifySettings getNotifySettings()

The caller's own notification switches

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

final api = McApi().getNotificationsApi();

try {
    final response = api.getNotifySettings();
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->getNotifySettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NotifySettings**](NotifySettings.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMissedNotifications**
> NotificationPage listMissedNotifications(since, limit)

Alerts since a cursor

What the notify frames of the messages after the cursor would have been, with the rules as they are now: no own, blocked or meanwhile read messages, and only what the caller may read. A paired device with notifications off gets none. A page may be empty and still have more. Follow /sync from your own cursor: this one only pages here. With resync_required the gap is too long: use attention_count.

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

final api = McApi().getNotificationsApi();
final String since = since_example; // String | A cursor of /sync or /ws: the last one the client was live at
final int limit = 56; // int | Notifications per page

try {
    final response = api.listMissedNotifications(since, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->listMissedNotifications: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **since** | **String**| A cursor of /sync or /ws: the last one the client was live at | [optional] 
 **limit** | **int**| Notifications per page | [optional] [default to 50]

### Return type

[**NotificationPage**](NotificationPage.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listNotificationProfiles**
> NotificationProfileList listNotificationProfiles()

The shared notification profiles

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

final api = McApi().getNotificationsApi();

try {
    final response = api.listNotificationProfiles();
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->listNotificationProfiles: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**NotificationProfileList**](NotificationProfileList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateNotificationProfile**
> NotificationProfileEnvelope updateNotificationProfile(profileId, notificationProfileWrite, xMCRadio)

Replace a notification profile

It keeps its id and its place. 409 profile_exists: another one has that name.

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

final api = McApi().getNotificationsApi();
final String profileId = profileId_example; // String | 
final NotificationProfileWrite notificationProfileWrite = ; // NotificationProfileWrite | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateNotificationProfile(profileId, notificationProfileWrite, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->updateNotificationProfile: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **profileId** | **String**|  | 
 **notificationProfileWrite** | [**NotificationProfileWrite**](NotificationProfileWrite.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**NotificationProfileEnvelope**](NotificationProfileEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateNotifySettings**
> NotifySettings updateNotifySettings(notifySettingsUpdate, xMCRadio)

Change the caller's own notification switches (paired devices only)

Any signed-in device, viewers too. A browser session gets 409 not_a_device: its switch is kept by the browser.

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

final api = McApi().getNotificationsApi();
final NotifySettingsUpdate notifySettingsUpdate = ; // NotifySettingsUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateNotifySettings(notifySettingsUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling NotificationsApi->updateNotifySettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **notifySettingsUpdate** | [**NotifySettingsUpdate**](NotifySettingsUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**NotifySettings**](NotifySettings.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

