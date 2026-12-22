# mc_api.model.CleanupSettings

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**enabled** | **bool** |  | 
**filters** | [**CleanupFilters**](CleanupFilters.md) |  | 
**hour** | **int** | When it runs, in the time zone of the server | 
**paused** | **bool** | It was on, and the upgrade to 3.0 switched it off: its old settings cannot be carried over safely. Sending enabled clears it | 
**scope** | **String** | Which contacts, and what a delete does. device: those on the radio, taken off it, still known here; cache: those known here only, forgotten; all: both kinds, off the radio and forgotten | 
**timezone** | **String** | Of the server, e.g. Europe/Warsaw | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


