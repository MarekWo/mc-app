# mc_api.model.CleanupFilters

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**fartherThanKm** | **num** | From the own position of the radio, above 0. Never matches a contact without a position | [optional] 
**heardOneDay** | **bool** | First and last heard on the same day (time zone of the server), and that day is over | [optional] 
**nameContains** | **String** | Case ignored | [optional] 
**nameExcludes** | **String** | The name does not contain it, case ignored | [optional] 
**noPosition** | **bool** | Not together with farther_than_km | [optional] 
**notHeardDays** | **int** | last_seen (server clock) is longer ago. Never matches a contact without a usable date | [optional] 
**sameName** | **bool** | Another contact of exactly this name was heard later | [optional] 
**types** | **List&lt;int&gt;** | 1 chat, 2 repeater, 3 room, 4 sensor. All four leave out contacts of an unknown type only, and do not count as a filter | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


