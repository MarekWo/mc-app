# mc_api.model.SettingsDmRetry

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**directFloodRetries** | **int** | Flood retries after the direct ones | 
**directInterval** | **int** | Seconds between direct retries | 
**directMaxRetries** | **int** | Retries on the direct path before switching to flood | 
**floodInterval** | **int** | Seconds between flood retries | 
**floodMaxRetries** | **int** | Flood retries when no path is known | 
**gracePeriod** | **int** | Seconds to wait for a late ACK after the last retry | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


