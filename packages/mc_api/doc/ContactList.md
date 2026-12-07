# mc_api.model.ContactList

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**asOf** | **int** | Revision 5 (feature contacts.changed_since), only with changed_since: unix seconds (server clock), the changed_since of the next call. A little before this answer was read, so a contact may come twice; none is missed. When paging (limit, after) keep the as_of of the first page | [optional] 
**contacts** | [**List&lt;Contact&gt;**](Contact.md) |  | 
**hasMore** | **bool** | More follow after the last key (with limit) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


