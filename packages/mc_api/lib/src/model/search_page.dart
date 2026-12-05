//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:mc_api/src/model/search_result.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'search_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SearchPage {
  /// Returns a new [SearchPage] instance.
  SearchPage({

    required  this.next,

    required  this.results,

    required  this.truncated,
  });

      /// before of the next page; null: that is all. A page may be short, or empty, and still have a next (a search takes about a second at most): only null is the end. Opaque; good for the same q and conversation
  @JsonKey(
    
    name: r'next',
    required: true,
    includeIfNull: true,
  )


  final String? next;



      /// Newest first
  @JsonKey(
    
    name: r'results',
    required: true,
    includeIfNull: false,
  )


  final List<SearchResult> results;



      /// Part of the messages was not searched: finding one match took too long, on this page or one before. Asking again is of little use, more or longer words are. May come with an empty page and no next
  @JsonKey(
    
    name: r'truncated',
    required: true,
    includeIfNull: false,
  )


  final bool truncated;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SearchPage &&
      other.next == next &&
      other.results == results &&
      other.truncated == truncated;

    @override
    int get hashCode =>
        (next == null ? 0 : next.hashCode) +
        results.hashCode +
        truncated.hashCode;

  factory SearchPage.fromJson(Map<String, dynamic> json) => _$SearchPageFromJson(json);

  Map<String, dynamic> toJson() => _$SearchPageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

