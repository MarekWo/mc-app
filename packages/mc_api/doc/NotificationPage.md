# mc_api.model.NotificationPage

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cursor** | **String** | since of the next page | 
**more** | **bool** |  | 
**notifications** | [**List&lt;NotifyFrame&gt;**](NotifyFrame.md) | Oldest first | 
**radio** | **String** | Public key of the radio this data belongs to; null before its first connect. Keep one cache per radio: the same channel has the same id on every radio | 
**resyncReason** | **String** | As in /sync | 
**resyncRequired** | **bool** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


