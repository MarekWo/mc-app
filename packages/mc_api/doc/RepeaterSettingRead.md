# mc_api.model.RepeaterSettingRead

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**error** | **String** | Of a failed field: refused, empty_reply, unexpected_reply, radio_timeout (the node did not answer: a write may have been done), radio_rejected, radio_busy, not_connected, radio_changed, not_on_device, login_required, admin_required, not_tried (an earlier field was not answered, or all that is left would fail), cancelled (not tried), failed | 
**status** | **String** | value: read, see value; unsupported: this firmware or board does not have it; failed: see error. Code generators: the wire string value stays; x-enum-varnames names its constant hasValue | 
**value** | **String** | As the CLI writes it | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


