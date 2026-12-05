//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'password_changed.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PasswordChanged {
  /// Returns a new [PasswordChanged] instance.
  PasswordChanged({

    required  this.changed,

    required  this.sessionsEnded,
  });

  @JsonKey(
    
    name: r'changed',
    required: true,
    includeIfNull: false,
  )


  final bool changed;



  @JsonKey(
    
    name: r'sessions_ended',
    required: true,
    includeIfNull: false,
  )


  final int sessionsEnded;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PasswordChanged &&
      other.changed == changed &&
      other.sessionsEnded == sessionsEnded;

    @override
    int get hashCode =>
        changed.hashCode +
        sessionsEnded.hashCode;

  factory PasswordChanged.fromJson(Map<String, dynamic> json) => _$PasswordChangedFromJson(json);

  Map<String, dynamic> toJson() => _$PasswordChangedToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

