# mc_api.model.Contact

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**blocked** | **bool** |  | 
**conversation** | **String** |  | 
**firstSeen** | **int** | Unix seconds (server clock) | 
**flags** | **int** |  | 
**hashSize** | **int** | Bytes per hop of path, 1 to 3 | 
**ignored** | **bool** |  | 
**lastAdvert** | **int** | Unix seconds on the clock of the node, from its last advert (may be far off, even years ahead: compare with last_seen, never with the server time) | 
**lastSeen** | **int** | Unix seconds (server clock) | 
**lat** | **num** |  | 
**lon** | **num** |  | 
**name** | **String** |  | 
**noAutoFlood** | **bool** |  | 
**onDevice** | **bool** | On the radio (source is how it became known) | 
**outPathLen** | **int** |  | 
**path** | **String** | Its path on the radio (hex); empty: direct; null: flood, unknown or not on the radio | 
**pending** | **bool** | Waiting for approval (GET /contacts/pending) | 
**protected** | **bool** |  | 
**publicKey** | **String** |  | 
**source_** | **String** |  | 
**type** | **int** | 1 chat, 2 repeater, 3 room, 4 sensor | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


