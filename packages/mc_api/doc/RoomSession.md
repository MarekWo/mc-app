# mc_api.model.RoomSession

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**lastHeard** | **num** | Last text from the room (unix seconds) | 
**loggedIn** | **bool** |  | 
**loggedInAt** | **num** | Unix seconds | 
**role** | **String** | guest cannot post (the room drops it without an ACK) | 
**stale** | **bool** | The radio reconnected since the login: the room may have stopped pushing posts; log in again | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


