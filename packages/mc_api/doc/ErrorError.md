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
**field** | **String** | Revision 10, on a 400 invalid_request or 409 conflict of the analyzer and observer writes: the body field at fault | [optional] 
**message** | **String** | Human-readable, may change | 
**reason** | **String** | Revision 10, with field: why, stable snake_case (required, invalid_type, invalid, out_of_range, unknown, invalid_scheme, missing_placeholder, taken; more may come). Show your own text for the pair, message otherwise | [optional] 
**requiredRole** | **String** | On a 403 from the role check | [optional] 
**stored** | **bool** | On an error of PATCH /contacts/{public_key}: true when the switches are stored and only the radio failed | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


