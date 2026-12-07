# mc_api.model.ContactPolicy

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**autoAdd** | [**ContactAutoAdd**](ContactAutoAdd.md) | The auto-add config of the firmware (the operation device.autoadd); null: the radio is not connected or did not answer | 
**autoIgnoreNewAdverts** | **bool** | With manual approval: adverts of unknown nodes are marked ignored, none waits. Stored here. Same as PATCH /settings contacts.auto_ignore_new_adverts | 
**manualApproval** | **bool** | New contacts wait for approval (GET /contacts/pending). The value of the radio when it answered, else the stored one. Same as PATCH /settings contacts.manual_approval | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


