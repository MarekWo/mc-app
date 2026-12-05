# mc_api.model.SettingsUpdateDmRetry

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**directFloodRetries** | **int** | Flood retries after the direct ones | [optional] 
**directInterval** | **int** | Seconds between direct retries | [optional] 
**directMaxRetries** | **int** | Retries on the direct path before switching to flood | [optional] 
**floodInterval** | **int** | Seconds between flood retries | [optional] 
**floodMaxRetries** | **int** | Flood retries when no path is known | [optional] 
**gracePeriod** | **int** | Seconds to wait for a late ACK after the last retry | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


