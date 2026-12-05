# mc_api.model.SyncPage

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cursor** | **String** | Opaque; send it back as since | 
**events** | [**List&lt;SyncEvent&gt;**](SyncEvent.md) |  | 
**more** | **bool** | Another page follows at once (a viewer page may be empty and still have more) | 
**radio** | **String** | Public key of the radio this data belongs to; null before its first connect. Keep one cache per radio: the same channel has the same id on every radio | 
**resyncReason** | **String** | no_cursor; log_changed (another radio, or a restored database: compare radio); expired (older than the kept events); ahead (the database went back in time) | 
**resyncRequired** | **bool** | Keep the cursor, drop local state, re-read the resources, then follow /sync | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


