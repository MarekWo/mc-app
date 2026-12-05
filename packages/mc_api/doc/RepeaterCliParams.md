# mc_api.model.RepeaterCliParams

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**command** | **String** | At most 160 bytes in one line, one less with a radio before companion firmware 1.16 | 
**confirmName** | **String** | The name of the node, for commands it may not come back from: poweroff, shutdown, erase, start ota, clkreboot, tempradio, set radio, set freq, set prv.key (400 without). region load is never sent: the node would swallow every later command | [optional] 
**publicKey** | **String** | 64 hex | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


