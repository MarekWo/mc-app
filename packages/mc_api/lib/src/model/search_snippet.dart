//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'search_snippet.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SearchSnippet {
  /// Returns a new [SearchSnippet] instance.
  SearchSnippet({

    required  this.ranges,

    required  this.text,
  });

      /// What matched in it: [start, end), in Unicode code points
  @JsonKey(
    
    name: r'ranges',
    required: true,
    includeIfNull: false,
  )


  final List<List<int>> ranges;



      /// Plain text: the message, or at most 160 characters of it around the first match
  @JsonKey(
    
    name: r'text',
    required: true,
    includeIfNull: false,
  )


  final String text;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SearchSnippet &&
      other.ranges == ranges &&
      other.text == text;

    @override
    int get hashCode =>
        ranges.hashCode +
        text.hashCode;

  factory SearchSnippet.fromJson(Map<String, dynamic> json) => _$SearchSnippetFromJson(json);

  Map<String, dynamic> toJson() => _$SearchSnippetToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

