# mc_api.model.ChannelUpdate

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**favorite** | **bool** |  | [optional] 
**muted** | **bool** |  | [optional] 
**notifyProfile** | **String** | A profile id, or null (or empty) for every message. Choosing a profile unmutes the channel | [optional] 
**region** | **String** | Name of a region (GET /regions) the sends of this channel are scoped to; null or empty: none. Read it back in Channel | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


