# mc_api.model.Message

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**author** | [**MessageAuthor**](MessageAuthor.md) | Who wrote a room post (R18); null for anything else | 
**canResend** | **bool** | An own channel message whose packet is stored (the firmware is checked by the resend) | 
**conversation** | **String** | c:<channel id> | d:<public key>; null for a DM whose contact is unknown | 
**delivery** | [**Delivery**](Delivery.md) |  | 
**echoes** | **int** | Copies heard (channel messages); the list: GET /messages/{id}/echoes | 
**hashSize** | **int** | Bytes per hop of the path, 1 to 3 | 
**hops** | **int** | From path_len; 0 also for a direct route | 
**id** | **String** | cm:<n> (channel) or dm:<n> (direct) | 
**kind** | **String** |  | 
**own** | **bool** | Sent from this radio | 
**packetHash** | **String** | For analyzer links (channel messages); null when the packet is not known | 
**pathLen** | **int** |  | 
**region** | **String** | Region the packet was sent to, when it is one of the regions of this server (channel messages) | 
**sender** | **String** | Sender name (channel messages) | 
**senderTs** | **int** | Unix seconds on the clock of the sender (may be far off) | 
**snr** | **num** |  | 
**text** | **String** |  | 
**ts** | **int** | Unix seconds, as received or sent | 
**txtType** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


