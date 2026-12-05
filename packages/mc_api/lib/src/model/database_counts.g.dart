// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_counts.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DatabaseCountsCWProxy {
  DatabaseCounts acks(int? acks);

  DatabaseCounts advertisements(int? advertisements);

  DatabaseCounts channelMessages(int? channelMessages);

  DatabaseCounts channels(int? channels);

  DatabaseCounts contactPaths(int? contactPaths);

  DatabaseCounts contacts(int? contacts);

  DatabaseCounts dbSizeBytes(int? dbSizeBytes);

  DatabaseCounts directMessages(int? directMessages);

  DatabaseCounts echoes(int? echoes);

  DatabaseCounts paths(int? paths);

  DatabaseCounts readStatus(int? readStatus);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DatabaseCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DatabaseCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  DatabaseCounts call({
    int? acks,
    int? advertisements,
    int? channelMessages,
    int? channels,
    int? contactPaths,
    int? contacts,
    int? dbSizeBytes,
    int? directMessages,
    int? echoes,
    int? paths,
    int? readStatus,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfDatabaseCounts.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfDatabaseCounts.copyWith.fieldName(...)`
class _$DatabaseCountsCWProxyImpl implements _$DatabaseCountsCWProxy {
  const _$DatabaseCountsCWProxyImpl(this._value);

  final DatabaseCounts _value;

  @override
  DatabaseCounts acks(int? acks) => this(acks: acks);

  @override
  DatabaseCounts advertisements(int? advertisements) =>
      this(advertisements: advertisements);

  @override
  DatabaseCounts channelMessages(int? channelMessages) =>
      this(channelMessages: channelMessages);

  @override
  DatabaseCounts channels(int? channels) => this(channels: channels);

  @override
  DatabaseCounts contactPaths(int? contactPaths) =>
      this(contactPaths: contactPaths);

  @override
  DatabaseCounts contacts(int? contacts) => this(contacts: contacts);

  @override
  DatabaseCounts dbSizeBytes(int? dbSizeBytes) =>
      this(dbSizeBytes: dbSizeBytes);

  @override
  DatabaseCounts directMessages(int? directMessages) =>
      this(directMessages: directMessages);

  @override
  DatabaseCounts echoes(int? echoes) => this(echoes: echoes);

  @override
  DatabaseCounts paths(int? paths) => this(paths: paths);

  @override
  DatabaseCounts readStatus(int? readStatus) => this(readStatus: readStatus);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `DatabaseCounts(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// DatabaseCounts(...).copyWith(id: 12, name: "My name")
  /// ````
  DatabaseCounts call({
    Object? acks = const $CopyWithPlaceholder(),
    Object? advertisements = const $CopyWithPlaceholder(),
    Object? channelMessages = const $CopyWithPlaceholder(),
    Object? channels = const $CopyWithPlaceholder(),
    Object? contactPaths = const $CopyWithPlaceholder(),
    Object? contacts = const $CopyWithPlaceholder(),
    Object? dbSizeBytes = const $CopyWithPlaceholder(),
    Object? directMessages = const $CopyWithPlaceholder(),
    Object? echoes = const $CopyWithPlaceholder(),
    Object? paths = const $CopyWithPlaceholder(),
    Object? readStatus = const $CopyWithPlaceholder(),
  }) {
    return DatabaseCounts(
      acks: acks == const $CopyWithPlaceholder()
          ? _value.acks
          // ignore: cast_nullable_to_non_nullable
          : acks as int?,
      advertisements: advertisements == const $CopyWithPlaceholder()
          ? _value.advertisements
          // ignore: cast_nullable_to_non_nullable
          : advertisements as int?,
      channelMessages: channelMessages == const $CopyWithPlaceholder()
          ? _value.channelMessages
          // ignore: cast_nullable_to_non_nullable
          : channelMessages as int?,
      channels: channels == const $CopyWithPlaceholder()
          ? _value.channels
          // ignore: cast_nullable_to_non_nullable
          : channels as int?,
      contactPaths: contactPaths == const $CopyWithPlaceholder()
          ? _value.contactPaths
          // ignore: cast_nullable_to_non_nullable
          : contactPaths as int?,
      contacts: contacts == const $CopyWithPlaceholder()
          ? _value.contacts
          // ignore: cast_nullable_to_non_nullable
          : contacts as int?,
      dbSizeBytes: dbSizeBytes == const $CopyWithPlaceholder()
          ? _value.dbSizeBytes
          // ignore: cast_nullable_to_non_nullable
          : dbSizeBytes as int?,
      directMessages: directMessages == const $CopyWithPlaceholder()
          ? _value.directMessages
          // ignore: cast_nullable_to_non_nullable
          : directMessages as int?,
      echoes: echoes == const $CopyWithPlaceholder()
          ? _value.echoes
          // ignore: cast_nullable_to_non_nullable
          : echoes as int?,
      paths: paths == const $CopyWithPlaceholder()
          ? _value.paths
          // ignore: cast_nullable_to_non_nullable
          : paths as int?,
      readStatus: readStatus == const $CopyWithPlaceholder()
          ? _value.readStatus
          // ignore: cast_nullable_to_non_nullable
          : readStatus as int?,
    );
  }
}

extension $DatabaseCountsCopyWith on DatabaseCounts {
  /// Returns a callable class that can be used as follows: `instanceOfDatabaseCounts.copyWith(...)` or like so:`instanceOfDatabaseCounts.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DatabaseCountsCWProxy get copyWith => _$DatabaseCountsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DatabaseCounts _$DatabaseCountsFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'DatabaseCounts',
      json,
      ($checkedConvert) {
        $checkKeys(
          json,
          requiredKeys: const [
            'acks',
            'advertisements',
            'channel_messages',
            'channels',
            'contact_paths',
            'contacts',
            'db_size_bytes',
            'direct_messages',
            'echoes',
            'paths',
            'read_status',
          ],
        );
        final val = DatabaseCounts(
          acks: $checkedConvert('acks', (v) => (v as num?)?.toInt()),
          advertisements: $checkedConvert(
            'advertisements',
            (v) => (v as num?)?.toInt(),
          ),
          channelMessages: $checkedConvert(
            'channel_messages',
            (v) => (v as num?)?.toInt(),
          ),
          channels: $checkedConvert('channels', (v) => (v as num?)?.toInt()),
          contactPaths: $checkedConvert(
            'contact_paths',
            (v) => (v as num?)?.toInt(),
          ),
          contacts: $checkedConvert('contacts', (v) => (v as num?)?.toInt()),
          dbSizeBytes: $checkedConvert(
            'db_size_bytes',
            (v) => (v as num?)?.toInt(),
          ),
          directMessages: $checkedConvert(
            'direct_messages',
            (v) => (v as num?)?.toInt(),
          ),
          echoes: $checkedConvert('echoes', (v) => (v as num?)?.toInt()),
          paths: $checkedConvert('paths', (v) => (v as num?)?.toInt()),
          readStatus: $checkedConvert(
            'read_status',
            (v) => (v as num?)?.toInt(),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'channelMessages': 'channel_messages',
        'contactPaths': 'contact_paths',
        'dbSizeBytes': 'db_size_bytes',
        'directMessages': 'direct_messages',
        'readStatus': 'read_status',
      },
    );

Map<String, dynamic> _$DatabaseCountsToJson(DatabaseCounts instance) =>
    <String, dynamic>{
      'acks': instance.acks,
      'advertisements': instance.advertisements,
      'channel_messages': instance.channelMessages,
      'channels': instance.channels,
      'contact_paths': instance.contactPaths,
      'contacts': instance.contacts,
      'db_size_bytes': instance.dbSizeBytes,
      'direct_messages': instance.directMessages,
      'echoes': instance.echoes,
      'paths': instance.paths,
      'read_status': instance.readStatus,
    };
