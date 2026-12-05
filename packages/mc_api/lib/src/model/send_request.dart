//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'send_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SendRequest {
  /// Returns a new [SendRequest] instance.
  SendRequest({

     this.clientId,

    required  this.text,
  });

      /// Your own id of this send: use a random UUID. Ids are per radio and per paired device, browser session or, without a login, client address. Repeating a send with the same id and text never transmits twice, and is answered even when the conversation is gone: 200 with the first message; 410 message_deleted when that is gone; 504 again when the radio never answered and 502 again when it refused (either way it may be on air: a new id only when the user says so); 409 send_in_progress; 409 client_id_reused for another text. After an error before the radio was given the packet (400, 403, 404, 503, 409 radio_changed, login_required or read_only, 504 scope_timeout, and 502 when the region was refused) the id is free. Kept for a week or longer
  @JsonKey(
    
    name: r'client_id',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;



      /// At most 200 bytes of UTF-8 once trimmed
  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SendRequest &&
      other.clientId == clientId &&
      other.text == text;

    @override
    int get hashCode =>
        (clientId == null ? 0 : clientId.hashCode) +
        text.hashCode;

  factory SendRequest.fromJson(Map<String, dynamic> json) => _$SendRequestFromJson(json);

  Map<String, dynamic> toJson() => _$SendRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

