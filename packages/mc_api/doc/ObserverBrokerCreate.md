# mc_api.model.ObserverBrokerCreate

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**host** | **String** | Required without a preset | [optional] 
**isDisabled** | **bool** |  | [optional] 
**name** | **String** | Unique. Required without a preset; with one it defaults to the preset's label | [optional] 
**password** | **String** | Write-only | [optional] 
**port** | **int** | 1..65535, default 1883 | [optional] 
**preset** | **String** | A preset id from GET /observer presets: host, port and TLS are the preset's and username/password are cleared (the other fields but name and is_disabled are ignored). Unknown: 400 | [optional] 
**tlsVerify** | **bool** | Default true | [optional] 
**useTls** | **bool** | Default false | [optional] 
**username** | **String** |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


