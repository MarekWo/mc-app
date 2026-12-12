# mc_api.model.ObserverBroker

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**connected** | **bool** | Live, when read | 
**hasPassword** | **bool** | A password is stored. It is never returned | 
**host** | **String** | The preset's for a preset broker | 
**id** | **int** |  | 
**isDisabled** | **bool** |  | 
**lastError** | **String** | The last connection or login failure, in English, for display; null: none | 
**name** | **String** |  | 
**port** | **int** |  | 
**preset** | **String** | The preset id (see presets); null: a broker typed in by hand | 
**tlsVerify** | **bool** |  | 
**tokenAuth** | **bool** | Logs in with a token the radio signs (the preset's auth is token); username and password are not used | 
**useTls** | **bool** |  | 
**username** | **String** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


