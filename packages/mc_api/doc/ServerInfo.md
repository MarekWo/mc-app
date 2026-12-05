# mc_api.model.ServerInfo

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**apiRevision** | **int** | Grows with every additive change of v1. For messages and support; test features, not this | 
**apiVersion** | **int** | 1: the /api/v1 of this document | 
**auth** | [**ServerInfoAuth**](ServerInfoAuth.md) |  | 
**build** | **String** | Build string the update checker compares | 
**features** | **List&lt;String&gt;** | What this server supports; clients test features, not versions, and ignore unknown ones | 
**instance** | **String** | Public, stable id of this server | 
**minApp** | **String** | Oldest app release (SemVer) this server still serves; null: any. An older app tells its user to update the app | 
**name** | **String** |  | 
**version** | **String** | Release (SemVer) of the server | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


