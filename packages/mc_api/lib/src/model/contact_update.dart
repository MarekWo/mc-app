//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'contact_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ContactUpdate {
  /// Returns a new [ContactUpdate] instance.
  ContactUpdate({

     this.blocked,

     this.ignored,

     this.noAutoFlood,

     this.protected,
  });

      /// Its messages are hidden; clears ignored
  @JsonKey(
    
    name: r'blocked',
    required: false,
    includeIfNull: false,
  )


  final bool? blocked;



      /// Never pending; clears blocked
  @JsonKey(
    
    name: r'ignored',
    required: false,
    includeIfNull: false,
  )


  final bool? ignored;



      /// DM retries keep the path
  @JsonKey(
    
    name: r'no_auto_flood',
    required: false,
    includeIfNull: false,
  )


  final bool? noAutoFlood;



      /// Not removed, ignored or blocked
  @JsonKey(
    
    name: r'protected',
    required: false,
    includeIfNull: false,
  )


  final bool? protected;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ContactUpdate &&
      other.blocked == blocked &&
      other.ignored == ignored &&
      other.noAutoFlood == noAutoFlood &&
      other.protected == protected;

    @override
    int get hashCode =>
        blocked.hashCode +
        ignored.hashCode +
        noAutoFlood.hashCode +
        protected.hashCode;

  factory ContactUpdate.fromJson(Map<String, dynamic> json) => _$ContactUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$ContactUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

