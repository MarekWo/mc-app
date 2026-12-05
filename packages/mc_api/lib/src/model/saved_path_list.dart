//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/saved_path.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'saved_path_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SavedPathList {
  /// Returns a new [SavedPathList] instance.
  SavedPathList({

    required  this.paths,
  });

      /// In order, at most 50 added here
  @JsonKey(
    
    name: r'paths',
    required: true,
    includeIfNull: false,
  )


  final List<SavedPath> paths;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SavedPathList &&
      other.paths == paths;

    @override
    int get hashCode =>
        paths.hashCode;

  factory SavedPathList.fromJson(Map<String, dynamic> json) => _$SavedPathListFromJson(json);

  Map<String, dynamic> toJson() => _$SavedPathListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

