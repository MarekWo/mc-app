//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/repeater_session_info.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'repeater_session_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RepeaterSessionList {
  /// Returns a new [RepeaterSessionList] instance.
  RepeaterSessionList({

    required  this.sessions,
  });

      /// Open sessions only, by key
  @JsonKey(
    
    name: r'sessions',
    required: true,
    includeIfNull: false,
  )


  final List<RepeaterSessionInfo> sessions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is RepeaterSessionList &&
      other.sessions == sessions;

    @override
    int get hashCode =>
        sessions.hashCode;

  factory RepeaterSessionList.fromJson(Map<String, dynamic> json) => _$RepeaterSessionListFromJson(json);

  Map<String, dynamic> toJson() => _$RepeaterSessionListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

