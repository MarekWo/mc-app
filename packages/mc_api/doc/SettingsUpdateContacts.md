# mc_api.model.SettingsUpdateContacts

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**autoIgnoreNewAdverts** | **bool** | With manual approval: adverts of unknown nodes are marked ignored, none waits | [optional] 
**manualApproval** | **bool** | New contacts wait for approval (GET /contacts/pending). Kept by the radio as well, so changing it needs the radio. After a 504 (the radio may have taken it) the old value is shown until the radio is read again, then what it has | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


