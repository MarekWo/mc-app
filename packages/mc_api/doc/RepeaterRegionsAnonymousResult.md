# mc_api.model.RepeaterRegionsAnonymousResult

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**regions** | **List&lt;String&gt;** | Names of the regions the node forwards flood for, in its order, without #; * when the wildcard allows flood. Flat: no hierarchy, no deny flags, no home or default marker; names that do not fit in one reply are left out by the node without saying so | 
**repeaterTime** | **int** | The node's clock, unix seconds | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


