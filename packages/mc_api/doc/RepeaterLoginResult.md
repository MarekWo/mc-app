# mc_api.model.RepeaterLoginResult

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**isAdmin** | **bool** |  | 
**loggedInAt** | **num** | Unix seconds (server clock) | 
**nodeTime** | **num** | The node's clock at the login, unix seconds | 
**passwordSaved** | **bool** |  | 
**permissions** | **int** |  | 
**role** | **String** | Of a repeater: admin or guest | 
**warning** | **String** | not_saved: save was asked for and not done: only the guest role of a room, or a login with another password went unanswered in the last two minutes, so this answer may be its. Log in again later to save | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


