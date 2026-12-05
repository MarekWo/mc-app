//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'read_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ReadRequest {
  /// Returns a new [ReadRequest] instance.
  ReadRequest({

     this.messageId,

     this.ts,
  });

      /// Read up to this message of the conversation
  @JsonKey(
    
    name: r'message_id',
    required: false,
    includeIfNull: false,
  )


  final String? messageId;



      /// Read up to (unix seconds); clamped to the newest message
          // minimum: 0
  @JsonKey(
    
    name: r'ts',
    required: false,
    includeIfNull: false,
  )


  final int? ts;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ReadRequest &&
      other.messageId == messageId &&
      other.ts == ts;

    @override
    int get hashCode =>
        messageId.hashCode +
        ts.hashCode;

  factory ReadRequest.fromJson(Map<String, dynamic> json) => _$ReadRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ReadRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

