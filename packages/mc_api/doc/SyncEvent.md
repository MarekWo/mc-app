# mc_api.model.SyncEvent

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**conversation** | **String** | c:<channel id> | d:<public key> | d:<12-hex sender prefix> (revision 4) | 
**cursor** | **String** | Resume point right after this event | 
**data** | **Map&lt;String, Object?&gt;** |  | 
**id** | **String** |  | 
**kind** | **String** | What the id names | 
**ts** | **int** | Unix milliseconds | 
**type** | **String** | e.g. message.added; ignore unknown types | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


