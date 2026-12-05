# mc_api.model.SearchPage

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**next** | **String** | before of the next page; null: that is all. A page may be short, or empty, and still have a next (a search takes about a second at most): only null is the end. Opaque; good for the same q and conversation | 
**results** | [**List&lt;SearchResult&gt;**](SearchResult.md) | Newest first | 
**truncated** | **bool** | Part of the messages was not searched: finding one match took too long, on this page or one before. Asking again is of little use, more or longer words are. May come with an empty page and no next | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


