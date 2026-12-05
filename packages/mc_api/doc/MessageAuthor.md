# mc_api.model.MessageAuthor

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**name** | **String** | That contact's name; 'system' for the room's own posts | 
**prefix** | **String** | First 4 bytes of the author key (8 hex) | 
**publicKey** | **String** | The one contact with that prefix (the room itself for its system posts); null when none or several match | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


