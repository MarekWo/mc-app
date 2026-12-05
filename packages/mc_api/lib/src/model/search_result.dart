//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/search_snippet.dart';
import 'package:mc_api/src/model/message.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'search_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SearchResult {
  /// Returns a new [SearchResult] instance.
  SearchResult({

    required  this.message,

    required  this.snippet,
  });

  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: false,
  )


  final Message message;



  @JsonKey(
    
    name: r'snippet',
    required: true,
    includeIfNull: false,
  )


  final SearchSnippet snippet;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SearchResult &&
      other.message == message &&
      other.snippet == snippet;

    @override
    int get hashCode =>
        message.hashCode +
        snippet.hashCode;

  factory SearchResult.fromJson(Map<String, dynamic> json) => _$SearchResultFromJson(json);

  Map<String, dynamic> toJson() => _$SearchResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

