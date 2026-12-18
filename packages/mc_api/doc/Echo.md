# mc_api.model.Echo

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**direction** | **String** | sent: a repeat of a message from this radio, matched when it was heard | 
**hashSize** | **int** | Bytes per hop | 
**hops** | **int** |  | 
**path** | **String** | Repeaters it came through, hex, hash_size bytes each; empty: straight from the sender; null: the stored one is damaged | 
**rssi** | **int** | Revision 13: dBm; null for copies stored before | [optional] 
**snr** | **num** |  | 
**ts** | **int** | When it was heard (unix seconds) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


