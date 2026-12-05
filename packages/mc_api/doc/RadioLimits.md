# mc_api.model.RadioLimits

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**channelTextMax** | **int** | What of it reaches the others in a channel: the radio puts its name in front and cuts the rest off. A region scope does not change it. Changes with the name | 
**channelsMax** | **int** | Slots, the Public one included | 
**channelsUsed** | **int** |  | 
**contactsMax** | **int** |  | 
**contactsUsed** | **int** | On the radio (others are cached here) | 
**dmTextMax** | **int** | What the radio sends in a direct message, its retries included; a longer one is refused | 
**textMaxBytes** | **int** | What a send accepts (400 above), UTF-8 bytes | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


