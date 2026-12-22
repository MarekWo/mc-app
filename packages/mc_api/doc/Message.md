# mc_api.model.Message

## Load the model package
```dart
import 'package:mc_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**author** | [**MessageAuthor**](MessageAuthor.md) | Who wrote a room post (R18); null for anything else | 
**autoResent** | **bool** | Revision 13: the server resent this own channel message by itself (at most once) | [optional] 
**canResend** | **bool** | An own channel message whose packet is stored (the firmware is checked by the resend) | 
**conversation** | **String** | c:<channel id> | d:<public key>; d:<12-hex sender prefix> for an incoming DM stored without a contact (revision 4); null for a sent DM whose contact was deleted and an incoming one stored without a contact whose sender prefix is not readable (old rows) | 
**delivery** | [**Delivery**](Delivery.md) |  | 
**echoState** | **String** | Own channel messages (revision 13, feature message.echo_state): waiting: no repeater echo yet, the server is checking (and resends once by itself after channel_resend.delay, see Settings); resent: put on air again (automatically or by a resend), checked again; heard: a repeater echoed it (also after failed); failed: this radio heard no echo after the checks. It does not mean the mesh never got it: the radio may just have heard no repeat. A later resend of the same packet makes no new echo, since repeaters drop a packet they already forwarded. Null for anything else and for messages sent before revision 13. Changes come as message.updated | [optional] 
**echoes** | **int** | Copies heard (channel messages; incoming DMs since revision 13, feature message.dm_echoes: null when its packet was not heard, e.g. queued while nothing was connected); the list: GET /messages/{id}/echoes | 
**hashSize** | **int** | Bytes per hop of the path, 1 to 3 | 
**hops** | **int** | From path_len; 0 also for a direct route | 
**id** | **String** | cm:<n> (channel) or dm:<n> (direct) | 
**kind** | **String** |  | 
**own** | **bool** | Sent from this radio | 
**packetHash** | **String** | For analyzer links (channel messages; incoming DMs whose packet was heard, revision 13); null when the packet is not known | 
**pathLen** | **int** |  | 
**region** | **String** | Region the packet was sent to, when it is one of the regions of this server (channel messages) | 
**repeaters** | **List&lt;String&gt;** | Own channel messages (revision 7): the repeaters that repeated it, as the distinct first hops of the copies heard, upper-case hex cut to the hash size of the first copy, in the order heard (the web UI echo badge counts them). Null for anything else; absent from servers before revision 7 | [optional] 
**rssi** | **int** | Revision 13: RSSI (dBm) of the copy of an incoming DM the radio delivered; null for anything else | [optional] 
**sender** | **String** | Sender name (channel messages) | 
**senderPrefix** | **String** | Incoming DM stored without a contact (revision 4): the first 6 bytes of the sender key (12 hex), as the DM named it; its conversation is d:<this>. Null otherwise, also once the DM has moved to its contact | 
**senderTs** | **int** | Unix seconds on the clock of the sender (may be far off) | 
**snr** | **num** |  | 
**text** | **String** |  | 
**ts** | **int** | Unix seconds, as received or sent | 
**txtType** | **int** |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


