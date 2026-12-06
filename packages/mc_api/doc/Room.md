# mc_api.model.Room

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**autoLogin** | **bool** | Owners only: logged in again after a connect and periodically (needs a saved password) | [optional] 
**canPost** | **bool** | The caller may post now | 
**conversation** | **String** | d:<public key>: its posts | 
**hasPassword** | **bool** | Owners only: a password is saved | [optional] 
**lastLoginAt** | **int** | Unix seconds. Owners only | [optional] 
**lastLoginRole** | **String** | Owners only | [optional] 
**muted** | **bool** | Owners only: posts do not notify | [optional] 
**name** | **String** |  | 
**publicKey** | **String** |  | 
**session** | [**RoomSession**](RoomSession.md) | Owners only | [optional] 
**viewers** | **String** | What viewers may do: hidden (nothing), read, post | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


