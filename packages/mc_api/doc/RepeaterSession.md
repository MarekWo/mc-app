# mc_api.model.RepeaterSession

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**isAdmin** | **bool** | CLI, settings and regions need it | 
**loggedIn** | **bool** |  | 
**loggedInAt** | **num** | Unix seconds | 
**permissions** | **int** | ACL byte the node granted; null: old firmware | 
**stale** | **bool** | The radio reconnected since. The node usually still knows us; log in again when it does not answer | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


