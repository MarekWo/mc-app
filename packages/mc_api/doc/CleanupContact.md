# mc_api.model.CleanupContact

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**distanceKm** | **num** | From the radio; null when either position is not known. Also without the distance filter | 
**firstSeen** | **int** | Unix seconds, server clock | 
**ignored** | **bool** | Forgetting it ends that too | 
**lastSeen** | **int** | Unix seconds, server clock | 
**name** | **String** |  | 
**newer** | [**CleanupContactNewer**](CleanupContactNewer.md) |  | 
**onDevice** | **bool** | On the radio | 
**publicKey** | **String** |  | 
**reasons** | **List&lt;String&gt;** | The filters it matched: all that are on | 
**type** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


