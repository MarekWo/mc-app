//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'channel_deleted.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ChannelDeleted {
  /// Returns a new [ChannelDeleted] instance.
  ChannelDeleted({

    required  this.deleted,
  });

      /// The channel id
  @JsonKey(
    
    name: r'deleted',
    required: true,
    includeIfNull: false,
  )


  final String deleted;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ChannelDeleted &&
      other.deleted == deleted;

    @override
    int get hashCode =>
        deleted.hashCode;

  factory ChannelDeleted.fromJson(Map<String, dynamic> json) => _$ChannelDeletedFromJson(json);

  Map<String, dynamic> toJson() => _$ChannelDeletedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

