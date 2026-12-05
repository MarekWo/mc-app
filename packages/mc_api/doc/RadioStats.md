# mc_api.model.RadioStats

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**batteryMv** | **num** |  | 
**database** | [**DatabaseCounts**](DatabaseCounts.md) |  | 
**errors** | **num** | Error flags | 
**packets** | [**RadioStatsPackets**](RadioStatsPackets.md) |  | 
**queueLen** | **num** | Packets waiting to be sent | 
**radio** | [**RadioStatsRadio**](RadioStatsRadio.md) |  | 
**readAt** | **num** | Unix seconds of the last read; null: none of this radio since the server started. The rest but database is null then | 
**storage** | [**RadioStatsStorage**](RadioStatsStorage.md) |  | 
**uptimeSecs** | **num** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


