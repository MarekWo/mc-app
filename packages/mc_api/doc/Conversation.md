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
**contact** | **String** | Public key (direct conversations); null in a prefix conversation | 
**contactPrefix** | **String** | Prefix conversation (d:<12 hex>, revision 4, owners only): the sender key prefix. Its DMs came from a sender this server holds no contact for (never resolved, or deleted). name is the prefix too. When the key becomes known the DMs move to d:<public key> (conversation.relinked, data.moved) and this conversation is gone (404). Null for every other conversation | 
**favorite** | **bool** | Channel: its favourite switch. Direct and room (revision 9): the contact's favourite flag on the radio (contact.flags bit 0); false in a prefix conversation | 
**id** | **String** | c:<channel id> | d:<public key> | d:<12-hex sender prefix> (revision 4) | 
**kind** | **String** | room: a room server (R18); its id is still d:<public key> | 
**lastMessage** | [**Message**](Message.md) |  | 
**muted** | **bool** |  | 
**name** | **String** |  | 
**notifyProfile** | **String** | The channel's notification profile id | 
**readTs** | **int** | Read up to (unix seconds), 0 = never | 
**room** | [**ConversationRoom**](ConversationRoom.md) | Room conversations only | 
**unreadCount** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


