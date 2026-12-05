// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyzer_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnalyzerListCWProxy {
  AnalyzerList analyzers(List<Analyzer> analyzers);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerList(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerList call({List<Analyzer> analyzers});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnalyzerList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnalyzerList.copyWith.fieldName(...)`
class _$AnalyzerListCWProxyImpl implements _$AnalyzerListCWProxy {
  const _$AnalyzerListCWProxyImpl(this._value);

  final AnalyzerList _value;

  @override
  AnalyzerList analyzers(List<Analyzer> analyzers) =>
      this(analyzers: analyzers);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerList(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerList call({Object? analyzers = const $CopyWithPlaceholder()}) {
    return AnalyzerList(
      analyzers: analyzers == const $CopyWithPlaceholder()
          ? _value.analyzers
          // ignore: cast_nullable_to_non_nullable
          : analyzers as List<Analyzer>,
    );
  }
}

extension $AnalyzerListCopyWith on AnalyzerList {
  /// Returns a callable class that can be used as follows: `instanceOfAnalyzerList.copyWith(...)` or like so:`instanceOfAnalyzerList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnalyzerListCWProxy get copyWith => _$AnalyzerListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyzerList _$AnalyzerListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnalyzerList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['analyzers']);
      final val = AnalyzerList(
        analyzers: $checkedConvert(
          'analyzers',
          (v) => (v as List<dynamic>)
              .map((e) => Analyzer.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnalyzerListToJson(AnalyzerList instance) =>
    <String, dynamic>{
      'analyzers': instance.analyzers.map((e) => e.toJson()).toList(),
    };
