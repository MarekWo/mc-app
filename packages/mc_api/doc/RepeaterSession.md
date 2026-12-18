# mc_api.model.RepeaterSession

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**fwVerLevel** | **int** | Revision 11: FIRMWARE_VER_LEVEL the node sent at the login (2: has owner_info); null: old firmware or no session | [optional] 
**isAdmin** | **bool** | CLI, settings and regions need it | 
**lastAnswerAt** | **num** | Revision 11: unix seconds of the last answer to a request of this session (the login counts); anonymous ones (clock, owner, regions) do not count | [optional] 
**loggedIn** | **bool** |  | 
**loggedInAt** | **num** | Unix seconds | 
**permissions** | **int** | ACL byte the node granted; null: old firmware | 
**role** | **String** | Revision 11: from the ACL byte (permissions & 3); null: old firmware or no session | [optional] 
**stale** | **bool** | The radio reconnected since. The node usually still knows us; log in again when it does not answer | 
**unanswered** | **int** | Revision 11: requests of this session unanswered since that answer. A node that dropped us (a guest evicted from a full ACL, a reboot) answers none: log in again | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


