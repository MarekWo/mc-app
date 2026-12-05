//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'resend_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ResendRequest {
  /// Returns a new [ResendRequest] instance.
  ResendRequest({

     this.clientId,
  });

      /// As in SendRequest (use a random UUID): repeating the resend of this message with the same id never transmits twice. A later resend needs a new id
  @JsonKey(
    
    name: r'client_id',
    required: false,
    includeIfNull: false,
  )


  final String? clientId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ResendRequest &&
      other.clientId == clientId;

    @override
    int get hashCode =>
        (clientId == null ? 0 : clientId.hashCode);

  factory ResendRequest.fromJson(Map<String, dynamic> json) => _$ResendRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ResendRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

