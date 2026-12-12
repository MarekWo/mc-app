# mc_api.model.ObserverPreset

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**approvalContact** | **String** | Who to ask when the service keeps the radio's key waiting for approval. Optional data: null or absent when the service needs no contact; a refused login shows in last_error | [optional] 
**auth** | **String** | token: logs in with a token the radio signs. Other values may come | 
**host** | **String** |  | 
**id** | **String** |  | 
**label** | **String** |  | 
**port** | **int** |  | 
**requiresIata** | **bool** | Publishing to it needs settings.iata | 
**url** | **String** | Web page of the service behind the broker | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


