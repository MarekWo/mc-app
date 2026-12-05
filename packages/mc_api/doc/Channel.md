# mc_api.model.Channel

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**conversation** | **String** |  | 
**id** | **String** | Stable id: k + 16 hex (hash of the key) or n + 16 hex (hash of the name). The key itself is never served | 
**isPublic** | **bool** | The Public channel (slot 0): it cannot be deleted | 
**name** | **String** |  | 
**region** | **String** | Region scope of sends | 
**slot** | **int** | Device slot today; slots are reused, never an id | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


