# mc_api.model.NotifyFrame

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**conversation** | **String** |  | 
**cursor** | **String** | Revision 3 (feature notify.cursor): the position right after this alert in the event log. In GET /notifications items and in the frames of a notify-mode /api/v1/ws only (not in live frames of the full stream). Resume or page from it to get each alert once. A notification cursor: it skips events, so never use it as a /sync cursor of a cache | [optional] 
**message** | **String** | cm:<id> | dm:<id>. Unique per radio: de-duplicate alerts by (radio, message) | 
**preview** | **String** | At most 120 characters | 
**profile** | [**NotifyFrameProfile**](NotifyFrameProfile.md) |  | 
**radio** | **String** | Revision 3 (feature notify.radio): public key of the radio the message came in on, as radio in /sync and X-MC-Radio; null before its first connect. Absent from older servers | [optional] 
**reason** | **String** | room: a post in a room server (R18) | 
**sender** | **String** |  | 
**sound** | **bool** |  | 
**title** | **String** |  | 
**ts** | **int** | Unix seconds: when the server received the message (as Message.ts; SyncEvent.ts is in milliseconds) | 
**txtType** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


