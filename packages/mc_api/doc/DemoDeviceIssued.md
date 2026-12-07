# mc_api.model.DemoDeviceIssued

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**deviceId** | **int** |  | 
**idleExpirySeconds** | **int** | The token is dropped after this long unused (then 401 invalid_token: join again) | 
**name** | **String** |  | 
**role** | **String** | Always viewer | 
**token** | **String** | Send as X-MC-Token | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


