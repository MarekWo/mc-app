// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'echo_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$EchoListCWProxy {
  EchoList echoes(List<Echo> echoes);

  EchoList hasMore(bool hasMore);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EchoList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EchoList(...).copyWith(id: 12, name: "My name")
  /// ````
  EchoList call({List<Echo> echoes, bool hasMore});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfEchoList.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfEchoList.copyWith.fieldName(...)`
class _$EchoListCWProxyImpl implements _$EchoListCWProxy {
  const _$EchoListCWProxyImpl(this._value);

  final EchoList _value;

  @override
  EchoList echoes(List<Echo> echoes) => this(echoes: echoes);

  @override
  EchoList hasMore(bool hasMore) => this(hasMore: hasMore);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `EchoList(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// EchoList(...).copyWith(id: 12, name: "My name")
  /// ````
  EchoList call({
    Object? echoes = const $CopyWithPlaceholder(),
    Object? hasMore = const $CopyWithPlaceholder(),
  }) {
    return EchoList(
      echoes: echoes == const $CopyWithPlaceholder()
          ? _value.echoes
          // ignore: cast_nullable_to_non_nullable
          : echoes as List<Echo>,
      hasMore: hasMore == const $CopyWithPlaceholder()
          ? _value.hasMore
          // ignore: cast_nullable_to_non_nullable
          : hasMore as bool,
    );
  }
}

extension $EchoListCopyWith on EchoList {
  /// Returns a callable class that can be used as follows: `instanceOfEchoList.copyWith(...)` or like so:`instanceOfEchoList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$EchoListCWProxy get copyWith => _$EchoListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EchoList _$EchoListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('EchoList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['echoes', 'has_more']);
      final val = EchoList(
        echoes: $checkedConvert(
          'echoes',
          (v) => (v as List<dynamic>)
              .map((e) => Echo.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        hasMore: $checkedConvert('has_more', (v) => v as bool),
      );
      return val;
    }, fieldKeyMap: const {'hasMore': 'has_more'});

Map<String, dynamic> _$EchoListToJson(EchoList instance) => <String, dynamic>{
  'echoes': instance.echoes.map((e) => e.toJson()).toList(),
  'has_more': instance.hasMore,
};
