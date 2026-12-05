# mc_api.model.SendRequest

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**clientId** | **String** | Your own id of this send: use a random UUID. Ids are per radio and per paired device, browser session or, without a login, client address. Repeating a send with the same id and text never transmits twice, and is answered even when the conversation is gone: 200 with the first message; 410 message_deleted when that is gone; 504 again when the radio never answered and 502 again when it refused (either way it may be on air: a new id only when the user says so); 409 send_in_progress; 409 client_id_reused for another text. After an error before the radio was given the packet (400, 403, 404, 503, 409 radio_changed, login_required or read_only, 504 scope_timeout, and 502 when the region was refused) the id is free. Kept for a week or longer | [optional] 
**text** | **String** | At most 200 bytes of UTF-8 once trimmed | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


