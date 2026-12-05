# mc_api.model.RepeaterRegionEditResult

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**action** | **String** |  | 
**floodRestored** | **bool** | move of a region that denies flood: the firmware allows it again; whether that was undone | 
**message** | **String** | What the node said, for people | 
**name** | **String** |  | 
**outcome** | **String** | By the reply; nothing is read back. unsupported: the node does not know the command; failed: a reply that means nothing known | 
**parent** | **String** |  | 
**unsaved** | **bool** | In memory only: save keeps it over a reboot (the default scope is saved at once) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


