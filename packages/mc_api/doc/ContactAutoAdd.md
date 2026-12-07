# mc_api.model.ContactAutoAdd

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**hopLimit** | **int** | Adverts from further away are not added; null: no limit, 0: direct neighbours only | 
**overwriteOldest** | **bool** | When the radio is full, a new contact replaces the oldest one | 
**supported** | **bool** | False: the firmware has no auto-add config (before 1.18); the other fields are null then | 
**types** | [**ContactAutoAddTypes**](ContactAutoAddTypes.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


