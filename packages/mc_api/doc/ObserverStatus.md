# mc_api.model.ObserverStatus

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**enabled** | **bool** | As the manager applied it (may trail settings for a moment after a change) | 
**lastAdvertAt** | **int** | Unix seconds of the last observer advert; null: none yet | 
**origin** | **String** | The radio name packets are published under | 
**originId** | **String** | The radio public key (64 hex, uppercase) | 
**packetsPublished** | **int** |  | 
**packetsSeen** | **int** | Since the server started | 
**reason** | **String** | Why nothing is published, in English, for display: disabled, waiting for device connection, no active brokers configured; null: publishing | 
**running** | **bool** | Broker clients are started | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


