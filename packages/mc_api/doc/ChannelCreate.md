# mc_api.model.ChannelCreate

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**key** | **String** | 32 hex characters, not all zero. Absent, null or empty: the key of the #name, else a random one. Write-only (owners read it with /share); for a #name any other key is refused (400) | [optional] 
**name** | **String** | At most 31 bytes of UTF-8 once trimmed, no control characters. A name that starts with # is a hashtag channel: its key comes from the name (case matters). Without # and without a key only letters, digits, _ and - | 
**region** | **String** | Name of a region (GET /regions) to scope its sends to | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


