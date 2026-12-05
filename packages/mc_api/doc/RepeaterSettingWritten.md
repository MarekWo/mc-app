# mc_api.model.RepeaterSettingWritten

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**error** | **String** | Of a failed field: refused, empty_reply, unexpected_reply, radio_timeout (the node did not answer: a write may have been done), radio_rejected, radio_busy, not_connected, radio_changed, not_on_device, login_required, admin_required, not_tried (an earlier field was not answered, or all that is left would fail), cancelled (not tried), failed | 
**message** | **String** | What the node said, for people | 
**status** | **String** | By the reply of the node; nothing is read back. An unsupported one may be stored all the same | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


