# mc_api.model.Conversation

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**attentionCount** | **int** | Unread messages that call for attention: none on a muted channel, on a profile channel only those passing the profile (R17). unread_count stays the plain count | 
**channel** | **String** | Channel id (channel conversations) | 
**contact** | **String** | Public key (direct conversations) | 
**favorite** | **bool** |  | 
**id** | **String** | c:<channel id> | d:<public key> | 
**kind** | **String** | room: a room server (R18); its id is still d:<public key> | 
**lastMessage** | [**Message**](Message.md) |  | 
**muted** | **bool** |  | 
**name** | **String** |  | 
**notifyProfile** | **String** | The channel's notification profile id | 
**readTs** | **int** | Read up to (unix seconds), 0 = never | 
**room** | [**ConversationRoom**](ConversationRoom.md) | Room conversations only | 
**unreadCount** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


