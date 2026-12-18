# mc_api.model.Repeater

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**addedAt** | **int** | Unix seconds | 
**conversation** | **String** | d:<public key> | 
**hasPassword** | **bool** | A password is saved (never readable) | 
**lastLoginAt** | **int** | Unix seconds | 
**lastLoginRole** | **String** | admin or guest only (read-only and read-write are guest here, an enum v1 cannot widen); session.role has the role | 
**name** | **String** |  | 
**publicKey** | **String** |  | 
**session** | [**RepeaterSession**](RepeaterSession.md) |  | 
**type** | **int** | 2 repeater, 3 room server; null: the contact is gone or of another type | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


