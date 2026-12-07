# mc_api.model.ServerInfoAuth

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**demo** | **bool** | The public demo (MC_DEMO): visitors are viewers. With feature auth.demo_device (revision 6) a client may join with POST /auth/demo-device | 
**enabled** | **bool** |  | 
**methods** | **List&lt;String&gt;** | How a native client obtains a token | 
**setupRequired** | **bool** | No owner password yet | 
**tokenHeader** | **String** | X-MC-Token | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


