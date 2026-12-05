# mc_api.model.Radio

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**advertLocation** | **String** | Whether its adverts carry its position. Owners only (null for viewers) | 
**connected** | **bool** |  | 
**firmware** | [**RadioFirmware**](RadioFirmware.md) |  | 
**hashSize** | **int** | Bytes per hop in the paths of its sends, 1 to 3 | 
**lat** | **num** | Own position; null for viewers | 
**limits** | [**RadioLimits**](RadioLimits.md) |  | 
**lon** | **num** |  | 
**manualAdd** | **bool** | New contacts wait for approval (device.autoadd.set changes it). Owners only (null for viewers) | 
**maxTxPower** | **num** |  | 
**model** | **String** | Hardware | 
**multiAcks** | **bool** | Sends extra ACKs. Owners only (null for viewers) | 
**name** | **String** |  | 
**publicKey** | **String** |  | 
**radioBw** | **num** |  | 
**radioCr** | **num** |  | 
**radioFreq** | **num** |  | 
**radioSf** | **num** |  | 
**telemetry** | [**RadioTelemetry**](RadioTelemetry.md) | Owners only (null for viewers) | 
**txPower** | **num** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


