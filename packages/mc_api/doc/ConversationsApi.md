# mc_api.api.ConversationsApi

## Load the API package
```dart
import 'package:mc_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getConversation**](ConversationsApi.md#getconversation) | **GET** /api/v1/conversations/{conversation_id} | One conversation
[**getMessage**](ConversationsApi.md#getmessage) | **GET** /api/v1/messages/{message_id} | One message
[**getMessagesByIds**](ConversationsApi.md#getmessagesbyids) | **GET** /api/v1/messages | Messages by id (after a message.* event)
[**listAnalyzers**](ConversationsApi.md#listanalyzers) | **GET** /api/v1/analyzers | Packet analyzer links
[**listConversationMessages**](ConversationsApi.md#listconversationmessages) | **GET** /api/v1/conversations/{conversation_id}/messages | A page of messages, oldest first
[**listConversations**](ConversationsApi.md#listconversations) | **GET** /api/v1/conversations | Channels and direct conversations
[**listMessageEchoes**](ConversationsApi.md#listmessageechoes) | **GET** /api/v1/messages/{message_id}/echoes | The copies of a message this radio heard
[**markConversationRead**](ConversationsApi.md#markconversationread) | **POST** /api/v1/conversations/{conversation_id}/read | Move the read marker
[**resendMessage**](ConversationsApi.md#resendmessage) | **POST** /api/v1/messages/{message_id}/resend | Put an own channel message on air again
[**searchMessages**](ConversationsApi.md#searchmessages) | **GET** /api/v1/search | Search in messages
[**sendMessage**](ConversationsApi.md#sendmessage) | **POST** /api/v1/conversations/{conversation_id}/messages | Send a message


# **getConversation**
> ConversationEnvelope getConversation(conversationId)

One conversation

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

final api = McApi().getConversationsApi();
final String conversationId = conversationId_example; // String | 

try {
    final response = api.getConversation(conversationId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->getConversation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **conversationId** | **String**|  | 

### Return type

[**ConversationEnvelope**](ConversationEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMessage**
> MessageEnvelope getMessage(messageId)

One message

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

final api = McApi().getConversationsApi();
final String messageId = messageId_example; // String | 

try {
    final response = api.getMessage(messageId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->getMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 

### Return type

[**MessageEnvelope**](MessageEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMessagesByIds**
> MessageList getMessagesByIds(ids)

Messages by id (after a message.* event)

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

final api = McApi().getConversationsApi();
final String ids = ids_example; // String | Comma-separated cm:<n> / dm:<n>, at most 200; unknown ones are left out

try {
    final response = api.getMessagesByIds(ids);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->getMessagesByIds: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **ids** | **String**| Comma-separated cm:<n> / dm:<n>, at most 200; unknown ones are left out | [optional] 

### Return type

[**MessageList**](MessageList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listAnalyzers**
> AnalyzerList listAnalyzers(includeDisabled)

Packet analyzer links

Enabled ones only: an analyzer switched off in the web UI is not listed. Owners learn of changes from analyzer.* events; viewers read it again when needed. Writes (revision 10, feature analyzers.write): POST /analyzers, PATCH and DELETE /analyzers/{analyzer_id}, PUT and DELETE /analyzers/default.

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

final api = McApi().getConversationsApi();
final bool includeDisabled = true; // bool | Revision 10, owners: the switched-off ones too (with is_disabled), for Settings > Analyzer. Ignored for viewers

try {
    final response = api.listAnalyzers(includeDisabled);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->listAnalyzers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **includeDisabled** | **bool**| Revision 10, owners: the switched-off ones too (with is_disabled), for Settings > Analyzer. Ignored for viewers | [optional] 

### Return type

[**AnalyzerList**](AnalyzerList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listConversationMessages**
> MessagePage listConversationMessages(conversationId, before, after, at, limit)

A page of messages, oldest first

Without before/after/at: the newest messages. Keyset-paged, stable while new messages arrive.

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

final api = McApi().getConversationsApi();
final String conversationId = conversationId_example; // String | 
final String before = before_example; // String | A message id of this conversation: the messages just older than it
final String after = after_example; // String | A message id of this conversation: the messages just newer than it (not with before)
final int at = 56; // int | Unix seconds: the first messages from then on, e.g. to open a day (not with before or after). Go on with after, and back with before
final int limit = 56; // int | Messages per page

try {
    final response = api.listConversationMessages(conversationId, before, after, at, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->listConversationMessages: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **conversationId** | **String**|  | 
 **before** | **String**| A message id of this conversation: the messages just older than it | [optional] 
 **after** | **String**| A message id of this conversation: the messages just newer than it (not with before) | [optional] 
 **at** | **int**| Unix seconds: the first messages from then on, e.g. to open a day (not with before or after). Go on with after, and back with before | [optional] 
 **limit** | **int**| Messages per page | [optional] [default to 50]

### Return type

[**MessagePage**](MessagePage.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listConversations**
> ConversationList listConversations()

Channels and direct conversations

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

final api = McApi().getConversationsApi();

try {
    final response = api.listConversations();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->listConversations: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ConversationList**](ConversationList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMessageEchoes**
> EchoList listMessageEchoes(messageId)

The copies of a message this radio heard

Channel messages; incoming DMs since revision 13 (feature message.dm_echoes): the copies of its packet, matched on the server, in the order heard (the first is normally the one delivered; a flood path runs sender to this radio, a direct-routed DM has one copy with an empty path). Empty for a sent DM and for an incoming one whose packet was not heard. Re-read after message.echoes_changed.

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

final api = McApi().getConversationsApi();
final String messageId = messageId_example; // String | 

try {
    final response = api.listMessageEchoes(messageId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->listMessageEchoes: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 

### Return type

[**EchoList**](EchoList.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **markConversationRead**
> ConversationEnvelope markConversationRead(conversationId, readRequest, xMCRadio)

Move the read marker

There is one read marker per conversation on the server, shared by everyone who reads: the web UI, owner and viewer apps, and on a demo server every demo device and anonymous visitor too.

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

final api = McApi().getConversationsApi();
final String conversationId = conversationId_example; // String | 
final ReadRequest readRequest = ; // ReadRequest | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.markConversationRead(conversationId, readRequest, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->markConversationRead: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **conversationId** | **String**|  | 
 **readRequest** | [**ReadRequest**](ReadRequest.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**ConversationEnvelope**](ConversationEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **resendMessage**
> MessageEnvelope resendMessage(messageId, xMCRadio, resendRequest)

Put an own channel message on air again

The same packet, so only repeaters that missed it pass it on; no new message. 409 not_resendable: not an own channel message with a stored packet (can_resend). 409 firmware_too_old: the radio has no raw send. 502: the radio refused, 504: no answer from it; either way the packet may have gone out. 410 message_deleted: it was sent, and the message is gone. Repeats with a client_id as for sendMessage.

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

final api = McApi().getConversationsApi();
final String messageId = messageId_example; // String | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done
final ResendRequest resendRequest = ; // ResendRequest | 

try {
    final response = api.resendMessage(messageId, xMCRadio, resendRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->resendMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **messageId** | **String**|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 
 **resendRequest** | [**ResendRequest**](ResendRequest.md)|  | [optional] 

### Return type

[**MessageEnvelope**](MessageEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **searchMessages**
> SearchPage searchMessages(q, conversation, before, limit)

Search in messages

In the messages the caller may read, as the pages of messages show them. Newest first, by when they reached this server. 429 busy: too many searches at a time.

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

final api = McApi().getConversationsApi();
final String q = q_example; // String | Required. Every word of it must be in the text, the last one may be the start of a word (from two characters on). Case and accents do not matter (letters that are not accented ones, like l with stroke, do); anything but letters and digits only separates words
final String conversation = conversation_example; // String | Only in this conversation
final String before = before_example; // String | The next of the page before
final int limit = 56; // int | Results per page

try {
    final response = api.searchMessages(q, conversation, before, limit);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->searchMessages: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**| Required. Every word of it must be in the text, the last one may be the start of a word (from two characters on). Case and accents do not matter (letters that are not accented ones, like l with stroke, do); anything but letters and digits only separates words | [optional] 
 **conversation** | **String**| Only in this conversation | [optional] 
 **before** | **String**| The next of the page before | [optional] 
 **limit** | **int**| Results per page | [optional] [default to 50]

### Return type

[**SearchPage**](SearchPage.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **sendMessage**
> MessageEnvelope sendMessage(conversationId, sendRequest, xMCRadio)

Send a message

201 once the radio took it, 200 for a repeat of a client_id that was sent, 410 message_deleted when that message is gone. 504 radio_timeout: no answer from the radio, or it was swapped right after; 502: a refusal; the message may still have gone out (replies of the radio name no command). 504 scope_timeout: no answer to the region command that comes first, nothing was sent. 409 radio_changed, also without the header: the radio or the channel changed while the send waited, nothing was sent. A DM is then retried in the background; follow message.updated events and delivery. Viewers only with viewer_can_send, and only to chat contacts and to rooms shared with viewers post (403 for repeaters, sensors and other rooms). Revision 14 (feature dm.not_on_device): a known contact that is not on the radio is 409 not_on_device, nothing was sent; POST /contacts/{public_key}/push puts it there, and the client_id may be used again (404 not_found before). A room post: 409 login_required without a session, 409 read_only for the guest role, before anything is sent. A reply in a prefix conversation d:<12 hex> (revision 4, owners only) goes to the one contact of the radio with that key prefix; the conversation then moves to d:<public key> (conversation.relinked) and the answer names that. 404 recipient_unknown when the radio holds no such contact (it cannot address a DM by prefix), 400 when several share it; nothing is sent.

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

final api = McApi().getConversationsApi();
final String conversationId = conversationId_example; // String | 
final SendRequest sendRequest = ; // SendRequest | 
final String xMCRadio = xMCRadio_example; // String | Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done

try {
    final response = api.sendMessage(conversationId, sendRequest, xMCRadio);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ConversationsApi->sendMessage: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **conversationId** | **String**|  | 
 **sendRequest** | [**SendRequest**](SendRequest.md)|  | 
 **xMCRadio** | **String**| Public key of the radio this write is meant for; another radio: 409 radio_changed, nothing is done | [optional] 

### Return type

[**MessageEnvelope**](MessageEnvelope.md)

### Authorization

[browserSession](../README.md#browserSession), [deviceToken](../README.md#deviceToken)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

