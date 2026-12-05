# mc_api.model.MessagePage

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**hasMore** | **bool** | More messages beyond this page (older ones without after, newer ones with after or at) | 
**hasOlder** | **bool** | Messages older than this page exist | 
**messages** | [**List&lt;Message&gt;**](Message.md) | Oldest first | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


