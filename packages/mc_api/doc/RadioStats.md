# mc_api.model.RadioStats

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**batteryMv** | **num** | Millivolts. Read again in the background about every 5 minutes while the radio is connected | 
**batteryReadAt** | **num** | Revision 9. Unix seconds of battery_mv; null when battery_mv is null. Older than about 5 minutes: the radio is not connected (or did not answer) | 
**database** | [**DatabaseCounts**](DatabaseCounts.md) |  | 
**errors** | **num** | Error flags | 
**packets** | [**RadioStatsPackets**](RadioStatsPackets.md) |  | 
**queueLen** | **num** | Packets waiting to be sent | 
**radio** | [**RadioStatsRadio**](RadioStatsRadio.md) |  | 
**readAt** | **num** | Unix seconds of the last read of the counters; null: none of this radio since the server started. The counters are null then (the battery has its own time) | 
**storage** | [**RadioStatsStorage**](RadioStatsStorage.md) |  | 
**uptimeSecs** | **num** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


