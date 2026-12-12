# mc_api.model.ObserverSettings

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**advertIntervalHours** | **int** | Send a flood advert every so many hours while enabled; 0: never (0..8760) | 
**enabled** | **bool** | Capture packets and publish them to the brokers | 
**iata** | **String** | Three lowercase letters (airport code of the area) or empty. Brokers whose preset requires_iata need it | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


