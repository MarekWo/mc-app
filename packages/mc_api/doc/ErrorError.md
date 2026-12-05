# mc_api.model.ErrorError

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**channel** | **String** | On a 409 channel_exists: the id of the channel that is there | [optional] 
**code** | **String** | Stable machine-readable code, snake_case | 
**message** | **String** | Human-readable, may change | 
**requiredRole** | **String** | On a 403 from the role check | [optional] 
**stored** | **bool** | On an error of PATCH /contacts/{public_key}: true when the switches are stored and only the radio failed | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


