# mc_api.model.Delivery

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**attempt** | **int** |  | 
**hashSize** | **int** | Bytes per hop in path | 
**maxAttempts** | **int** |  | 
**path** | **String** | Route the delivered attempt took (hex) | 
**route** | **String** | How the ACK came; usually null, the radio tells it only for some routes | 
**snr** | **num** | SNR of the ACK; usually null, the radio tells it only for some routes | 
**status** | **String** | pending, delivered or failed | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


