# mc_api.model.CleanupKeptBackReasons

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**blocked** | **int** | Blocked: forgetting it would unblock it | 
**directMessages** | **int** | There are direct messages (or room posts) with it | 
**favourite** | **int** | Favourites (contact.flags bit 0), also when only known here | 
**myRepeater** | **int** | Listed in GET /repeaters | 
**ownPaths** | **int** | It has saved paths of its own (GET /contacts/{public_key}/paths) | 
**protected** | **int** | Protected contacts | 
**room** | **int** | A room with settings, a saved password or a login | 
**savedPath** | **int** | A repeater or room server that may be a hop of a saved contact path | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


