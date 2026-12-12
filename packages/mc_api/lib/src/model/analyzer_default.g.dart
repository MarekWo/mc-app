// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyzer_default.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnalyzerDefaultCWProxy {
  AnalyzerDefault id(int id);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerDefault(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerDefault(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerDefault call({int id});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnalyzerDefault.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnalyzerDefault.copyWith.fieldName(...)`
class _$AnalyzerDefaultCWProxyImpl implements _$AnalyzerDefaultCWProxy {
  const _$AnalyzerDefaultCWProxyImpl(this._value);

  final AnalyzerDefault _value;

  @override
  AnalyzerDefault id(int id) => this(id: id);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerDefault(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerDefault(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerDefault call({Object? id = const $CopyWithPlaceholder()}) {
    return AnalyzerDefault(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as int,
    );
  }
}

extension $AnalyzerDefaultCopyWith on AnalyzerDefault {
  /// Returns a callable class that can be used as follows: `instanceOfAnalyzerDefault.copyWith(...)` or like so:`instanceOfAnalyzerDefault.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnalyzerDefaultCWProxy get copyWith => _$AnalyzerDefaultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyzerDefault _$AnalyzerDefaultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnalyzerDefault', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id']);
      final val = AnalyzerDefault(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$AnalyzerDefaultToJson(AnalyzerDefault instance) =>
    <String, dynamic>{'id': instance.id};
