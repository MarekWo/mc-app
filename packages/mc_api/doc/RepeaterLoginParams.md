# mc_api.model.RepeaterLoginParams

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**password** | **String** | Absent or null: the saved one (for a room not in the list: the one of /rooms); none saved: 409 password_required. Empty: blank, which works when the node knows us | [optional] 
**publicKey** | **String** | 64 hex | 
**save** | **bool** | Keep it (sealed) once the login worked; adds the node to the list. Not kept when a room granted only the guest role | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


