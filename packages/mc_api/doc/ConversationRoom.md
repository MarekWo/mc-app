# mc_api.model.ConversationRoom

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**canPost** | **bool** | The caller may post now: the radio is logged in with a role that posts (and, for viewers, the room is shared with viewers 'post' and viewers may send) | 
**loggedIn** | **bool** | Owners only | [optional] 
**role** | **String** | Owners only: the role of the session | [optional] 
**viewers** | **String** | Owners only | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


