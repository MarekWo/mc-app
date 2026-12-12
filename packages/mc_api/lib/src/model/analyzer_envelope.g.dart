// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyzer_envelope.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AnalyzerEnvelopeCWProxy {
  AnalyzerEnvelope analyzer(Analyzer analyzer);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerEnvelope call({Analyzer analyzer});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfAnalyzerEnvelope.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfAnalyzerEnvelope.copyWith.fieldName(...)`
class _$AnalyzerEnvelopeCWProxyImpl implements _$AnalyzerEnvelopeCWProxy {
  const _$AnalyzerEnvelopeCWProxyImpl(this._value);

  final AnalyzerEnvelope _value;

  @override
  AnalyzerEnvelope analyzer(Analyzer analyzer) => this(analyzer: analyzer);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `AnalyzerEnvelope(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// AnalyzerEnvelope(...).copyWith(id: 12, name: "My name")
  /// ````
  AnalyzerEnvelope call({Object? analyzer = const $CopyWithPlaceholder()}) {
    return AnalyzerEnvelope(
      analyzer: analyzer == const $CopyWithPlaceholder()
          ? _value.analyzer
          // ignore: cast_nullable_to_non_nullable
          : analyzer as Analyzer,
    );
  }
}

extension $AnalyzerEnvelopeCopyWith on AnalyzerEnvelope {
  /// Returns a callable class that can be used as follows: `instanceOfAnalyzerEnvelope.copyWith(...)` or like so:`instanceOfAnalyzerEnvelope.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AnalyzerEnvelopeCWProxy get copyWith => _$AnalyzerEnvelopeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyzerEnvelope _$AnalyzerEnvelopeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AnalyzerEnvelope', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['analyzer']);
      final val = AnalyzerEnvelope(
        analyzer: $checkedConvert(
          'analyzer',
          (v) => Analyzer.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AnalyzerEnvelopeToJson(AnalyzerEnvelope instance) =>
    <String, dynamic>{'analyzer': instance.analyzer.toJson()};
