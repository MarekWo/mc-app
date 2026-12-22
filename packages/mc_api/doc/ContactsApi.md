# mc_api.api.ContactsApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**addContact**](ContactsApi.md#addcontact) | **POST** /api/v1/contacts | Add a contact to the radio or to the cache
[**addContactPath**](ContactsApi.md#addcontactpath) | **POST** /api/v1/contacts/{public_key}/paths | Save a path
[**applyContactPath**](ContactsApi.md#applycontactpath) | **POST** /api/v1/contacts/{public_key}/paths/{path_id}/apply | Make a saved path the path of the contact on the radio
[**approvePendingContacts**](ContactsApi.md#approvependingcontacts) | **POST** /api/v1/contacts/pending/approve | Add pending contacts to the radio
[**blockName**](ContactsApi.md#blockname) | **POST** /api/v1/blocklist/names | Block a sender name
[**clearContactPaths**](ContactsApi.md#clearcontactpaths) | **DELETE** /api/v1/contacts/{public_key}/paths | Delete every saved path
[**deleteContact**](ContactsApi.md#deletecontact) | **DELETE** /api/v1/contacts/{public_key} | Remove a contact
[**deleteContactPath**](ContactsApi.md#deletecontactpath) | **DELETE** /api/v1/contacts/{public_key}/paths/{path_id} | Delete a saved path
[**getBlocklist**](ContactsApi.md#getblocklist) | **GET** /api/v1/blocklist | Blocked sender names and contacts
[**getContact**](ContactsApi.md#getcontact) | **GET** /api/v1/contacts/{public_key} | One contact
[**getContactCleanupSettings**](ContactsApi.md#getcontactcleanupsettings) | **GET** /api/v1/contacts/cleanup/settings | The nightly contact cleanup
[**getContactPolicy**](ContactsApi.md#getcontactpolicy) | **GET** /api/v1/contacts/policy | How new contacts are handled
[**getContactUri**](ContactsApi.md#getcontacturi) | **GET** /api/v1/contacts/{public_key}/uri | A contact as a link
[**listContactPaths**](ContactsApi.md#listcontactpaths) | **GET** /api/v1/contacts/{public_key}/paths | Saved paths of a contact
[**listContacts**](ContactsApi.md#listcontacts) | **GET** /api/v1/contacts | Known contacts
[**listPendingContacts**](ContactsApi.md#listpendingcontacts) | **GET** /api/v1/contacts/pending | Contacts waiting for approval
[**moveContactToCache**](ContactsApi.md#movecontacttocache) | **POST** /api/v1/contacts/{public_key}/move-to-cache | Take a contact off the radio
[**orderContactPaths**](ContactsApi.md#ordercontactpaths) | **PUT** /api/v1/contacts/{public_key}/paths/order | Order the saved paths
[**previewContactCleanup**](ContactsApi.md#previewcontactcleanup) | **POST** /api/v1/contacts/cleanup/preview | Which contacts a cleanup would delete
[**pushContact**](ContactsApi.md#pushcontact) | **POST** /api/v1/contacts/{public_key}/push | Put a known contact on the radio
[**rejectPendingContacts**](ContactsApi.md#rejectpendingcontacts) | **POST** /api/v1/contacts/pending/reject | Take contacts off the pending list
[**resetContactPath**](ContactsApi.md#resetcontactpath) | **DELETE** /api/v1/contacts/{public_key}/path | Back to flood
[**setContactPath**](ContactsApi.md#setcontactpath) | **PUT** /api/v1/contacts/{public_key}/path | Set the path of a contact on the radio
[**shareContact**](ContactsApi.md#sharecontact) | **POST** /api/v1/contacts/{public_key}/share | Send the last advert of a contact to direct neighbours
[**startContactCleanup**](ContactsApi.md#startcontactcleanup) | **POST** /api/v1/contacts/cleanup | Delete contacts in bulk
[**unblockName**](ContactsApi.md#unblockname) | **POST** /api/v1/blocklist/names/remove | Unblock a sender name
[**updateContact**](ContactsApi.md#updatecontact) | **PATCH** /api/v1/contacts/{public_key} | Protect, ignore or block a contact, keep its path
[**updateContactCleanupSettings**](ContactsApi.md#updatecontactcleanupsettings) | **PATCH** /api/v1/contacts/cleanup/settings | Change the nightly contact cleanup
[**updateContactPath**](ContactsApi.md#updatecontactpath) | **PATCH** /api/v1/contacts/{public_key}/paths/{path_id} | Change a saved path
[**updateContactPolicy**](ContactsApi.md#updatecontactpolicy) | **PATCH** /api/v1/contacts/policy | Change how new contacts are handled


# **addContact**
> ContactEnvelope addContact(contactCreate, xMCRadio)

Add a contact to the radio or to the cache

The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. 409 contact_exists: it is on the radio (or, for the cache, known) already; 409 contacts_full: the radio has no room; 409 own_key: it is the radio itself. A contact that is ignored or blocked stays so. After an error nothing is stored; after a 504 it may be on the radio: repeating the request adds no second one.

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

final api = McApi().getContactsApi();
final ContactCreate contactCreate = ; // ContactCreate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.addContact(contactCreate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->addContact: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **contactCreate** | [**ContactCreate**](ContactCreate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **addContactPath**
> SavedPathEnvelope addContactPath(publicKey, savedPathCreate, xMCRadio)

Save a path

409 duplicate_path: the contact has it (same path and hash_size); 409 too_many_paths: 50.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final SavedPathCreate savedPathCreate = ; // SavedPathCreate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.addContactPath(publicKey, savedPathCreate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->addContactPath: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **savedPathCreate** | [**SavedPathCreate**](SavedPathCreate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**SavedPathEnvelope**](SavedPathEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **applyContactPath**
> ContactEnvelope applyContactPath(publicKey, pathId, xMCRadio)

Make a saved path the path of the contact on the radio

The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. 409 not_on_device.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final int pathId = 56; // int | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.applyContactPath(publicKey, pathId, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->applyContactPath: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **pathId** | **int**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **approvePendingContacts**
> OperationEnvelope approvePendingContacts(contactKeys, xMCRadio)

Add pending contacts to the radio

Starts the operation contacts.approve (cancellable between contacts; progress per contact). Its result: {\"outcomes\": [{\"public_key\", \"outcome\"}]}, outcome approved, on_device, not_pending, contacts_full, radio_rejected, radio_timeout, not_connected, radio_changed or failed. Once the radio is full, gone or another one, the rest gets that outcome untried.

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

final api = McApi().getContactsApi();
final ContactKeys contactKeys = ; // ContactKeys | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.approvePendingContacts(contactKeys, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->approvePendingContacts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **contactKeys** | [**ContactKeys**](ContactKeys.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**OperationEnvelope**](OperationEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **blockName**
> Blocklist blockName(blockName, xMCRadio)

Block a sender name

For senders whose key is not known; the name must match exactly. Messages of blocked senders are in no list: after blocklist.changed, and after contact.changed of a contact whose blocked changed, read the conversations again.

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

final api = McApi().getContactsApi();
final BlockName blockName = ; // BlockName | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.blockName(blockName, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->blockName: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **blockName** | [**BlockName**](BlockName.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**Blocklist**](Blocklist.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **clearContactPaths**
> DeletedCount clearContactPaths(publicKey, xMCRadio)

Delete every saved path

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.clearContactPaths(publicKey, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->clearContactPaths: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**DeletedCount**](DeletedCount.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteContact**
> ContactDeleted deleteContact(publicKey, xMCRadio, scope)

Remove a contact

The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. Nothing to do on the radio is no error. 409 protected. The radio first: after an error nothing is forgotten here. A forgotten contact is not ignored or blocked any more; its messages stay and come back with it.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
final String scope = scope_example; // String | Required. device: off the radio, still known here; cache: forget a contact that is not on the radio (409 on_device otherwise); all: both, which needs the radio

try {
    final response = api.deleteContact(publicKey, xMCRadio, scope);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->deleteContact: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 
 **scope** | **String**| Required. device: off the radio, still known here; cache: forget a contact that is not on the radio (409 on_device otherwise); all: both, which needs the radio | [optional] 

### Return type

[**ContactDeleted**](ContactDeleted.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteContactPath**
> DeletedCount deleteContactPath(publicKey, pathId, xMCRadio)

Delete a saved path

404 also for a path of another contact.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final int pathId = 56; // int | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.deleteContactPath(publicKey, pathId, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->deleteContactPath: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **pathId** | **int**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**DeletedCount**](DeletedCount.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getBlocklist**
> Blocklist getBlocklist()

Blocked sender names and contacts

Messages of blocked senders are in no list: after blocklist.changed, and after contact.changed of a contact whose blocked changed, read the conversations again.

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

final api = McApi().getContactsApi();

try {
    final response = api.getBlocklist();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->getBlocklist: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Blocklist**](Blocklist.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getContact**
> ContactEnvelope getContact(publicKey)

One contact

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 

try {
    final response = api.getContact(publicKey);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->getContact: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getContactCleanupSettings**
> CleanupSettingsEnvelope getContactCleanupSettings()

The nightly contact cleanup

Revision 14 (feature contacts.cleanup.nightly). Off by default. It deletes every night, without a preview, by its own copy of the filters; the same contacts are kept back. Read again after setting.changed with the id contact_cleanup.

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

final api = McApi().getContactsApi();

try {
    final response = api.getContactCleanupSettings();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->getContactCleanupSettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**CleanupSettingsEnvelope**](CleanupSettingsEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getContactPolicy**
> ContactPolicyEnvelope getContactPolicy()

How new contacts are handled

Revision 5 (feature contacts.policy): one resource for manual approval, auto-ignore of new adverts and the auto-add config of the firmware, which are also in PATCH /settings (contacts.*) and the operations device.autoadd(.set); those stay. Asks the radio when it is connected.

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

final api = McApi().getContactsApi();

try {
    final response = api.getContactPolicy();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->getContactPolicy: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ContactPolicyEnvelope**](ContactPolicyEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getContactUri**
> ContactUri getContactUri(publicKey)

A contact as a link

From what is stored here; the radio is not asked.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 

try {
    final response = api.getContactUri(publicKey);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->getContactUri: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 

### Return type

[**ContactUri**](ContactUri.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listContactPaths**
> SavedPathList listContactPaths(publicKey)

Saved paths of a contact

Read again after contact.paths_changed (its id is the contact).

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 

try {
    final response = api.listContactPaths(publicKey);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->listContactPaths: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 

### Return type

[**SavedPathList**](SavedPathList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listContacts**
> ContactList listContacts(limit, after, type, source_, changedSince)

Known contacts

Revision 5: a client that keeps the contacts reads them once and then only changed_since=<as_of>. On the test server (6243 contacts) the full list is about 3 MB of JSON; the contacts heard in an hour were about 100 (50 kB).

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

final api = McApi().getContactsApi();
final int limit = 56; // int | Page size, in key order; without it every contact (it can be thousands)
final String after = after_example; // String | The last public key of the page before
final int type = 56; // int | Only this node type
final String source_ = source__example; // String | Only this source, e.g. device
final int changedSince = 56; // int | Revision 5 (feature contacts.changed_since): only the contacts whose stored row changed at or after this time, unix seconds on the server clock: pass the as_of of an earlier answer, never a client clock. Covers what is no event (last_seen, last_advert: heard again) and the row changes that are (contact.changed). Not covered, follow the events: hard deletes (contact.deleted), ignored and blocked (contact.changed, blocklist.changed), on_device and pending (contact.changed, contact.pending_changed). After resync_required or a radio change, read everything again. Combines with the other parameters

try {
    final response = api.listContacts(limit, after, type, source_, changedSince);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->listContacts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **limit** | **int**| Page size, in key order; without it every contact (it can be thousands) | [optional] 
 **after** | **String**| The last public key of the page before | [optional] 
 **type** | **int**| Only this node type | [optional] 
 **source_** | **String**| Only this source, e.g. device | [optional] 
 **changedSince** | **int**| Revision 5 (feature contacts.changed_since): only the contacts whose stored row changed at or after this time, unix seconds on the server clock: pass the as_of of an earlier answer, never a client clock. Covers what is no event (last_seen, last_advert: heard again) and the row changes that are (contact.changed). Not covered, follow the events: hard deletes (contact.deleted), ignored and blocked (contact.changed, blocklist.changed), on_device and pending (contact.changed, contact.pending_changed). After resync_required or a radio change, read everything again. Combines with the other parameters | [optional] 

### Return type

[**ContactList**](ContactList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listPendingContacts**
> PendingList listPendingContacts()

Contacts waiting for approval

Heard while the radio does not add contacts by itself; without the ignored and blocked ones. The list lives in memory: a reconnect empties it. Read it again after contact.pending_changed (its id is the contact, or \"*\" for many: read the contact or the contacts again too) and after contact.changed.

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

final api = McApi().getContactsApi();

try {
    final response = api.listPendingContacts();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->listPendingContacts: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**PendingList**](PendingList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **moveContactToCache**
> ContactEnvelope moveContactToCache(publicKey, xMCRadio)

Take a contact off the radio

The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. Not on the radio: 200. 409 protected.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.moveContactToCache(publicKey, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->moveContactToCache: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **orderContactPaths**
> SavedPathList orderContactPaths(publicKey, savedPathOrder, xMCRadio)

Order the saved paths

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final SavedPathOrder savedPathOrder = ; // SavedPathOrder | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.orderContactPaths(publicKey, savedPathOrder, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->orderContactPaths: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **savedPathOrder** | [**SavedPathOrder**](SavedPathOrder.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**SavedPathList**](SavedPathList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **previewContactCleanup**
> CleanupPreview previewContactCleanup(cleanupPreviewRequest, xMCRadio)

Which contacts a cleanup would delete

Revision 14 (feature contacts.cleanup). Changes nothing and does not ask the radio. 400 invalid_request carries field and reason: filters no_filter (nothing is on), filters.no_position exclusive, filters.<name> unknown, else invalid. 409 own_position_unknown: farther_than_km, and the radio has no position.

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

final api = McApi().getContactsApi();
final CleanupPreviewRequest cleanupPreviewRequest = ; // CleanupPreviewRequest | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.previewContactCleanup(cleanupPreviewRequest, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->previewContactCleanup: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cleanupPreviewRequest** | [**CleanupPreviewRequest**](CleanupPreviewRequest.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**CleanupPreview**](CleanupPreview.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **pushContact**
> ContactEnvelope pushContact(publicKey, xMCRadio)

Put a known contact on the radio

The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. Without its earlier flags. On the radio already: 200. 409 contacts_full. 409 contact_hidden: it is ignored or blocked. 400: it has no name.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.pushContact(publicKey, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->pushContact: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **rejectPendingContacts**
> ContactOutcomes rejectPendingContacts(contactKeys, xMCRadio)

Take contacts off the pending list

Nothing is sent. The next advert of a contact brings it back: ignore it to keep it out.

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

final api = McApi().getContactsApi();
final ContactKeys contactKeys = ; // ContactKeys | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.rejectPendingContacts(contactKeys, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->rejectPendingContacts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **contactKeys** | [**ContactKeys**](ContactKeys.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactOutcomes**](ContactOutcomes.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resetContactPath**
> ContactEnvelope resetContactPath(publicKey, xMCRadio)

Back to flood

The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. 409 not_on_device. The saved paths stay.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.resetContactPath(publicKey, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->resetContactPath: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **setContactPath**
> ContactEnvelope setContactPath(publicKey, devicePath, xMCRadio)

Set the path of a contact on the radio

The reply of the radio is checked against the contact read back from it. 409 radio_changed, also without the header: the radio changed meanwhile. 409 not_on_device.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final DevicePath devicePath = ; // DevicePath | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.setContactPath(publicKey, devicePath, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->setContactPath: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **devicePath** | [**DevicePath**](DevicePath.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **shareContact**
> ContactEnvelope shareContact(publicKey, xMCRadio)

Send the last advert of a contact to direct neighbours

One zero-hop packet. 409 not_on_device. 502: the radio has kept no advert of it (or no room to send). 504: it may have gone out.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.shareContact(publicKey, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->shareContact: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **startContactCleanup**
> OperationEnvelope startContactCleanup(cleanupRequest, xMCRadio)

Delete contacts in bulk

Revision 14 (feature contacts.cleanup). Starts the operation contacts.cleanup, one at a time (429). 503 without the radio for the scopes device and all. A backup of the database comes first; when that fails nothing is deleted. Contacts kept back by the preview are kept back here too. Result: {\"deleted\", \"failed\", \"outcomes\": {<outcome>: <count>}, \"failures\": [{\"public_key\", \"name\", \"outcome\"}] (the first 200), \"backup\": <file name, null when there was nothing to delete>}. Outcomes: deleted; the reasons of kept_back; not_found; on_device (scope cache); not_on_device (scope device); radio_timeout, radio_rejected, failed; not_connected and radio_changed, which the rest gets untried (so does radio_timeout after five in a row). Cancellable: what is deleted stays deleted, the counts are in progress. Each contact has its usual event (contact.changed or contact.deleted); thousands may come within a minute.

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

final api = McApi().getContactsApi();
final CleanupRequest cleanupRequest = ; // CleanupRequest | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.startContactCleanup(cleanupRequest, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->startContactCleanup: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cleanupRequest** | [**CleanupRequest**](CleanupRequest.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**OperationEnvelope**](OperationEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **unblockName**
> Blocklist unblockName(unblockName, xMCRadio)

Unblock a sender name

A name that is not blocked is no error. Messages of blocked senders are in no list: after blocklist.changed, and after contact.changed of a contact whose blocked changed, read the conversations again.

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

final api = McApi().getContactsApi();
final UnblockName unblockName = ; // UnblockName | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.unblockName(unblockName, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->unblockName: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **unblockName** | [**UnblockName**](UnblockName.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**Blocklist**](Blocklist.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateContact**
> ContactEnvelope updateContact(publicKey, contactUpdate, xMCRadio)

Protect, ignore or block a contact, keep its path

ignored and blocked exclude each other, and 409 protected refuses both for a protected contact (unless protected: false comes along). The switches are stored first, all or none; a contact on the radio that is now ignored or blocked is then removed from it, and stays known here. When the radio fails that, the error has stored: true, the switches are in effect, and the same request again finishes it. Messages of blocked senders are in no list: after blocklist.changed, and after contact.changed of a contact whose blocked changed, read the conversations again.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final ContactUpdate contactUpdate = ; // ContactUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateContact(publicKey, contactUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->updateContact: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **contactUpdate** | [**ContactUpdate**](ContactUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactEnvelope**](ContactEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateContactCleanupSettings**
> CleanupSettingsEnvelope updateContactCleanupSettings(cleanupSettingsUpdate, xMCRadio)

Change the nightly contact cleanup

Revision 14. 400 with field and reason, as in the preview; filters.not_heard_days required: it cannot be on without that filter. Everything is checked first, a 400 changes nothing.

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

final api = McApi().getContactsApi();
final CleanupSettingsUpdate cleanupSettingsUpdate = ; // CleanupSettingsUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateContactCleanupSettings(cleanupSettingsUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->updateContactCleanupSettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **cleanupSettingsUpdate** | [**CleanupSettingsUpdate**](CleanupSettingsUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**CleanupSettingsEnvelope**](CleanupSettingsEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateContactPath**
> SavedPathEnvelope updateContactPath(publicKey, pathId, savedPathUpdate, xMCRadio)

Change a saved path

404 also for a path of another contact. 409 duplicate_path.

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

final api = McApi().getContactsApi();
final String publicKey = publicKey_example; // String | 
final int pathId = 56; // int | 
final SavedPathUpdate savedPathUpdate = ; // SavedPathUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateContactPath(publicKey, pathId, savedPathUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->updateContactPath: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **publicKey** | **String**|  | 
 **pathId** | **int**|  | 
 **savedPathUpdate** | [**SavedPathUpdate**](SavedPathUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**SavedPathEnvelope**](SavedPathEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateContactPolicy**
> ContactPolicyEnvelope updateContactPolicy(contactPolicyUpdate, xMCRadio)

Change how new contacts are handled

Revision 5. Everything is checked first (400 changes nothing). Then in this order: auto_add on the radio (503 when it is not connected), manual_approval on the radio and stored, auto_ignore_new_adverts stored. A failure stops there and leaves what came before it changed: read GET again. Answers the policy after the change. manual_approval and auto_ignore_new_adverts give the setting.changed of PATCH /settings; the auto-add config of the radio has no event.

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

final api = McApi().getContactsApi();
final ContactPolicyUpdate contactPolicyUpdate = ; // ContactPolicyUpdate | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.updateContactPolicy(contactPolicyUpdate, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ContactsApi->updateContactPolicy: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **contactPolicyUpdate** | [**ContactPolicyUpdate**](ContactPolicyUpdate.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ContactPolicyEnvelope**](ContactPolicyEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

