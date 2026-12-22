# mc_api.model.OperationProgressInfo

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**deleted** | **int** | contacts.cleanup: contacts deleted so far | [optional] 
**done** | **int** | Steps done; may be absent | [optional] 
**failed** | **int** | contacts.cleanup: contacts not deleted so far | [optional] 
**field** | **String** | repeater.settings.*: the setting | [optional] 
**outcome** | **String** | contacts.approve: as in the result | [optional] 
**phase** | **String** | contacts.cleanup: backup, then delete | [optional] 
**publicKey** | **String** | contacts.approve: the contact | [optional] 
**status** | **String** | repeater.settings.*: how it went, as in the result; not_tried for what was left out | [optional] 
**total** | **int** | Steps in all; may be absent | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


