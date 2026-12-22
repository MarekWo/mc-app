# mc_api.model.CleanupRequest

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**publicKeys** | **List&lt;String&gt;** | Exactly these are deleted; the filters are not run again | 
**scope** | **String** | Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


