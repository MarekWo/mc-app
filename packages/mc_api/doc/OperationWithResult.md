# mc_api.model.OperationWithResult

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cancellable** | **bool** |  | 
**createdAt** | **num** | Unix seconds | 
**error** | **String** |  | 
**errorType** | **String** | Exception class name, e.g. RadioTimeout | 
**finishedAt** | **num** | Unix seconds; null while running | 
**id** | **String** |  | 
**kind** | **String** |  | 
**progress** | [**OperationProgressInfo**](OperationProgressInfo.md) | Revision 14 (feature operations.progress): the info of its last operation.progress; also of a cancelled one. Null when it made none; absent on a 202 | [optional] 
**result** | **Object** | Kind-specific; null unless succeeded, absent on a 202 | [optional] 
**state** | **String** |  | 
**target** | **String** | What it acts on (a contact, a path...) | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


