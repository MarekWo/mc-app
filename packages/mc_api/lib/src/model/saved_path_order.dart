//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'saved_path_order.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SavedPathOrder {
  /// Returns a new [SavedPathOrder] instance.
  SavedPathOrder({

    required  this.ids,
  });

      /// Every saved path of the contact, once
  @JsonKey(
    
    name: r'ids',
    required: true,
    includeIfNull: false,
  )


  final List<int> ids;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SavedPathOrder &&
      other.ids == ids;

    @override
    int get hashCode =>
        ids.hashCode;

  factory SavedPathOrder.fromJson(Map<String, dynamic> json) => _$SavedPathOrderFromJson(json);

  Map<String, dynamic> toJson() => _$SavedPathOrderToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

