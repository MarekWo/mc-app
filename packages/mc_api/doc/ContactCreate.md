# mc_api.model.ContactCreate

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**flags** | **int** | 0 to 255, target device only. Bits: the operation contact.flags | [optional] 
**hashSize** | **int** | Bytes per hop; null: 1 | [optional] 
**name** | **String** | At most 31 bytes of UTF-8 | [optional] 
**path** | **String** | Target device only. Hex, a multiple of hash_size bytes; at most 63, 32 or 21 hops of 1, 2 or 3 bytes; empty: direct; absent or null: flood | [optional] 
**publicKey** | **String** | 64 hex | [optional] 
**target** | **String** | Default device: the radio. cache: known to this server only, no radio needed | [optional] 
**type** | **int** | 1 chat (default), 2 repeater, 3 room, 4 sensor | [optional] 
**uri** | **String** | meshcore://contact/add?... or a signed advert as meshcore://<hex> (its signature is checked). Instead of the fields | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


