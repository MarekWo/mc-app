# mc_api.model.CleanupSettingsUpdate

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**enabled** | **bool** |  | [optional] 
**filters** | [**CleanupFilters**](CleanupFilters.md) |  | [optional] 
**hour** | **int** | When it runs, in the time zone of the server | [optional] 
**scope** | **String** | Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


