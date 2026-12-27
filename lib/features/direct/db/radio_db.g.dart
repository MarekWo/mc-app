// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radio_db.dart';

// ignore_for_file: type=lint
class $MetaTable extends Meta with TableInfo<$MetaTable, MetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
    );
  }

  @override
  $MetaTable createAlias(String alias) {
    return $MetaTable(attachedDatabase, alias);
  }
}

class MetaData extends DataClass implements Insertable<MetaData> {
  final String key;
  final String? value;
  const MetaData({required this.key, this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    return map;
  }

  MetaCompanion toCompanion(bool nullToAbsent) {
    return MetaCompanion(
      key: Value(key),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
    );
  }

  factory MetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String?>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String?>(value),
    };
  }

  MetaData copyWith({
    String? key,
    Value<String?> value = const Value.absent(),
  }) => MetaData(
    key: key ?? this.key,
    value: value.present ? value.value : this.value,
  );
  MetaData copyWithCompanion(MetaCompanion data) {
    return MetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetaData && other.key == this.key && other.value == this.value);
}

class MetaCompanion extends UpdateCompanion<MetaData> {
  final Value<String> key;
  final Value<String?> value;
  final Value<int> rowid;
  const MetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetaCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<MetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetaCompanion copyWith({
    Value<String>? key,
    Value<String?>? value,
    Value<int>? rowid,
  }) {
    return MetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChannelsTable extends Channels
    with TableInfo<$ChannelsTable, ChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _channelIdMeta = const VerificationMeta(
    'channelId',
  );
  @override
  late final GeneratedColumn<String> channelId = GeneratedColumn<String>(
    'channel_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<int> slot = GeneratedColumn<int>(
    'slot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mutedMeta = const VerificationMeta('muted');
  @override
  late final GeneratedColumn<bool> muted = GeneratedColumn<bool>(
    'muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _favouriteMeta = const VerificationMeta(
    'favourite',
  );
  @override
  late final GeneratedColumn<bool> favourite = GeneratedColumn<bool>(
    'favourite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favourite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notifyProfileMeta = const VerificationMeta(
    'notifyProfile',
  );
  @override
  late final GeneratedColumn<String> notifyProfile = GeneratedColumn<String>(
    'notify_profile',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    channelId,
    name,
    slot,
    muted,
    favourite,
    notifyProfile,
    region,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channels';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChannelRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('channel_id')) {
      context.handle(
        _channelIdMeta,
        channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('muted')) {
      context.handle(
        _mutedMeta,
        muted.isAcceptableOrUnknown(data['muted']!, _mutedMeta),
      );
    }
    if (data.containsKey('favourite')) {
      context.handle(
        _favouriteMeta,
        favourite.isAcceptableOrUnknown(data['favourite']!, _favouriteMeta),
      );
    }
    if (data.containsKey('notify_profile')) {
      context.handle(
        _notifyProfileMeta,
        notifyProfile.isAcceptableOrUnknown(
          data['notify_profile']!,
          _notifyProfileMeta,
        ),
      );
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {channelId};
  @override
  ChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelRow(
      channelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}slot'],
      ),
      muted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}muted'],
      )!,
      favourite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favourite'],
      )!,
      notifyProfile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notify_profile'],
      ),
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      ),
    );
  }

  @override
  $ChannelsTable createAlias(String alias) {
    return $ChannelsTable(attachedDatabase, alias);
  }
}

class ChannelRow extends DataClass implements Insertable<ChannelRow> {
  /// `channelIdOf`: the `c:` id without its prefix.
  final String channelId;
  final String name;

  /// Null: not on the radio any more.
  final int? slot;
  final bool muted;
  final bool favourite;
  final String? notifyProfile;

  /// Region scope of its sends (a name of [Regions]).
  final String? region;
  const ChannelRow({
    required this.channelId,
    required this.name,
    this.slot,
    required this.muted,
    required this.favourite,
    this.notifyProfile,
    this.region,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['channel_id'] = Variable<String>(channelId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || slot != null) {
      map['slot'] = Variable<int>(slot);
    }
    map['muted'] = Variable<bool>(muted);
    map['favourite'] = Variable<bool>(favourite);
    if (!nullToAbsent || notifyProfile != null) {
      map['notify_profile'] = Variable<String>(notifyProfile);
    }
    if (!nullToAbsent || region != null) {
      map['region'] = Variable<String>(region);
    }
    return map;
  }

  ChannelsCompanion toCompanion(bool nullToAbsent) {
    return ChannelsCompanion(
      channelId: Value(channelId),
      name: Value(name),
      slot: slot == null && nullToAbsent ? const Value.absent() : Value(slot),
      muted: Value(muted),
      favourite: Value(favourite),
      notifyProfile: notifyProfile == null && nullToAbsent
          ? const Value.absent()
          : Value(notifyProfile),
      region: region == null && nullToAbsent
          ? const Value.absent()
          : Value(region),
    );
  }

  factory ChannelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelRow(
      channelId: serializer.fromJson<String>(json['channelId']),
      name: serializer.fromJson<String>(json['name']),
      slot: serializer.fromJson<int?>(json['slot']),
      muted: serializer.fromJson<bool>(json['muted']),
      favourite: serializer.fromJson<bool>(json['favourite']),
      notifyProfile: serializer.fromJson<String?>(json['notifyProfile']),
      region: serializer.fromJson<String?>(json['region']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'channelId': serializer.toJson<String>(channelId),
      'name': serializer.toJson<String>(name),
      'slot': serializer.toJson<int?>(slot),
      'muted': serializer.toJson<bool>(muted),
      'favourite': serializer.toJson<bool>(favourite),
      'notifyProfile': serializer.toJson<String?>(notifyProfile),
      'region': serializer.toJson<String?>(region),
    };
  }

  ChannelRow copyWith({
    String? channelId,
    String? name,
    Value<int?> slot = const Value.absent(),
    bool? muted,
    bool? favourite,
    Value<String?> notifyProfile = const Value.absent(),
    Value<String?> region = const Value.absent(),
  }) => ChannelRow(
    channelId: channelId ?? this.channelId,
    name: name ?? this.name,
    slot: slot.present ? slot.value : this.slot,
    muted: muted ?? this.muted,
    favourite: favourite ?? this.favourite,
    notifyProfile: notifyProfile.present
        ? notifyProfile.value
        : this.notifyProfile,
    region: region.present ? region.value : this.region,
  );
  ChannelRow copyWithCompanion(ChannelsCompanion data) {
    return ChannelRow(
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      name: data.name.present ? data.name.value : this.name,
      slot: data.slot.present ? data.slot.value : this.slot,
      muted: data.muted.present ? data.muted.value : this.muted,
      favourite: data.favourite.present ? data.favourite.value : this.favourite,
      notifyProfile: data.notifyProfile.present
          ? data.notifyProfile.value
          : this.notifyProfile,
      region: data.region.present ? data.region.value : this.region,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelRow(')
          ..write('channelId: $channelId, ')
          ..write('name: $name, ')
          ..write('slot: $slot, ')
          ..write('muted: $muted, ')
          ..write('favourite: $favourite, ')
          ..write('notifyProfile: $notifyProfile, ')
          ..write('region: $region')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    channelId,
    name,
    slot,
    muted,
    favourite,
    notifyProfile,
    region,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelRow &&
          other.channelId == this.channelId &&
          other.name == this.name &&
          other.slot == this.slot &&
          other.muted == this.muted &&
          other.favourite == this.favourite &&
          other.notifyProfile == this.notifyProfile &&
          other.region == this.region);
}

class ChannelsCompanion extends UpdateCompanion<ChannelRow> {
  final Value<String> channelId;
  final Value<String> name;
  final Value<int?> slot;
  final Value<bool> muted;
  final Value<bool> favourite;
  final Value<String?> notifyProfile;
  final Value<String?> region;
  final Value<int> rowid;
  const ChannelsCompanion({
    this.channelId = const Value.absent(),
    this.name = const Value.absent(),
    this.slot = const Value.absent(),
    this.muted = const Value.absent(),
    this.favourite = const Value.absent(),
    this.notifyProfile = const Value.absent(),
    this.region = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChannelsCompanion.insert({
    required String channelId,
    required String name,
    this.slot = const Value.absent(),
    this.muted = const Value.absent(),
    this.favourite = const Value.absent(),
    this.notifyProfile = const Value.absent(),
    this.region = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : channelId = Value(channelId),
       name = Value(name);
  static Insertable<ChannelRow> custom({
    Expression<String>? channelId,
    Expression<String>? name,
    Expression<int>? slot,
    Expression<bool>? muted,
    Expression<bool>? favourite,
    Expression<String>? notifyProfile,
    Expression<String>? region,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (channelId != null) 'channel_id': channelId,
      if (name != null) 'name': name,
      if (slot != null) 'slot': slot,
      if (muted != null) 'muted': muted,
      if (favourite != null) 'favourite': favourite,
      if (notifyProfile != null) 'notify_profile': notifyProfile,
      if (region != null) 'region': region,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChannelsCompanion copyWith({
    Value<String>? channelId,
    Value<String>? name,
    Value<int?>? slot,
    Value<bool>? muted,
    Value<bool>? favourite,
    Value<String?>? notifyProfile,
    Value<String?>? region,
    Value<int>? rowid,
  }) {
    return ChannelsCompanion(
      channelId: channelId ?? this.channelId,
      name: name ?? this.name,
      slot: slot ?? this.slot,
      muted: muted ?? this.muted,
      favourite: favourite ?? this.favourite,
      notifyProfile: notifyProfile ?? this.notifyProfile,
      region: region ?? this.region,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (channelId.present) {
      map['channel_id'] = Variable<String>(channelId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (slot.present) {
      map['slot'] = Variable<int>(slot.value);
    }
    if (muted.present) {
      map['muted'] = Variable<bool>(muted.value);
    }
    if (favourite.present) {
      map['favourite'] = Variable<bool>(favourite.value);
    }
    if (notifyProfile.present) {
      map['notify_profile'] = Variable<String>(notifyProfile.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelsCompanion(')
          ..write('channelId: $channelId, ')
          ..write('name: $name, ')
          ..write('slot: $slot, ')
          ..write('muted: $muted, ')
          ..write('favourite: $favourite, ')
          ..write('notifyProfile: $notifyProfile, ')
          ..write('region: $region, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RadioContactsTable extends RadioContacts
    with TableInfo<$RadioContactsTable, RadioContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RadioContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _publicKeyMeta = const VerificationMeta(
    'publicKey',
  );
  @override
  late final GeneratedColumn<String> publicKey = GeneratedColumn<String>(
    'public_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flagsMeta = const VerificationMeta('flags');
  @override
  late final GeneratedColumn<int> flags = GeneratedColumn<int>(
    'flags',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAdvertMeta = const VerificationMeta(
    'lastAdvert',
  );
  @override
  late final GeneratedColumn<int> lastAdvert = GeneratedColumn<int>(
    'last_advert',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSeenMeta = const VerificationMeta(
    'lastSeen',
  );
  @override
  late final GeneratedColumn<int> lastSeen = GeneratedColumn<int>(
    'last_seen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstSeenMeta = const VerificationMeta(
    'firstSeen',
  );
  @override
  late final GeneratedColumn<int> firstSeen = GeneratedColumn<int>(
    'first_seen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lonMeta = const VerificationMeta('lon');
  @override
  late final GeneratedColumn<double> lon = GeneratedColumn<double>(
    'lon',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hopsMeta = const VerificationMeta('hops');
  @override
  late final GeneratedColumn<int> hops = GeneratedColumn<int>(
    'hops',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hashSizeMeta = const VerificationMeta(
    'hashSize',
  );
  @override
  late final GeneratedColumn<int> hashSize = GeneratedColumn<int>(
    'hash_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _onDeviceMeta = const VerificationMeta(
    'onDevice',
  );
  @override
  late final GeneratedColumn<bool> onDevice = GeneratedColumn<bool>(
    'on_device',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("on_device" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _blockedMeta = const VerificationMeta(
    'blocked',
  );
  @override
  late final GeneratedColumn<bool> blocked = GeneratedColumn<bool>(
    'blocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ignoredMeta = const VerificationMeta(
    'ignored',
  );
  @override
  late final GeneratedColumn<bool> ignored = GeneratedColumn<bool>(
    'ignored',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ignored" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isProtectedMeta = const VerificationMeta(
    'isProtected',
  );
  @override
  late final GeneratedColumn<bool> isProtected = GeneratedColumn<bool>(
    'protected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("protected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noAutoFloodMeta = const VerificationMeta(
    'noAutoFlood',
  );
  @override
  late final GeneratedColumn<bool> noAutoFlood = GeneratedColumn<bool>(
    'no_auto_flood',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("no_auto_flood" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastModMeta = const VerificationMeta(
    'lastMod',
  );
  @override
  late final GeneratedColumn<int> lastMod = GeneratedColumn<int>(
    'last_mod',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _editedModMeta = const VerificationMeta(
    'editedMod',
  );
  @override
  late final GeneratedColumn<int> editedMod = GeneratedColumn<int>(
    'edited_mod',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendingMeta = const VerificationMeta(
    'pending',
  );
  @override
  late final GeneratedColumn<bool> pending = GeneratedColumn<bool>(
    'pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pending" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _mutedMeta = const VerificationMeta('muted');
  @override
  late final GeneratedColumn<bool> muted = GeneratedColumn<bool>(
    'muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pathTriedMeta = const VerificationMeta(
    'pathTried',
  );
  @override
  late final GeneratedColumn<bool> pathTried = GeneratedColumn<bool>(
    'path_tried',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("path_tried" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    publicKey,
    name,
    type,
    flags,
    lastAdvert,
    lastSeen,
    firstSeen,
    lat,
    lon,
    path,
    hops,
    hashSize,
    onDevice,
    blocked,
    ignored,
    isProtected,
    noAutoFlood,
    lastMod,
    editedMod,
    pending,
    muted,
    pathTried,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<RadioContactRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('public_key')) {
      context.handle(
        _publicKeyMeta,
        publicKey.isAcceptableOrUnknown(data['public_key']!, _publicKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_publicKeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('flags')) {
      context.handle(
        _flagsMeta,
        flags.isAcceptableOrUnknown(data['flags']!, _flagsMeta),
      );
    }
    if (data.containsKey('last_advert')) {
      context.handle(
        _lastAdvertMeta,
        lastAdvert.isAcceptableOrUnknown(data['last_advert']!, _lastAdvertMeta),
      );
    }
    if (data.containsKey('last_seen')) {
      context.handle(
        _lastSeenMeta,
        lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta),
      );
    }
    if (data.containsKey('first_seen')) {
      context.handle(
        _firstSeenMeta,
        firstSeen.isAcceptableOrUnknown(data['first_seen']!, _firstSeenMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lon')) {
      context.handle(
        _lonMeta,
        lon.isAcceptableOrUnknown(data['lon']!, _lonMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    }
    if (data.containsKey('hops')) {
      context.handle(
        _hopsMeta,
        hops.isAcceptableOrUnknown(data['hops']!, _hopsMeta),
      );
    }
    if (data.containsKey('hash_size')) {
      context.handle(
        _hashSizeMeta,
        hashSize.isAcceptableOrUnknown(data['hash_size']!, _hashSizeMeta),
      );
    }
    if (data.containsKey('on_device')) {
      context.handle(
        _onDeviceMeta,
        onDevice.isAcceptableOrUnknown(data['on_device']!, _onDeviceMeta),
      );
    }
    if (data.containsKey('blocked')) {
      context.handle(
        _blockedMeta,
        blocked.isAcceptableOrUnknown(data['blocked']!, _blockedMeta),
      );
    }
    if (data.containsKey('ignored')) {
      context.handle(
        _ignoredMeta,
        ignored.isAcceptableOrUnknown(data['ignored']!, _ignoredMeta),
      );
    }
    if (data.containsKey('protected')) {
      context.handle(
        _isProtectedMeta,
        isProtected.isAcceptableOrUnknown(data['protected']!, _isProtectedMeta),
      );
    }
    if (data.containsKey('no_auto_flood')) {
      context.handle(
        _noAutoFloodMeta,
        noAutoFlood.isAcceptableOrUnknown(
          data['no_auto_flood']!,
          _noAutoFloodMeta,
        ),
      );
    }
    if (data.containsKey('last_mod')) {
      context.handle(
        _lastModMeta,
        lastMod.isAcceptableOrUnknown(data['last_mod']!, _lastModMeta),
      );
    }
    if (data.containsKey('edited_mod')) {
      context.handle(
        _editedModMeta,
        editedMod.isAcceptableOrUnknown(data['edited_mod']!, _editedModMeta),
      );
    }
    if (data.containsKey('pending')) {
      context.handle(
        _pendingMeta,
        pending.isAcceptableOrUnknown(data['pending']!, _pendingMeta),
      );
    }
    if (data.containsKey('muted')) {
      context.handle(
        _mutedMeta,
        muted.isAcceptableOrUnknown(data['muted']!, _mutedMeta),
      );
    }
    if (data.containsKey('path_tried')) {
      context.handle(
        _pathTriedMeta,
        pathTried.isAcceptableOrUnknown(data['path_tried']!, _pathTriedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publicKey};
  @override
  RadioContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RadioContactRow(
      publicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      flags: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}flags'],
      )!,
      lastAdvert: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_advert'],
      ),
      lastSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen'],
      ),
      firstSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_seen'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lon: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lon'],
      ),
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      ),
      hops: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hops'],
      ),
      hashSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hash_size'],
      ),
      onDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}on_device'],
      )!,
      blocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blocked'],
      )!,
      ignored: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ignored'],
      )!,
      isProtected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}protected'],
      )!,
      noAutoFlood: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}no_auto_flood'],
      )!,
      lastMod: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_mod'],
      ),
      editedMod: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}edited_mod'],
      ),
      pending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending'],
      )!,
      muted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}muted'],
      )!,
      pathTried: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}path_tried'],
      )!,
    );
  }

  @override
  $RadioContactsTable createAlias(String alias) {
    return $RadioContactsTable(attachedDatabase, alias);
  }
}

class RadioContactRow extends DataClass implements Insertable<RadioContactRow> {
  final String publicKey;
  final String name;
  final int type;
  final int flags;

  /// The contact's own clock.
  final int? lastAdvert;

  /// This phone's clock.
  final int? lastSeen;
  final int? firstSeen;
  final double? lat;
  final double? lon;

  /// Hex; '' a direct neighbour; null: none, the radio floods.
  final String? path;
  final int? hops;
  final int? hashSize;
  final bool onDevice;
  final bool blocked;
  final bool ignored;
  final bool isProtected;
  final bool noAutoFlood;

  /// The radio's clock at the contact's last change: an advert, a message or
  /// an edit by another app.
  final int? lastMod;

  /// The same clock at this app's own last edit, which does not say that the
  /// contact was heard.
  final int? editedMod;

  /// Heard, not on the radio, waiting for the user's word.
  final bool pending;
  final bool muted;

  /// The retries of a message changed its path on the radio: the primary saved
  /// one is to be put back. Set before the change, so that nothing is forgotten.
  final bool pathTried;
  const RadioContactRow({
    required this.publicKey,
    required this.name,
    required this.type,
    required this.flags,
    this.lastAdvert,
    this.lastSeen,
    this.firstSeen,
    this.lat,
    this.lon,
    this.path,
    this.hops,
    this.hashSize,
    required this.onDevice,
    required this.blocked,
    required this.ignored,
    required this.isProtected,
    required this.noAutoFlood,
    this.lastMod,
    this.editedMod,
    required this.pending,
    required this.muted,
    required this.pathTried,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['public_key'] = Variable<String>(publicKey);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<int>(type);
    map['flags'] = Variable<int>(flags);
    if (!nullToAbsent || lastAdvert != null) {
      map['last_advert'] = Variable<int>(lastAdvert);
    }
    if (!nullToAbsent || lastSeen != null) {
      map['last_seen'] = Variable<int>(lastSeen);
    }
    if (!nullToAbsent || firstSeen != null) {
      map['first_seen'] = Variable<int>(firstSeen);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lon != null) {
      map['lon'] = Variable<double>(lon);
    }
    if (!nullToAbsent || path != null) {
      map['path'] = Variable<String>(path);
    }
    if (!nullToAbsent || hops != null) {
      map['hops'] = Variable<int>(hops);
    }
    if (!nullToAbsent || hashSize != null) {
      map['hash_size'] = Variable<int>(hashSize);
    }
    map['on_device'] = Variable<bool>(onDevice);
    map['blocked'] = Variable<bool>(blocked);
    map['ignored'] = Variable<bool>(ignored);
    map['protected'] = Variable<bool>(isProtected);
    map['no_auto_flood'] = Variable<bool>(noAutoFlood);
    if (!nullToAbsent || lastMod != null) {
      map['last_mod'] = Variable<int>(lastMod);
    }
    if (!nullToAbsent || editedMod != null) {
      map['edited_mod'] = Variable<int>(editedMod);
    }
    map['pending'] = Variable<bool>(pending);
    map['muted'] = Variable<bool>(muted);
    map['path_tried'] = Variable<bool>(pathTried);
    return map;
  }

  RadioContactsCompanion toCompanion(bool nullToAbsent) {
    return RadioContactsCompanion(
      publicKey: Value(publicKey),
      name: Value(name),
      type: Value(type),
      flags: Value(flags),
      lastAdvert: lastAdvert == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAdvert),
      lastSeen: lastSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeen),
      firstSeen: firstSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(firstSeen),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      path: path == null && nullToAbsent ? const Value.absent() : Value(path),
      hops: hops == null && nullToAbsent ? const Value.absent() : Value(hops),
      hashSize: hashSize == null && nullToAbsent
          ? const Value.absent()
          : Value(hashSize),
      onDevice: Value(onDevice),
      blocked: Value(blocked),
      ignored: Value(ignored),
      isProtected: Value(isProtected),
      noAutoFlood: Value(noAutoFlood),
      lastMod: lastMod == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMod),
      editedMod: editedMod == null && nullToAbsent
          ? const Value.absent()
          : Value(editedMod),
      pending: Value(pending),
      muted: Value(muted),
      pathTried: Value(pathTried),
    );
  }

  factory RadioContactRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RadioContactRow(
      publicKey: serializer.fromJson<String>(json['publicKey']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<int>(json['type']),
      flags: serializer.fromJson<int>(json['flags']),
      lastAdvert: serializer.fromJson<int?>(json['lastAdvert']),
      lastSeen: serializer.fromJson<int?>(json['lastSeen']),
      firstSeen: serializer.fromJson<int?>(json['firstSeen']),
      lat: serializer.fromJson<double?>(json['lat']),
      lon: serializer.fromJson<double?>(json['lon']),
      path: serializer.fromJson<String?>(json['path']),
      hops: serializer.fromJson<int?>(json['hops']),
      hashSize: serializer.fromJson<int?>(json['hashSize']),
      onDevice: serializer.fromJson<bool>(json['onDevice']),
      blocked: serializer.fromJson<bool>(json['blocked']),
      ignored: serializer.fromJson<bool>(json['ignored']),
      isProtected: serializer.fromJson<bool>(json['isProtected']),
      noAutoFlood: serializer.fromJson<bool>(json['noAutoFlood']),
      lastMod: serializer.fromJson<int?>(json['lastMod']),
      editedMod: serializer.fromJson<int?>(json['editedMod']),
      pending: serializer.fromJson<bool>(json['pending']),
      muted: serializer.fromJson<bool>(json['muted']),
      pathTried: serializer.fromJson<bool>(json['pathTried']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publicKey': serializer.toJson<String>(publicKey),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<int>(type),
      'flags': serializer.toJson<int>(flags),
      'lastAdvert': serializer.toJson<int?>(lastAdvert),
      'lastSeen': serializer.toJson<int?>(lastSeen),
      'firstSeen': serializer.toJson<int?>(firstSeen),
      'lat': serializer.toJson<double?>(lat),
      'lon': serializer.toJson<double?>(lon),
      'path': serializer.toJson<String?>(path),
      'hops': serializer.toJson<int?>(hops),
      'hashSize': serializer.toJson<int?>(hashSize),
      'onDevice': serializer.toJson<bool>(onDevice),
      'blocked': serializer.toJson<bool>(blocked),
      'ignored': serializer.toJson<bool>(ignored),
      'isProtected': serializer.toJson<bool>(isProtected),
      'noAutoFlood': serializer.toJson<bool>(noAutoFlood),
      'lastMod': serializer.toJson<int?>(lastMod),
      'editedMod': serializer.toJson<int?>(editedMod),
      'pending': serializer.toJson<bool>(pending),
      'muted': serializer.toJson<bool>(muted),
      'pathTried': serializer.toJson<bool>(pathTried),
    };
  }

  RadioContactRow copyWith({
    String? publicKey,
    String? name,
    int? type,
    int? flags,
    Value<int?> lastAdvert = const Value.absent(),
    Value<int?> lastSeen = const Value.absent(),
    Value<int?> firstSeen = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lon = const Value.absent(),
    Value<String?> path = const Value.absent(),
    Value<int?> hops = const Value.absent(),
    Value<int?> hashSize = const Value.absent(),
    bool? onDevice,
    bool? blocked,
    bool? ignored,
    bool? isProtected,
    bool? noAutoFlood,
    Value<int?> lastMod = const Value.absent(),
    Value<int?> editedMod = const Value.absent(),
    bool? pending,
    bool? muted,
    bool? pathTried,
  }) => RadioContactRow(
    publicKey: publicKey ?? this.publicKey,
    name: name ?? this.name,
    type: type ?? this.type,
    flags: flags ?? this.flags,
    lastAdvert: lastAdvert.present ? lastAdvert.value : this.lastAdvert,
    lastSeen: lastSeen.present ? lastSeen.value : this.lastSeen,
    firstSeen: firstSeen.present ? firstSeen.value : this.firstSeen,
    lat: lat.present ? lat.value : this.lat,
    lon: lon.present ? lon.value : this.lon,
    path: path.present ? path.value : this.path,
    hops: hops.present ? hops.value : this.hops,
    hashSize: hashSize.present ? hashSize.value : this.hashSize,
    onDevice: onDevice ?? this.onDevice,
    blocked: blocked ?? this.blocked,
    ignored: ignored ?? this.ignored,
    isProtected: isProtected ?? this.isProtected,
    noAutoFlood: noAutoFlood ?? this.noAutoFlood,
    lastMod: lastMod.present ? lastMod.value : this.lastMod,
    editedMod: editedMod.present ? editedMod.value : this.editedMod,
    pending: pending ?? this.pending,
    muted: muted ?? this.muted,
    pathTried: pathTried ?? this.pathTried,
  );
  RadioContactRow copyWithCompanion(RadioContactsCompanion data) {
    return RadioContactRow(
      publicKey: data.publicKey.present ? data.publicKey.value : this.publicKey,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      flags: data.flags.present ? data.flags.value : this.flags,
      lastAdvert: data.lastAdvert.present
          ? data.lastAdvert.value
          : this.lastAdvert,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      firstSeen: data.firstSeen.present ? data.firstSeen.value : this.firstSeen,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      path: data.path.present ? data.path.value : this.path,
      hops: data.hops.present ? data.hops.value : this.hops,
      hashSize: data.hashSize.present ? data.hashSize.value : this.hashSize,
      onDevice: data.onDevice.present ? data.onDevice.value : this.onDevice,
      blocked: data.blocked.present ? data.blocked.value : this.blocked,
      ignored: data.ignored.present ? data.ignored.value : this.ignored,
      isProtected: data.isProtected.present
          ? data.isProtected.value
          : this.isProtected,
      noAutoFlood: data.noAutoFlood.present
          ? data.noAutoFlood.value
          : this.noAutoFlood,
      lastMod: data.lastMod.present ? data.lastMod.value : this.lastMod,
      editedMod: data.editedMod.present ? data.editedMod.value : this.editedMod,
      pending: data.pending.present ? data.pending.value : this.pending,
      muted: data.muted.present ? data.muted.value : this.muted,
      pathTried: data.pathTried.present ? data.pathTried.value : this.pathTried,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RadioContactRow(')
          ..write('publicKey: $publicKey, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('flags: $flags, ')
          ..write('lastAdvert: $lastAdvert, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('path: $path, ')
          ..write('hops: $hops, ')
          ..write('hashSize: $hashSize, ')
          ..write('onDevice: $onDevice, ')
          ..write('blocked: $blocked, ')
          ..write('ignored: $ignored, ')
          ..write('isProtected: $isProtected, ')
          ..write('noAutoFlood: $noAutoFlood, ')
          ..write('lastMod: $lastMod, ')
          ..write('editedMod: $editedMod, ')
          ..write('pending: $pending, ')
          ..write('muted: $muted, ')
          ..write('pathTried: $pathTried')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    publicKey,
    name,
    type,
    flags,
    lastAdvert,
    lastSeen,
    firstSeen,
    lat,
    lon,
    path,
    hops,
    hashSize,
    onDevice,
    blocked,
    ignored,
    isProtected,
    noAutoFlood,
    lastMod,
    editedMod,
    pending,
    muted,
    pathTried,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RadioContactRow &&
          other.publicKey == this.publicKey &&
          other.name == this.name &&
          other.type == this.type &&
          other.flags == this.flags &&
          other.lastAdvert == this.lastAdvert &&
          other.lastSeen == this.lastSeen &&
          other.firstSeen == this.firstSeen &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.path == this.path &&
          other.hops == this.hops &&
          other.hashSize == this.hashSize &&
          other.onDevice == this.onDevice &&
          other.blocked == this.blocked &&
          other.ignored == this.ignored &&
          other.isProtected == this.isProtected &&
          other.noAutoFlood == this.noAutoFlood &&
          other.lastMod == this.lastMod &&
          other.editedMod == this.editedMod &&
          other.pending == this.pending &&
          other.muted == this.muted &&
          other.pathTried == this.pathTried);
}

class RadioContactsCompanion extends UpdateCompanion<RadioContactRow> {
  final Value<String> publicKey;
  final Value<String> name;
  final Value<int> type;
  final Value<int> flags;
  final Value<int?> lastAdvert;
  final Value<int?> lastSeen;
  final Value<int?> firstSeen;
  final Value<double?> lat;
  final Value<double?> lon;
  final Value<String?> path;
  final Value<int?> hops;
  final Value<int?> hashSize;
  final Value<bool> onDevice;
  final Value<bool> blocked;
  final Value<bool> ignored;
  final Value<bool> isProtected;
  final Value<bool> noAutoFlood;
  final Value<int?> lastMod;
  final Value<int?> editedMod;
  final Value<bool> pending;
  final Value<bool> muted;
  final Value<bool> pathTried;
  final Value<int> rowid;
  const RadioContactsCompanion({
    this.publicKey = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.flags = const Value.absent(),
    this.lastAdvert = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.path = const Value.absent(),
    this.hops = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.onDevice = const Value.absent(),
    this.blocked = const Value.absent(),
    this.ignored = const Value.absent(),
    this.isProtected = const Value.absent(),
    this.noAutoFlood = const Value.absent(),
    this.lastMod = const Value.absent(),
    this.editedMod = const Value.absent(),
    this.pending = const Value.absent(),
    this.muted = const Value.absent(),
    this.pathTried = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RadioContactsCompanion.insert({
    required String publicKey,
    required String name,
    required int type,
    this.flags = const Value.absent(),
    this.lastAdvert = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.path = const Value.absent(),
    this.hops = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.onDevice = const Value.absent(),
    this.blocked = const Value.absent(),
    this.ignored = const Value.absent(),
    this.isProtected = const Value.absent(),
    this.noAutoFlood = const Value.absent(),
    this.lastMod = const Value.absent(),
    this.editedMod = const Value.absent(),
    this.pending = const Value.absent(),
    this.muted = const Value.absent(),
    this.pathTried = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : publicKey = Value(publicKey),
       name = Value(name),
       type = Value(type);
  static Insertable<RadioContactRow> custom({
    Expression<String>? publicKey,
    Expression<String>? name,
    Expression<int>? type,
    Expression<int>? flags,
    Expression<int>? lastAdvert,
    Expression<int>? lastSeen,
    Expression<int>? firstSeen,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<String>? path,
    Expression<int>? hops,
    Expression<int>? hashSize,
    Expression<bool>? onDevice,
    Expression<bool>? blocked,
    Expression<bool>? ignored,
    Expression<bool>? isProtected,
    Expression<bool>? noAutoFlood,
    Expression<int>? lastMod,
    Expression<int>? editedMod,
    Expression<bool>? pending,
    Expression<bool>? muted,
    Expression<bool>? pathTried,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publicKey != null) 'public_key': publicKey,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (flags != null) 'flags': flags,
      if (lastAdvert != null) 'last_advert': lastAdvert,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (firstSeen != null) 'first_seen': firstSeen,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (path != null) 'path': path,
      if (hops != null) 'hops': hops,
      if (hashSize != null) 'hash_size': hashSize,
      if (onDevice != null) 'on_device': onDevice,
      if (blocked != null) 'blocked': blocked,
      if (ignored != null) 'ignored': ignored,
      if (isProtected != null) 'protected': isProtected,
      if (noAutoFlood != null) 'no_auto_flood': noAutoFlood,
      if (lastMod != null) 'last_mod': lastMod,
      if (editedMod != null) 'edited_mod': editedMod,
      if (pending != null) 'pending': pending,
      if (muted != null) 'muted': muted,
      if (pathTried != null) 'path_tried': pathTried,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RadioContactsCompanion copyWith({
    Value<String>? publicKey,
    Value<String>? name,
    Value<int>? type,
    Value<int>? flags,
    Value<int?>? lastAdvert,
    Value<int?>? lastSeen,
    Value<int?>? firstSeen,
    Value<double?>? lat,
    Value<double?>? lon,
    Value<String?>? path,
    Value<int?>? hops,
    Value<int?>? hashSize,
    Value<bool>? onDevice,
    Value<bool>? blocked,
    Value<bool>? ignored,
    Value<bool>? isProtected,
    Value<bool>? noAutoFlood,
    Value<int?>? lastMod,
    Value<int?>? editedMod,
    Value<bool>? pending,
    Value<bool>? muted,
    Value<bool>? pathTried,
    Value<int>? rowid,
  }) {
    return RadioContactsCompanion(
      publicKey: publicKey ?? this.publicKey,
      name: name ?? this.name,
      type: type ?? this.type,
      flags: flags ?? this.flags,
      lastAdvert: lastAdvert ?? this.lastAdvert,
      lastSeen: lastSeen ?? this.lastSeen,
      firstSeen: firstSeen ?? this.firstSeen,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      path: path ?? this.path,
      hops: hops ?? this.hops,
      hashSize: hashSize ?? this.hashSize,
      onDevice: onDevice ?? this.onDevice,
      blocked: blocked ?? this.blocked,
      ignored: ignored ?? this.ignored,
      isProtected: isProtected ?? this.isProtected,
      noAutoFlood: noAutoFlood ?? this.noAutoFlood,
      lastMod: lastMod ?? this.lastMod,
      editedMod: editedMod ?? this.editedMod,
      pending: pending ?? this.pending,
      muted: muted ?? this.muted,
      pathTried: pathTried ?? this.pathTried,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publicKey.present) {
      map['public_key'] = Variable<String>(publicKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (flags.present) {
      map['flags'] = Variable<int>(flags.value);
    }
    if (lastAdvert.present) {
      map['last_advert'] = Variable<int>(lastAdvert.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<int>(lastSeen.value);
    }
    if (firstSeen.present) {
      map['first_seen'] = Variable<int>(firstSeen.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lon.present) {
      map['lon'] = Variable<double>(lon.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (hops.present) {
      map['hops'] = Variable<int>(hops.value);
    }
    if (hashSize.present) {
      map['hash_size'] = Variable<int>(hashSize.value);
    }
    if (onDevice.present) {
      map['on_device'] = Variable<bool>(onDevice.value);
    }
    if (blocked.present) {
      map['blocked'] = Variable<bool>(blocked.value);
    }
    if (ignored.present) {
      map['ignored'] = Variable<bool>(ignored.value);
    }
    if (isProtected.present) {
      map['protected'] = Variable<bool>(isProtected.value);
    }
    if (noAutoFlood.present) {
      map['no_auto_flood'] = Variable<bool>(noAutoFlood.value);
    }
    if (lastMod.present) {
      map['last_mod'] = Variable<int>(lastMod.value);
    }
    if (editedMod.present) {
      map['edited_mod'] = Variable<int>(editedMod.value);
    }
    if (pending.present) {
      map['pending'] = Variable<bool>(pending.value);
    }
    if (muted.present) {
      map['muted'] = Variable<bool>(muted.value);
    }
    if (pathTried.present) {
      map['path_tried'] = Variable<bool>(pathTried.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RadioContactsCompanion(')
          ..write('publicKey: $publicKey, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('flags: $flags, ')
          ..write('lastAdvert: $lastAdvert, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('path: $path, ')
          ..write('hops: $hops, ')
          ..write('hashSize: $hashSize, ')
          ..write('onDevice: $onDevice, ')
          ..write('blocked: $blocked, ')
          ..write('ignored: $ignored, ')
          ..write('isProtected: $isProtected, ')
          ..write('noAutoFlood: $noAutoFlood, ')
          ..write('lastMod: $lastMod, ')
          ..write('editedMod: $editedMod, ')
          ..write('pending: $pending, ')
          ..write('muted: $muted, ')
          ..write('pathTried: $pathTried, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedPathsTable extends SavedPaths
    with TableInfo<$SavedPathsTable, SavedPathRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedPathsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _publicKeyMeta = const VerificationMeta(
    'publicKey',
  );
  @override
  late final GeneratedColumn<String> publicKey = GeneratedColumn<String>(
    'public_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashSizeMeta = const VerificationMeta(
    'hashSize',
  );
  @override
  late final GeneratedColumn<int> hashSize = GeneratedColumn<int>(
    'hash_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    publicKey,
    path,
    hashSize,
    label,
    isPrimary,
    sort,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_paths';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedPathRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('public_key')) {
      context.handle(
        _publicKeyMeta,
        publicKey.isAcceptableOrUnknown(data['public_key']!, _publicKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_publicKeyMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('hash_size')) {
      context.handle(
        _hashSizeMeta,
        hashSize.isAcceptableOrUnknown(data['hash_size']!, _hashSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_hashSizeMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedPathRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedPathRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      publicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      hashSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hash_size'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $SavedPathsTable createAlias(String alias) {
    return $SavedPathsTable(attachedDatabase, alias);
  }
}

class SavedPathRow extends DataClass implements Insertable<SavedPathRow> {
  final int id;
  final String publicKey;
  final String path;
  final int hashSize;
  final String label;
  final bool isPrimary;
  final int sort;
  const SavedPathRow({
    required this.id,
    required this.publicKey,
    required this.path,
    required this.hashSize,
    required this.label,
    required this.isPrimary,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['public_key'] = Variable<String>(publicKey);
    map['path'] = Variable<String>(path);
    map['hash_size'] = Variable<int>(hashSize);
    map['label'] = Variable<String>(label);
    map['is_primary'] = Variable<bool>(isPrimary);
    map['sort'] = Variable<int>(sort);
    return map;
  }

  SavedPathsCompanion toCompanion(bool nullToAbsent) {
    return SavedPathsCompanion(
      id: Value(id),
      publicKey: Value(publicKey),
      path: Value(path),
      hashSize: Value(hashSize),
      label: Value(label),
      isPrimary: Value(isPrimary),
      sort: Value(sort),
    );
  }

  factory SavedPathRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedPathRow(
      id: serializer.fromJson<int>(json['id']),
      publicKey: serializer.fromJson<String>(json['publicKey']),
      path: serializer.fromJson<String>(json['path']),
      hashSize: serializer.fromJson<int>(json['hashSize']),
      label: serializer.fromJson<String>(json['label']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      sort: serializer.fromJson<int>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'publicKey': serializer.toJson<String>(publicKey),
      'path': serializer.toJson<String>(path),
      'hashSize': serializer.toJson<int>(hashSize),
      'label': serializer.toJson<String>(label),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'sort': serializer.toJson<int>(sort),
    };
  }

  SavedPathRow copyWith({
    int? id,
    String? publicKey,
    String? path,
    int? hashSize,
    String? label,
    bool? isPrimary,
    int? sort,
  }) => SavedPathRow(
    id: id ?? this.id,
    publicKey: publicKey ?? this.publicKey,
    path: path ?? this.path,
    hashSize: hashSize ?? this.hashSize,
    label: label ?? this.label,
    isPrimary: isPrimary ?? this.isPrimary,
    sort: sort ?? this.sort,
  );
  SavedPathRow copyWithCompanion(SavedPathsCompanion data) {
    return SavedPathRow(
      id: data.id.present ? data.id.value : this.id,
      publicKey: data.publicKey.present ? data.publicKey.value : this.publicKey,
      path: data.path.present ? data.path.value : this.path,
      hashSize: data.hashSize.present ? data.hashSize.value : this.hashSize,
      label: data.label.present ? data.label.value : this.label,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedPathRow(')
          ..write('id: $id, ')
          ..write('publicKey: $publicKey, ')
          ..write('path: $path, ')
          ..write('hashSize: $hashSize, ')
          ..write('label: $label, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, publicKey, path, hashSize, label, isPrimary, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedPathRow &&
          other.id == this.id &&
          other.publicKey == this.publicKey &&
          other.path == this.path &&
          other.hashSize == this.hashSize &&
          other.label == this.label &&
          other.isPrimary == this.isPrimary &&
          other.sort == this.sort);
}

class SavedPathsCompanion extends UpdateCompanion<SavedPathRow> {
  final Value<int> id;
  final Value<String> publicKey;
  final Value<String> path;
  final Value<int> hashSize;
  final Value<String> label;
  final Value<bool> isPrimary;
  final Value<int> sort;
  const SavedPathsCompanion({
    this.id = const Value.absent(),
    this.publicKey = const Value.absent(),
    this.path = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.label = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.sort = const Value.absent(),
  });
  SavedPathsCompanion.insert({
    this.id = const Value.absent(),
    required String publicKey,
    required String path,
    required int hashSize,
    this.label = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.sort = const Value.absent(),
  }) : publicKey = Value(publicKey),
       path = Value(path),
       hashSize = Value(hashSize);
  static Insertable<SavedPathRow> custom({
    Expression<int>? id,
    Expression<String>? publicKey,
    Expression<String>? path,
    Expression<int>? hashSize,
    Expression<String>? label,
    Expression<bool>? isPrimary,
    Expression<int>? sort,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (publicKey != null) 'public_key': publicKey,
      if (path != null) 'path': path,
      if (hashSize != null) 'hash_size': hashSize,
      if (label != null) 'label': label,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (sort != null) 'sort': sort,
    });
  }

  SavedPathsCompanion copyWith({
    Value<int>? id,
    Value<String>? publicKey,
    Value<String>? path,
    Value<int>? hashSize,
    Value<String>? label,
    Value<bool>? isPrimary,
    Value<int>? sort,
  }) {
    return SavedPathsCompanion(
      id: id ?? this.id,
      publicKey: publicKey ?? this.publicKey,
      path: path ?? this.path,
      hashSize: hashSize ?? this.hashSize,
      label: label ?? this.label,
      isPrimary: isPrimary ?? this.isPrimary,
      sort: sort ?? this.sort,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (publicKey.present) {
      map['public_key'] = Variable<String>(publicKey.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (hashSize.present) {
      map['hash_size'] = Variable<int>(hashSize.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedPathsCompanion(')
          ..write('id: $id, ')
          ..write('publicKey: $publicKey, ')
          ..write('path: $path, ')
          ..write('hashSize: $hashSize, ')
          ..write('label: $label, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }
}

class $RegionsTable extends Regions with TableInfo<$RegionsTable, RegionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, isDefault];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'regions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $RegionsTable createAlias(String alias) {
    return $RegionsTable(attachedDatabase, alias);
  }
}

class RegionRow extends DataClass implements Insertable<RegionRow> {
  final int id;

  /// The key follows from the name, as in mc-webui.
  final String name;

  /// The radio's own default, as it last said.
  final bool isDefault;
  const RegionRow({
    required this.id,
    required this.name,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  RegionsCompanion toCompanion(bool nullToAbsent) {
    return RegionsCompanion(
      id: Value(id),
      name: Value(name),
      isDefault: Value(isDefault),
    );
  }

  factory RegionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegionRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  RegionRow copyWith({int? id, String? name, bool? isDefault}) => RegionRow(
    id: id ?? this.id,
    name: name ?? this.name,
    isDefault: isDefault ?? this.isDefault,
  );
  RegionRow copyWithCompanion(RegionsCompanion data) {
    return RegionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegionRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, isDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegionRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.isDefault == this.isDefault);
}

class RegionsCompanion extends UpdateCompanion<RegionRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> isDefault;
  const RegionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isDefault = const Value.absent(),
  });
  RegionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.isDefault = const Value.absent(),
  }) : name = Value(name);
  static Insertable<RegionRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? isDefault,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isDefault != null) 'is_default': isDefault,
    });
  }

  RegionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? isDefault,
  }) {
    return RegionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }
}

class $RadioMessagesTable extends RadioMessages
    with TableInfo<$RadioMessagesTable, RadioMessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RadioMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nMeta = const VerificationMeta('n');
  @override
  late final GeneratedColumn<int> n = GeneratedColumn<int>(
    'n',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _conversationMeta = const VerificationMeta(
    'conversation',
  );
  @override
  late final GeneratedColumn<String> conversation = GeneratedColumn<String>(
    'conversation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dedupMeta = const VerificationMeta('dedup');
  @override
  late final GeneratedColumn<String> dedup = GeneratedColumn<String>(
    'dedup',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tsMeta = const VerificationMeta('ts');
  @override
  late final GeneratedColumn<int> ts = GeneratedColumn<int>(
    'ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderTsMeta = const VerificationMeta(
    'senderTs',
  );
  @override
  late final GeneratedColumn<int> senderTs = GeneratedColumn<int>(
    'sender_ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownMeta = const VerificationMeta('own');
  @override
  late final GeneratedColumn<bool> own = GeneratedColumn<bool>(
    'own',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("own" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _txtTypeMeta = const VerificationMeta(
    'txtType',
  );
  @override
  late final GeneratedColumn<int> txtType = GeneratedColumn<int>(
    'txt_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hopsMeta = const VerificationMeta('hops');
  @override
  late final GeneratedColumn<int> hops = GeneratedColumn<int>(
    'hops',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hashSizeMeta = const VerificationMeta(
    'hashSize',
  );
  @override
  late final GeneratedColumn<int> hashSize = GeneratedColumn<int>(
    'hash_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snrMeta = const VerificationMeta('snr');
  @override
  late final GeneratedColumn<double> snr = GeneratedColumn<double>(
    'snr',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rssiMeta = const VerificationMeta('rssi');
  @override
  late final GeneratedColumn<int> rssi = GeneratedColumn<int>(
    'rssi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cutMeta = const VerificationMeta('cut');
  @override
  late final GeneratedColumn<bool> cut = GeneratedColumn<bool>(
    'cut',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cut" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _packetHashMeta = const VerificationMeta(
    'packetHash',
  );
  @override
  late final GeneratedColumn<String> packetHash = GeneratedColumn<String>(
    'packet_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawPacketMeta = const VerificationMeta(
    'rawPacket',
  );
  @override
  late final GeneratedColumn<Uint8List> rawPacket = GeneratedColumn<Uint8List>(
    'raw_packet',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveryStatusMeta = const VerificationMeta(
    'deliveryStatus',
  );
  @override
  late final GeneratedColumn<String> deliveryStatus = GeneratedColumn<String>(
    'delivery_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveryAttemptMeta = const VerificationMeta(
    'deliveryAttempt',
  );
  @override
  late final GeneratedColumn<int> deliveryAttempt = GeneratedColumn<int>(
    'delivery_attempt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveryMaxAttemptsMeta =
      const VerificationMeta('deliveryMaxAttempts');
  @override
  late final GeneratedColumn<int> deliveryMaxAttempts = GeneratedColumn<int>(
    'delivery_max_attempts',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveryPathMeta = const VerificationMeta(
    'deliveryPath',
  );
  @override
  late final GeneratedColumn<String> deliveryPath = GeneratedColumn<String>(
    'delivery_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveryHashSizeMeta = const VerificationMeta(
    'deliveryHashSize',
  );
  @override
  late final GeneratedColumn<int> deliveryHashSize = GeneratedColumn<int>(
    'delivery_hash_size',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _echoStateMeta = const VerificationMeta(
    'echoState',
  );
  @override
  late final GeneratedColumn<String> echoState = GeneratedColumn<String>(
    'echo_state',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoResentMeta = const VerificationMeta(
    'autoResent',
  );
  @override
  late final GeneratedColumn<bool> autoResent = GeneratedColumn<bool>(
    'auto_resent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_resent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    n,
    conversation,
    dedup,
    body,
    ts,
    senderTs,
    own,
    sender,
    txtType,
    hops,
    hashSize,
    snr,
    rssi,
    cut,
    region,
    packetHash,
    rawPacket,
    deliveryStatus,
    deliveryAttempt,
    deliveryMaxAttempts,
    deliveryPath,
    deliveryHashSize,
    echoState,
    autoResent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<RadioMessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    }
    if (data.containsKey('conversation')) {
      context.handle(
        _conversationMeta,
        conversation.isAcceptableOrUnknown(
          data['conversation']!,
          _conversationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationMeta);
    }
    if (data.containsKey('dedup')) {
      context.handle(
        _dedupMeta,
        dedup.isAcceptableOrUnknown(data['dedup']!, _dedupMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('ts')) {
      context.handle(_tsMeta, ts.isAcceptableOrUnknown(data['ts']!, _tsMeta));
    } else if (isInserting) {
      context.missing(_tsMeta);
    }
    if (data.containsKey('sender_ts')) {
      context.handle(
        _senderTsMeta,
        senderTs.isAcceptableOrUnknown(data['sender_ts']!, _senderTsMeta),
      );
    } else if (isInserting) {
      context.missing(_senderTsMeta);
    }
    if (data.containsKey('own')) {
      context.handle(
        _ownMeta,
        own.isAcceptableOrUnknown(data['own']!, _ownMeta),
      );
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    }
    if (data.containsKey('txt_type')) {
      context.handle(
        _txtTypeMeta,
        txtType.isAcceptableOrUnknown(data['txt_type']!, _txtTypeMeta),
      );
    }
    if (data.containsKey('hops')) {
      context.handle(
        _hopsMeta,
        hops.isAcceptableOrUnknown(data['hops']!, _hopsMeta),
      );
    }
    if (data.containsKey('hash_size')) {
      context.handle(
        _hashSizeMeta,
        hashSize.isAcceptableOrUnknown(data['hash_size']!, _hashSizeMeta),
      );
    }
    if (data.containsKey('snr')) {
      context.handle(
        _snrMeta,
        snr.isAcceptableOrUnknown(data['snr']!, _snrMeta),
      );
    }
    if (data.containsKey('rssi')) {
      context.handle(
        _rssiMeta,
        rssi.isAcceptableOrUnknown(data['rssi']!, _rssiMeta),
      );
    }
    if (data.containsKey('cut')) {
      context.handle(
        _cutMeta,
        cut.isAcceptableOrUnknown(data['cut']!, _cutMeta),
      );
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    if (data.containsKey('packet_hash')) {
      context.handle(
        _packetHashMeta,
        packetHash.isAcceptableOrUnknown(data['packet_hash']!, _packetHashMeta),
      );
    }
    if (data.containsKey('raw_packet')) {
      context.handle(
        _rawPacketMeta,
        rawPacket.isAcceptableOrUnknown(data['raw_packet']!, _rawPacketMeta),
      );
    }
    if (data.containsKey('delivery_status')) {
      context.handle(
        _deliveryStatusMeta,
        deliveryStatus.isAcceptableOrUnknown(
          data['delivery_status']!,
          _deliveryStatusMeta,
        ),
      );
    }
    if (data.containsKey('delivery_attempt')) {
      context.handle(
        _deliveryAttemptMeta,
        deliveryAttempt.isAcceptableOrUnknown(
          data['delivery_attempt']!,
          _deliveryAttemptMeta,
        ),
      );
    }
    if (data.containsKey('delivery_max_attempts')) {
      context.handle(
        _deliveryMaxAttemptsMeta,
        deliveryMaxAttempts.isAcceptableOrUnknown(
          data['delivery_max_attempts']!,
          _deliveryMaxAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('delivery_path')) {
      context.handle(
        _deliveryPathMeta,
        deliveryPath.isAcceptableOrUnknown(
          data['delivery_path']!,
          _deliveryPathMeta,
        ),
      );
    }
    if (data.containsKey('delivery_hash_size')) {
      context.handle(
        _deliveryHashSizeMeta,
        deliveryHashSize.isAcceptableOrUnknown(
          data['delivery_hash_size']!,
          _deliveryHashSizeMeta,
        ),
      );
    }
    if (data.containsKey('echo_state')) {
      context.handle(
        _echoStateMeta,
        echoState.isAcceptableOrUnknown(data['echo_state']!, _echoStateMeta),
      );
    }
    if (data.containsKey('auto_resent')) {
      context.handle(
        _autoResentMeta,
        autoResent.isAcceptableOrUnknown(data['auto_resent']!, _autoResentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {n};
  @override
  RadioMessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RadioMessageRow(
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      conversation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation'],
      )!,
      dedup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      ts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ts'],
      )!,
      senderTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sender_ts'],
      )!,
      own: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}own'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      ),
      txtType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}txt_type'],
      )!,
      hops: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hops'],
      ),
      hashSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hash_size'],
      ),
      snr: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}snr'],
      ),
      rssi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rssi'],
      ),
      cut: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cut'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      ),
      packetHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}packet_hash'],
      ),
      rawPacket: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}raw_packet'],
      ),
      deliveryStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_status'],
      ),
      deliveryAttempt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delivery_attempt'],
      ),
      deliveryMaxAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delivery_max_attempts'],
      ),
      deliveryPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_path'],
      ),
      deliveryHashSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delivery_hash_size'],
      ),
      echoState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}echo_state'],
      ),
      autoResent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_resent'],
      )!,
    );
  }

  @override
  $RadioMessagesTable createAlias(String alias) {
    return $RadioMessagesTable(attachedDatabase, alias);
  }
}

class RadioMessageRow extends DataClass implements Insertable<RadioMessageRow> {
  /// Given by this phone, never used twice. The id is `cm:<n>` or `dm:<n>`;
  /// one sequence serves both. Also the row id of the search index.
  final int n;

  /// `c:<channel id>`, `d:<public key>`, or `d:<12 hex>` while the sender's
  /// key is not known.
  final String conversation;

  /// The same for every repeat of a message (see [dedupKey]).
  final String dedup;
  final String body;

  /// Unix seconds, for order and display.
  final int ts;

  /// The sender's clock, as in the packet.
  final int senderTs;
  final bool own;

  /// Channel sender or room author; null for a direct message.
  final String? sender;
  final int txtType;
  final int? hops;
  final int? hashSize;
  final double? snr;
  final int? rssi;

  /// The end of the text was lost between the radio and the phone.
  final bool cut;
  final String? region;
  final String? packetHash;

  /// The packet of an own message as sent, to send the very same one again;
  /// of another's as first heard (its region is in there). Null: not heard,
  /// as the phone was away or the packet too long for the RX log.
  final Uint8List? rawPacket;

  /// Own direct messages: pending, delivered, failed.
  final String? deliveryStatus;
  final int? deliveryAttempt;
  final int? deliveryMaxAttempts;
  final String? deliveryPath;
  final int? deliveryHashSize;

  /// Own channel messages: see [EchoState]. Null: sent before it was watched.
  final String? echoState;

  /// The app sent it once more by itself.
  final bool autoResent;
  const RadioMessageRow({
    required this.n,
    required this.conversation,
    required this.dedup,
    required this.body,
    required this.ts,
    required this.senderTs,
    required this.own,
    this.sender,
    required this.txtType,
    this.hops,
    this.hashSize,
    this.snr,
    this.rssi,
    required this.cut,
    this.region,
    this.packetHash,
    this.rawPacket,
    this.deliveryStatus,
    this.deliveryAttempt,
    this.deliveryMaxAttempts,
    this.deliveryPath,
    this.deliveryHashSize,
    this.echoState,
    required this.autoResent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['n'] = Variable<int>(n);
    map['conversation'] = Variable<String>(conversation);
    map['dedup'] = Variable<String>(dedup);
    map['body'] = Variable<String>(body);
    map['ts'] = Variable<int>(ts);
    map['sender_ts'] = Variable<int>(senderTs);
    map['own'] = Variable<bool>(own);
    if (!nullToAbsent || sender != null) {
      map['sender'] = Variable<String>(sender);
    }
    map['txt_type'] = Variable<int>(txtType);
    if (!nullToAbsent || hops != null) {
      map['hops'] = Variable<int>(hops);
    }
    if (!nullToAbsent || hashSize != null) {
      map['hash_size'] = Variable<int>(hashSize);
    }
    if (!nullToAbsent || snr != null) {
      map['snr'] = Variable<double>(snr);
    }
    if (!nullToAbsent || rssi != null) {
      map['rssi'] = Variable<int>(rssi);
    }
    map['cut'] = Variable<bool>(cut);
    if (!nullToAbsent || region != null) {
      map['region'] = Variable<String>(region);
    }
    if (!nullToAbsent || packetHash != null) {
      map['packet_hash'] = Variable<String>(packetHash);
    }
    if (!nullToAbsent || rawPacket != null) {
      map['raw_packet'] = Variable<Uint8List>(rawPacket);
    }
    if (!nullToAbsent || deliveryStatus != null) {
      map['delivery_status'] = Variable<String>(deliveryStatus);
    }
    if (!nullToAbsent || deliveryAttempt != null) {
      map['delivery_attempt'] = Variable<int>(deliveryAttempt);
    }
    if (!nullToAbsent || deliveryMaxAttempts != null) {
      map['delivery_max_attempts'] = Variable<int>(deliveryMaxAttempts);
    }
    if (!nullToAbsent || deliveryPath != null) {
      map['delivery_path'] = Variable<String>(deliveryPath);
    }
    if (!nullToAbsent || deliveryHashSize != null) {
      map['delivery_hash_size'] = Variable<int>(deliveryHashSize);
    }
    if (!nullToAbsent || echoState != null) {
      map['echo_state'] = Variable<String>(echoState);
    }
    map['auto_resent'] = Variable<bool>(autoResent);
    return map;
  }

  RadioMessagesCompanion toCompanion(bool nullToAbsent) {
    return RadioMessagesCompanion(
      n: Value(n),
      conversation: Value(conversation),
      dedup: Value(dedup),
      body: Value(body),
      ts: Value(ts),
      senderTs: Value(senderTs),
      own: Value(own),
      sender: sender == null && nullToAbsent
          ? const Value.absent()
          : Value(sender),
      txtType: Value(txtType),
      hops: hops == null && nullToAbsent ? const Value.absent() : Value(hops),
      hashSize: hashSize == null && nullToAbsent
          ? const Value.absent()
          : Value(hashSize),
      snr: snr == null && nullToAbsent ? const Value.absent() : Value(snr),
      rssi: rssi == null && nullToAbsent ? const Value.absent() : Value(rssi),
      cut: Value(cut),
      region: region == null && nullToAbsent
          ? const Value.absent()
          : Value(region),
      packetHash: packetHash == null && nullToAbsent
          ? const Value.absent()
          : Value(packetHash),
      rawPacket: rawPacket == null && nullToAbsent
          ? const Value.absent()
          : Value(rawPacket),
      deliveryStatus: deliveryStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveryStatus),
      deliveryAttempt: deliveryAttempt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveryAttempt),
      deliveryMaxAttempts: deliveryMaxAttempts == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveryMaxAttempts),
      deliveryPath: deliveryPath == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveryPath),
      deliveryHashSize: deliveryHashSize == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveryHashSize),
      echoState: echoState == null && nullToAbsent
          ? const Value.absent()
          : Value(echoState),
      autoResent: Value(autoResent),
    );
  }

  factory RadioMessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RadioMessageRow(
      n: serializer.fromJson<int>(json['n']),
      conversation: serializer.fromJson<String>(json['conversation']),
      dedup: serializer.fromJson<String>(json['dedup']),
      body: serializer.fromJson<String>(json['body']),
      ts: serializer.fromJson<int>(json['ts']),
      senderTs: serializer.fromJson<int>(json['senderTs']),
      own: serializer.fromJson<bool>(json['own']),
      sender: serializer.fromJson<String?>(json['sender']),
      txtType: serializer.fromJson<int>(json['txtType']),
      hops: serializer.fromJson<int?>(json['hops']),
      hashSize: serializer.fromJson<int?>(json['hashSize']),
      snr: serializer.fromJson<double?>(json['snr']),
      rssi: serializer.fromJson<int?>(json['rssi']),
      cut: serializer.fromJson<bool>(json['cut']),
      region: serializer.fromJson<String?>(json['region']),
      packetHash: serializer.fromJson<String?>(json['packetHash']),
      rawPacket: serializer.fromJson<Uint8List?>(json['rawPacket']),
      deliveryStatus: serializer.fromJson<String?>(json['deliveryStatus']),
      deliveryAttempt: serializer.fromJson<int?>(json['deliveryAttempt']),
      deliveryMaxAttempts: serializer.fromJson<int?>(
        json['deliveryMaxAttempts'],
      ),
      deliveryPath: serializer.fromJson<String?>(json['deliveryPath']),
      deliveryHashSize: serializer.fromJson<int?>(json['deliveryHashSize']),
      echoState: serializer.fromJson<String?>(json['echoState']),
      autoResent: serializer.fromJson<bool>(json['autoResent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'n': serializer.toJson<int>(n),
      'conversation': serializer.toJson<String>(conversation),
      'dedup': serializer.toJson<String>(dedup),
      'body': serializer.toJson<String>(body),
      'ts': serializer.toJson<int>(ts),
      'senderTs': serializer.toJson<int>(senderTs),
      'own': serializer.toJson<bool>(own),
      'sender': serializer.toJson<String?>(sender),
      'txtType': serializer.toJson<int>(txtType),
      'hops': serializer.toJson<int?>(hops),
      'hashSize': serializer.toJson<int?>(hashSize),
      'snr': serializer.toJson<double?>(snr),
      'rssi': serializer.toJson<int?>(rssi),
      'cut': serializer.toJson<bool>(cut),
      'region': serializer.toJson<String?>(region),
      'packetHash': serializer.toJson<String?>(packetHash),
      'rawPacket': serializer.toJson<Uint8List?>(rawPacket),
      'deliveryStatus': serializer.toJson<String?>(deliveryStatus),
      'deliveryAttempt': serializer.toJson<int?>(deliveryAttempt),
      'deliveryMaxAttempts': serializer.toJson<int?>(deliveryMaxAttempts),
      'deliveryPath': serializer.toJson<String?>(deliveryPath),
      'deliveryHashSize': serializer.toJson<int?>(deliveryHashSize),
      'echoState': serializer.toJson<String?>(echoState),
      'autoResent': serializer.toJson<bool>(autoResent),
    };
  }

  RadioMessageRow copyWith({
    int? n,
    String? conversation,
    String? dedup,
    String? body,
    int? ts,
    int? senderTs,
    bool? own,
    Value<String?> sender = const Value.absent(),
    int? txtType,
    Value<int?> hops = const Value.absent(),
    Value<int?> hashSize = const Value.absent(),
    Value<double?> snr = const Value.absent(),
    Value<int?> rssi = const Value.absent(),
    bool? cut,
    Value<String?> region = const Value.absent(),
    Value<String?> packetHash = const Value.absent(),
    Value<Uint8List?> rawPacket = const Value.absent(),
    Value<String?> deliveryStatus = const Value.absent(),
    Value<int?> deliveryAttempt = const Value.absent(),
    Value<int?> deliveryMaxAttempts = const Value.absent(),
    Value<String?> deliveryPath = const Value.absent(),
    Value<int?> deliveryHashSize = const Value.absent(),
    Value<String?> echoState = const Value.absent(),
    bool? autoResent,
  }) => RadioMessageRow(
    n: n ?? this.n,
    conversation: conversation ?? this.conversation,
    dedup: dedup ?? this.dedup,
    body: body ?? this.body,
    ts: ts ?? this.ts,
    senderTs: senderTs ?? this.senderTs,
    own: own ?? this.own,
    sender: sender.present ? sender.value : this.sender,
    txtType: txtType ?? this.txtType,
    hops: hops.present ? hops.value : this.hops,
    hashSize: hashSize.present ? hashSize.value : this.hashSize,
    snr: snr.present ? snr.value : this.snr,
    rssi: rssi.present ? rssi.value : this.rssi,
    cut: cut ?? this.cut,
    region: region.present ? region.value : this.region,
    packetHash: packetHash.present ? packetHash.value : this.packetHash,
    rawPacket: rawPacket.present ? rawPacket.value : this.rawPacket,
    deliveryStatus: deliveryStatus.present
        ? deliveryStatus.value
        : this.deliveryStatus,
    deliveryAttempt: deliveryAttempt.present
        ? deliveryAttempt.value
        : this.deliveryAttempt,
    deliveryMaxAttempts: deliveryMaxAttempts.present
        ? deliveryMaxAttempts.value
        : this.deliveryMaxAttempts,
    deliveryPath: deliveryPath.present ? deliveryPath.value : this.deliveryPath,
    deliveryHashSize: deliveryHashSize.present
        ? deliveryHashSize.value
        : this.deliveryHashSize,
    echoState: echoState.present ? echoState.value : this.echoState,
    autoResent: autoResent ?? this.autoResent,
  );
  RadioMessageRow copyWithCompanion(RadioMessagesCompanion data) {
    return RadioMessageRow(
      n: data.n.present ? data.n.value : this.n,
      conversation: data.conversation.present
          ? data.conversation.value
          : this.conversation,
      dedup: data.dedup.present ? data.dedup.value : this.dedup,
      body: data.body.present ? data.body.value : this.body,
      ts: data.ts.present ? data.ts.value : this.ts,
      senderTs: data.senderTs.present ? data.senderTs.value : this.senderTs,
      own: data.own.present ? data.own.value : this.own,
      sender: data.sender.present ? data.sender.value : this.sender,
      txtType: data.txtType.present ? data.txtType.value : this.txtType,
      hops: data.hops.present ? data.hops.value : this.hops,
      hashSize: data.hashSize.present ? data.hashSize.value : this.hashSize,
      snr: data.snr.present ? data.snr.value : this.snr,
      rssi: data.rssi.present ? data.rssi.value : this.rssi,
      cut: data.cut.present ? data.cut.value : this.cut,
      region: data.region.present ? data.region.value : this.region,
      packetHash: data.packetHash.present
          ? data.packetHash.value
          : this.packetHash,
      rawPacket: data.rawPacket.present ? data.rawPacket.value : this.rawPacket,
      deliveryStatus: data.deliveryStatus.present
          ? data.deliveryStatus.value
          : this.deliveryStatus,
      deliveryAttempt: data.deliveryAttempt.present
          ? data.deliveryAttempt.value
          : this.deliveryAttempt,
      deliveryMaxAttempts: data.deliveryMaxAttempts.present
          ? data.deliveryMaxAttempts.value
          : this.deliveryMaxAttempts,
      deliveryPath: data.deliveryPath.present
          ? data.deliveryPath.value
          : this.deliveryPath,
      deliveryHashSize: data.deliveryHashSize.present
          ? data.deliveryHashSize.value
          : this.deliveryHashSize,
      echoState: data.echoState.present ? data.echoState.value : this.echoState,
      autoResent: data.autoResent.present
          ? data.autoResent.value
          : this.autoResent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RadioMessageRow(')
          ..write('n: $n, ')
          ..write('conversation: $conversation, ')
          ..write('dedup: $dedup, ')
          ..write('body: $body, ')
          ..write('ts: $ts, ')
          ..write('senderTs: $senderTs, ')
          ..write('own: $own, ')
          ..write('sender: $sender, ')
          ..write('txtType: $txtType, ')
          ..write('hops: $hops, ')
          ..write('hashSize: $hashSize, ')
          ..write('snr: $snr, ')
          ..write('rssi: $rssi, ')
          ..write('cut: $cut, ')
          ..write('region: $region, ')
          ..write('packetHash: $packetHash, ')
          ..write('rawPacket: $rawPacket, ')
          ..write('deliveryStatus: $deliveryStatus, ')
          ..write('deliveryAttempt: $deliveryAttempt, ')
          ..write('deliveryMaxAttempts: $deliveryMaxAttempts, ')
          ..write('deliveryPath: $deliveryPath, ')
          ..write('deliveryHashSize: $deliveryHashSize, ')
          ..write('echoState: $echoState, ')
          ..write('autoResent: $autoResent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    n,
    conversation,
    dedup,
    body,
    ts,
    senderTs,
    own,
    sender,
    txtType,
    hops,
    hashSize,
    snr,
    rssi,
    cut,
    region,
    packetHash,
    $driftBlobEquality.hash(rawPacket),
    deliveryStatus,
    deliveryAttempt,
    deliveryMaxAttempts,
    deliveryPath,
    deliveryHashSize,
    echoState,
    autoResent,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RadioMessageRow &&
          other.n == this.n &&
          other.conversation == this.conversation &&
          other.dedup == this.dedup &&
          other.body == this.body &&
          other.ts == this.ts &&
          other.senderTs == this.senderTs &&
          other.own == this.own &&
          other.sender == this.sender &&
          other.txtType == this.txtType &&
          other.hops == this.hops &&
          other.hashSize == this.hashSize &&
          other.snr == this.snr &&
          other.rssi == this.rssi &&
          other.cut == this.cut &&
          other.region == this.region &&
          other.packetHash == this.packetHash &&
          $driftBlobEquality.equals(other.rawPacket, this.rawPacket) &&
          other.deliveryStatus == this.deliveryStatus &&
          other.deliveryAttempt == this.deliveryAttempt &&
          other.deliveryMaxAttempts == this.deliveryMaxAttempts &&
          other.deliveryPath == this.deliveryPath &&
          other.deliveryHashSize == this.deliveryHashSize &&
          other.echoState == this.echoState &&
          other.autoResent == this.autoResent);
}

class RadioMessagesCompanion extends UpdateCompanion<RadioMessageRow> {
  final Value<int> n;
  final Value<String> conversation;
  final Value<String> dedup;
  final Value<String> body;
  final Value<int> ts;
  final Value<int> senderTs;
  final Value<bool> own;
  final Value<String?> sender;
  final Value<int> txtType;
  final Value<int?> hops;
  final Value<int?> hashSize;
  final Value<double?> snr;
  final Value<int?> rssi;
  final Value<bool> cut;
  final Value<String?> region;
  final Value<String?> packetHash;
  final Value<Uint8List?> rawPacket;
  final Value<String?> deliveryStatus;
  final Value<int?> deliveryAttempt;
  final Value<int?> deliveryMaxAttempts;
  final Value<String?> deliveryPath;
  final Value<int?> deliveryHashSize;
  final Value<String?> echoState;
  final Value<bool> autoResent;
  const RadioMessagesCompanion({
    this.n = const Value.absent(),
    this.conversation = const Value.absent(),
    this.dedup = const Value.absent(),
    this.body = const Value.absent(),
    this.ts = const Value.absent(),
    this.senderTs = const Value.absent(),
    this.own = const Value.absent(),
    this.sender = const Value.absent(),
    this.txtType = const Value.absent(),
    this.hops = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.snr = const Value.absent(),
    this.rssi = const Value.absent(),
    this.cut = const Value.absent(),
    this.region = const Value.absent(),
    this.packetHash = const Value.absent(),
    this.rawPacket = const Value.absent(),
    this.deliveryStatus = const Value.absent(),
    this.deliveryAttempt = const Value.absent(),
    this.deliveryMaxAttempts = const Value.absent(),
    this.deliveryPath = const Value.absent(),
    this.deliveryHashSize = const Value.absent(),
    this.echoState = const Value.absent(),
    this.autoResent = const Value.absent(),
  });
  RadioMessagesCompanion.insert({
    this.n = const Value.absent(),
    required String conversation,
    required String dedup,
    required String body,
    required int ts,
    required int senderTs,
    this.own = const Value.absent(),
    this.sender = const Value.absent(),
    this.txtType = const Value.absent(),
    this.hops = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.snr = const Value.absent(),
    this.rssi = const Value.absent(),
    this.cut = const Value.absent(),
    this.region = const Value.absent(),
    this.packetHash = const Value.absent(),
    this.rawPacket = const Value.absent(),
    this.deliveryStatus = const Value.absent(),
    this.deliveryAttempt = const Value.absent(),
    this.deliveryMaxAttempts = const Value.absent(),
    this.deliveryPath = const Value.absent(),
    this.deliveryHashSize = const Value.absent(),
    this.echoState = const Value.absent(),
    this.autoResent = const Value.absent(),
  }) : conversation = Value(conversation),
       dedup = Value(dedup),
       body = Value(body),
       ts = Value(ts),
       senderTs = Value(senderTs);
  static Insertable<RadioMessageRow> custom({
    Expression<int>? n,
    Expression<String>? conversation,
    Expression<String>? dedup,
    Expression<String>? body,
    Expression<int>? ts,
    Expression<int>? senderTs,
    Expression<bool>? own,
    Expression<String>? sender,
    Expression<int>? txtType,
    Expression<int>? hops,
    Expression<int>? hashSize,
    Expression<double>? snr,
    Expression<int>? rssi,
    Expression<bool>? cut,
    Expression<String>? region,
    Expression<String>? packetHash,
    Expression<Uint8List>? rawPacket,
    Expression<String>? deliveryStatus,
    Expression<int>? deliveryAttempt,
    Expression<int>? deliveryMaxAttempts,
    Expression<String>? deliveryPath,
    Expression<int>? deliveryHashSize,
    Expression<String>? echoState,
    Expression<bool>? autoResent,
  }) {
    return RawValuesInsertable({
      if (n != null) 'n': n,
      if (conversation != null) 'conversation': conversation,
      if (dedup != null) 'dedup': dedup,
      if (body != null) 'body': body,
      if (ts != null) 'ts': ts,
      if (senderTs != null) 'sender_ts': senderTs,
      if (own != null) 'own': own,
      if (sender != null) 'sender': sender,
      if (txtType != null) 'txt_type': txtType,
      if (hops != null) 'hops': hops,
      if (hashSize != null) 'hash_size': hashSize,
      if (snr != null) 'snr': snr,
      if (rssi != null) 'rssi': rssi,
      if (cut != null) 'cut': cut,
      if (region != null) 'region': region,
      if (packetHash != null) 'packet_hash': packetHash,
      if (rawPacket != null) 'raw_packet': rawPacket,
      if (deliveryStatus != null) 'delivery_status': deliveryStatus,
      if (deliveryAttempt != null) 'delivery_attempt': deliveryAttempt,
      if (deliveryMaxAttempts != null)
        'delivery_max_attempts': deliveryMaxAttempts,
      if (deliveryPath != null) 'delivery_path': deliveryPath,
      if (deliveryHashSize != null) 'delivery_hash_size': deliveryHashSize,
      if (echoState != null) 'echo_state': echoState,
      if (autoResent != null) 'auto_resent': autoResent,
    });
  }

  RadioMessagesCompanion copyWith({
    Value<int>? n,
    Value<String>? conversation,
    Value<String>? dedup,
    Value<String>? body,
    Value<int>? ts,
    Value<int>? senderTs,
    Value<bool>? own,
    Value<String?>? sender,
    Value<int>? txtType,
    Value<int?>? hops,
    Value<int?>? hashSize,
    Value<double?>? snr,
    Value<int?>? rssi,
    Value<bool>? cut,
    Value<String?>? region,
    Value<String?>? packetHash,
    Value<Uint8List?>? rawPacket,
    Value<String?>? deliveryStatus,
    Value<int?>? deliveryAttempt,
    Value<int?>? deliveryMaxAttempts,
    Value<String?>? deliveryPath,
    Value<int?>? deliveryHashSize,
    Value<String?>? echoState,
    Value<bool>? autoResent,
  }) {
    return RadioMessagesCompanion(
      n: n ?? this.n,
      conversation: conversation ?? this.conversation,
      dedup: dedup ?? this.dedup,
      body: body ?? this.body,
      ts: ts ?? this.ts,
      senderTs: senderTs ?? this.senderTs,
      own: own ?? this.own,
      sender: sender ?? this.sender,
      txtType: txtType ?? this.txtType,
      hops: hops ?? this.hops,
      hashSize: hashSize ?? this.hashSize,
      snr: snr ?? this.snr,
      rssi: rssi ?? this.rssi,
      cut: cut ?? this.cut,
      region: region ?? this.region,
      packetHash: packetHash ?? this.packetHash,
      rawPacket: rawPacket ?? this.rawPacket,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      deliveryAttempt: deliveryAttempt ?? this.deliveryAttempt,
      deliveryMaxAttempts: deliveryMaxAttempts ?? this.deliveryMaxAttempts,
      deliveryPath: deliveryPath ?? this.deliveryPath,
      deliveryHashSize: deliveryHashSize ?? this.deliveryHashSize,
      echoState: echoState ?? this.echoState,
      autoResent: autoResent ?? this.autoResent,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (conversation.present) {
      map['conversation'] = Variable<String>(conversation.value);
    }
    if (dedup.present) {
      map['dedup'] = Variable<String>(dedup.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (ts.present) {
      map['ts'] = Variable<int>(ts.value);
    }
    if (senderTs.present) {
      map['sender_ts'] = Variable<int>(senderTs.value);
    }
    if (own.present) {
      map['own'] = Variable<bool>(own.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (txtType.present) {
      map['txt_type'] = Variable<int>(txtType.value);
    }
    if (hops.present) {
      map['hops'] = Variable<int>(hops.value);
    }
    if (hashSize.present) {
      map['hash_size'] = Variable<int>(hashSize.value);
    }
    if (snr.present) {
      map['snr'] = Variable<double>(snr.value);
    }
    if (rssi.present) {
      map['rssi'] = Variable<int>(rssi.value);
    }
    if (cut.present) {
      map['cut'] = Variable<bool>(cut.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (packetHash.present) {
      map['packet_hash'] = Variable<String>(packetHash.value);
    }
    if (rawPacket.present) {
      map['raw_packet'] = Variable<Uint8List>(rawPacket.value);
    }
    if (deliveryStatus.present) {
      map['delivery_status'] = Variable<String>(deliveryStatus.value);
    }
    if (deliveryAttempt.present) {
      map['delivery_attempt'] = Variable<int>(deliveryAttempt.value);
    }
    if (deliveryMaxAttempts.present) {
      map['delivery_max_attempts'] = Variable<int>(deliveryMaxAttempts.value);
    }
    if (deliveryPath.present) {
      map['delivery_path'] = Variable<String>(deliveryPath.value);
    }
    if (deliveryHashSize.present) {
      map['delivery_hash_size'] = Variable<int>(deliveryHashSize.value);
    }
    if (echoState.present) {
      map['echo_state'] = Variable<String>(echoState.value);
    }
    if (autoResent.present) {
      map['auto_resent'] = Variable<bool>(autoResent.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RadioMessagesCompanion(')
          ..write('n: $n, ')
          ..write('conversation: $conversation, ')
          ..write('dedup: $dedup, ')
          ..write('body: $body, ')
          ..write('ts: $ts, ')
          ..write('senderTs: $senderTs, ')
          ..write('own: $own, ')
          ..write('sender: $sender, ')
          ..write('txtType: $txtType, ')
          ..write('hops: $hops, ')
          ..write('hashSize: $hashSize, ')
          ..write('snr: $snr, ')
          ..write('rssi: $rssi, ')
          ..write('cut: $cut, ')
          ..write('region: $region, ')
          ..write('packetHash: $packetHash, ')
          ..write('rawPacket: $rawPacket, ')
          ..write('deliveryStatus: $deliveryStatus, ')
          ..write('deliveryAttempt: $deliveryAttempt, ')
          ..write('deliveryMaxAttempts: $deliveryMaxAttempts, ')
          ..write('deliveryPath: $deliveryPath, ')
          ..write('deliveryHashSize: $deliveryHashSize, ')
          ..write('echoState: $echoState, ')
          ..write('autoResent: $autoResent')
          ..write(')'))
        .toString();
  }
}

class $CopiesTable extends Copies with TableInfo<$CopiesTable, CopyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CopiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<int> message = GeneratedColumn<int>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (n) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashSizeMeta = const VerificationMeta(
    'hashSize',
  );
  @override
  late final GeneratedColumn<int> hashSize = GeneratedColumn<int>(
    'hash_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snrMeta = const VerificationMeta('snr');
  @override
  late final GeneratedColumn<double> snr = GeneratedColumn<double>(
    'snr',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rssiMeta = const VerificationMeta('rssi');
  @override
  late final GeneratedColumn<int> rssi = GeneratedColumn<int>(
    'rssi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heardAtMeta = const VerificationMeta(
    'heardAt',
  );
  @override
  late final GeneratedColumn<int> heardAt = GeneratedColumn<int>(
    'heard_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    message,
    path,
    hashSize,
    snr,
    rssi,
    heardAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'copies';
  @override
  VerificationContext validateIntegrity(
    Insertable<CopyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('hash_size')) {
      context.handle(
        _hashSizeMeta,
        hashSize.isAcceptableOrUnknown(data['hash_size']!, _hashSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_hashSizeMeta);
    }
    if (data.containsKey('snr')) {
      context.handle(
        _snrMeta,
        snr.isAcceptableOrUnknown(data['snr']!, _snrMeta),
      );
    }
    if (data.containsKey('rssi')) {
      context.handle(
        _rssiMeta,
        rssi.isAcceptableOrUnknown(data['rssi']!, _rssiMeta),
      );
    }
    if (data.containsKey('heard_at')) {
      context.handle(
        _heardAtMeta,
        heardAt.isAcceptableOrUnknown(data['heard_at']!, _heardAtMeta),
      );
    } else if (isInserting) {
      context.missing(_heardAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CopyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CopyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}message'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      hashSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hash_size'],
      )!,
      snr: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}snr'],
      ),
      rssi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rssi'],
      ),
      heardAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heard_at'],
      )!,
    );
  }

  @override
  $CopiesTable createAlias(String alias) {
    return $CopiesTable(attachedDatabase, alias);
  }
}

class CopyRow extends DataClass implements Insertable<CopyRow> {
  final int id;
  final int message;
  final String path;
  final int hashSize;
  final double? snr;
  final int? rssi;
  final int heardAt;
  const CopyRow({
    required this.id,
    required this.message,
    required this.path,
    required this.hashSize,
    this.snr,
    this.rssi,
    required this.heardAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['message'] = Variable<int>(message);
    map['path'] = Variable<String>(path);
    map['hash_size'] = Variable<int>(hashSize);
    if (!nullToAbsent || snr != null) {
      map['snr'] = Variable<double>(snr);
    }
    if (!nullToAbsent || rssi != null) {
      map['rssi'] = Variable<int>(rssi);
    }
    map['heard_at'] = Variable<int>(heardAt);
    return map;
  }

  CopiesCompanion toCompanion(bool nullToAbsent) {
    return CopiesCompanion(
      id: Value(id),
      message: Value(message),
      path: Value(path),
      hashSize: Value(hashSize),
      snr: snr == null && nullToAbsent ? const Value.absent() : Value(snr),
      rssi: rssi == null && nullToAbsent ? const Value.absent() : Value(rssi),
      heardAt: Value(heardAt),
    );
  }

  factory CopyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CopyRow(
      id: serializer.fromJson<int>(json['id']),
      message: serializer.fromJson<int>(json['message']),
      path: serializer.fromJson<String>(json['path']),
      hashSize: serializer.fromJson<int>(json['hashSize']),
      snr: serializer.fromJson<double?>(json['snr']),
      rssi: serializer.fromJson<int?>(json['rssi']),
      heardAt: serializer.fromJson<int>(json['heardAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'message': serializer.toJson<int>(message),
      'path': serializer.toJson<String>(path),
      'hashSize': serializer.toJson<int>(hashSize),
      'snr': serializer.toJson<double?>(snr),
      'rssi': serializer.toJson<int?>(rssi),
      'heardAt': serializer.toJson<int>(heardAt),
    };
  }

  CopyRow copyWith({
    int? id,
    int? message,
    String? path,
    int? hashSize,
    Value<double?> snr = const Value.absent(),
    Value<int?> rssi = const Value.absent(),
    int? heardAt,
  }) => CopyRow(
    id: id ?? this.id,
    message: message ?? this.message,
    path: path ?? this.path,
    hashSize: hashSize ?? this.hashSize,
    snr: snr.present ? snr.value : this.snr,
    rssi: rssi.present ? rssi.value : this.rssi,
    heardAt: heardAt ?? this.heardAt,
  );
  CopyRow copyWithCompanion(CopiesCompanion data) {
    return CopyRow(
      id: data.id.present ? data.id.value : this.id,
      message: data.message.present ? data.message.value : this.message,
      path: data.path.present ? data.path.value : this.path,
      hashSize: data.hashSize.present ? data.hashSize.value : this.hashSize,
      snr: data.snr.present ? data.snr.value : this.snr,
      rssi: data.rssi.present ? data.rssi.value : this.rssi,
      heardAt: data.heardAt.present ? data.heardAt.value : this.heardAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CopyRow(')
          ..write('id: $id, ')
          ..write('message: $message, ')
          ..write('path: $path, ')
          ..write('hashSize: $hashSize, ')
          ..write('snr: $snr, ')
          ..write('rssi: $rssi, ')
          ..write('heardAt: $heardAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, message, path, hashSize, snr, rssi, heardAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CopyRow &&
          other.id == this.id &&
          other.message == this.message &&
          other.path == this.path &&
          other.hashSize == this.hashSize &&
          other.snr == this.snr &&
          other.rssi == this.rssi &&
          other.heardAt == this.heardAt);
}

class CopiesCompanion extends UpdateCompanion<CopyRow> {
  final Value<int> id;
  final Value<int> message;
  final Value<String> path;
  final Value<int> hashSize;
  final Value<double?> snr;
  final Value<int?> rssi;
  final Value<int> heardAt;
  const CopiesCompanion({
    this.id = const Value.absent(),
    this.message = const Value.absent(),
    this.path = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.snr = const Value.absent(),
    this.rssi = const Value.absent(),
    this.heardAt = const Value.absent(),
  });
  CopiesCompanion.insert({
    this.id = const Value.absent(),
    required int message,
    required String path,
    required int hashSize,
    this.snr = const Value.absent(),
    this.rssi = const Value.absent(),
    required int heardAt,
  }) : message = Value(message),
       path = Value(path),
       hashSize = Value(hashSize),
       heardAt = Value(heardAt);
  static Insertable<CopyRow> custom({
    Expression<int>? id,
    Expression<int>? message,
    Expression<String>? path,
    Expression<int>? hashSize,
    Expression<double>? snr,
    Expression<int>? rssi,
    Expression<int>? heardAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (message != null) 'message': message,
      if (path != null) 'path': path,
      if (hashSize != null) 'hash_size': hashSize,
      if (snr != null) 'snr': snr,
      if (rssi != null) 'rssi': rssi,
      if (heardAt != null) 'heard_at': heardAt,
    });
  }

  CopiesCompanion copyWith({
    Value<int>? id,
    Value<int>? message,
    Value<String>? path,
    Value<int>? hashSize,
    Value<double?>? snr,
    Value<int?>? rssi,
    Value<int>? heardAt,
  }) {
    return CopiesCompanion(
      id: id ?? this.id,
      message: message ?? this.message,
      path: path ?? this.path,
      hashSize: hashSize ?? this.hashSize,
      snr: snr ?? this.snr,
      rssi: rssi ?? this.rssi,
      heardAt: heardAt ?? this.heardAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (message.present) {
      map['message'] = Variable<int>(message.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (hashSize.present) {
      map['hash_size'] = Variable<int>(hashSize.value);
    }
    if (snr.present) {
      map['snr'] = Variable<double>(snr.value);
    }
    if (rssi.present) {
      map['rssi'] = Variable<int>(rssi.value);
    }
    if (heardAt.present) {
      map['heard_at'] = Variable<int>(heardAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CopiesCompanion(')
          ..write('id: $id, ')
          ..write('message: $message, ')
          ..write('path: $path, ')
          ..write('hashSize: $hashSize, ')
          ..write('snr: $snr, ')
          ..write('rssi: $rssi, ')
          ..write('heardAt: $heardAt')
          ..write(')'))
        .toString();
  }
}

class $DeliveriesTable extends Deliveries
    with TableInfo<$DeliveriesTable, DeliveryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeliveriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<int> message = GeneratedColumn<int>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (n) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _attemptMeta = const VerificationMeta(
    'attempt',
  );
  @override
  late final GeneratedColumn<int> attempt = GeneratedColumn<int>(
    'attempt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<int> dueAt = GeneratedColumn<int>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _floodFromMeta = const VerificationMeta(
    'floodFrom',
  );
  @override
  late final GeneratedColumn<int> floodFrom = GeneratedColumn<int>(
    'flood_from',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<
    List<({int from, int hashSize, String path})>?,
    String
  >
  legs =
      GeneratedColumn<String>(
        'legs',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<({int from, int hashSize, String path})>?>(
        $DeliveriesTable.$converterlegsn,
      );
  @override
  List<GeneratedColumn> get $columns => [
    message,
    attempt,
    dueAt,
    floodFrom,
    legs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deliveries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeliveryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    }
    if (data.containsKey('attempt')) {
      context.handle(
        _attemptMeta,
        attempt.isAcceptableOrUnknown(data['attempt']!, _attemptMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('flood_from')) {
      context.handle(
        _floodFromMeta,
        floodFrom.isAcceptableOrUnknown(data['flood_from']!, _floodFromMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {message};
  @override
  DeliveryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeliveryRow(
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}message'],
      )!,
      attempt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_at'],
      )!,
      floodFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}flood_from'],
      ),
      legs: $DeliveriesTable.$converterlegsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}legs'],
        ),
      ),
    );
  }

  @override
  $DeliveriesTable createAlias(String alias) {
    return $DeliveriesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<({int from, int hashSize, String path})>, String>
  $converterlegs = const PathLegs();
  static TypeConverter<List<({int from, int hashSize, String path})>?, String?>
  $converterlegsn = NullAwareTypeConverter.wrap($converterlegs);
}

class DeliveryRow extends DataClass implements Insertable<DeliveryRow> {
  final int message;

  /// Attempts made so far, from 0.
  final int attempt;

  /// Unix milliseconds: when the next step is due if nothing came.
  final int dueAt;

  /// From this attempt on (from 0) the message floods: the contact's path is
  /// dropped before it. Null: never.
  final int? floodFrom;

  /// The saved paths to try and from which attempt on, as they were at the first
  /// send: [PathLeg]s as JSON. Null: none.
  final List<({int from, int hashSize, String path})>? legs;
  const DeliveryRow({
    required this.message,
    required this.attempt,
    required this.dueAt,
    this.floodFrom,
    this.legs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message'] = Variable<int>(message);
    map['attempt'] = Variable<int>(attempt);
    map['due_at'] = Variable<int>(dueAt);
    if (!nullToAbsent || floodFrom != null) {
      map['flood_from'] = Variable<int>(floodFrom);
    }
    if (!nullToAbsent || legs != null) {
      map['legs'] = Variable<String>(
        $DeliveriesTable.$converterlegsn.toSql(legs),
      );
    }
    return map;
  }

  DeliveriesCompanion toCompanion(bool nullToAbsent) {
    return DeliveriesCompanion(
      message: Value(message),
      attempt: Value(attempt),
      dueAt: Value(dueAt),
      floodFrom: floodFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(floodFrom),
      legs: legs == null && nullToAbsent ? const Value.absent() : Value(legs),
    );
  }

  factory DeliveryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeliveryRow(
      message: serializer.fromJson<int>(json['message']),
      attempt: serializer.fromJson<int>(json['attempt']),
      dueAt: serializer.fromJson<int>(json['dueAt']),
      floodFrom: serializer.fromJson<int?>(json['floodFrom']),
      legs: serializer.fromJson<List<({int from, int hashSize, String path})>?>(
        json['legs'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'message': serializer.toJson<int>(message),
      'attempt': serializer.toJson<int>(attempt),
      'dueAt': serializer.toJson<int>(dueAt),
      'floodFrom': serializer.toJson<int?>(floodFrom),
      'legs': serializer.toJson<List<({int from, int hashSize, String path})>?>(
        legs,
      ),
    };
  }

  DeliveryRow copyWith({
    int? message,
    int? attempt,
    int? dueAt,
    Value<int?> floodFrom = const Value.absent(),
    Value<List<({int from, int hashSize, String path})>?> legs =
        const Value.absent(),
  }) => DeliveryRow(
    message: message ?? this.message,
    attempt: attempt ?? this.attempt,
    dueAt: dueAt ?? this.dueAt,
    floodFrom: floodFrom.present ? floodFrom.value : this.floodFrom,
    legs: legs.present ? legs.value : this.legs,
  );
  DeliveryRow copyWithCompanion(DeliveriesCompanion data) {
    return DeliveryRow(
      message: data.message.present ? data.message.value : this.message,
      attempt: data.attempt.present ? data.attempt.value : this.attempt,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      floodFrom: data.floodFrom.present ? data.floodFrom.value : this.floodFrom,
      legs: data.legs.present ? data.legs.value : this.legs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryRow(')
          ..write('message: $message, ')
          ..write('attempt: $attempt, ')
          ..write('dueAt: $dueAt, ')
          ..write('floodFrom: $floodFrom, ')
          ..write('legs: $legs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(message, attempt, dueAt, floodFrom, legs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliveryRow &&
          other.message == this.message &&
          other.attempt == this.attempt &&
          other.dueAt == this.dueAt &&
          other.floodFrom == this.floodFrom &&
          other.legs == this.legs);
}

class DeliveriesCompanion extends UpdateCompanion<DeliveryRow> {
  final Value<int> message;
  final Value<int> attempt;
  final Value<int> dueAt;
  final Value<int?> floodFrom;
  final Value<List<({int from, int hashSize, String path})>?> legs;
  const DeliveriesCompanion({
    this.message = const Value.absent(),
    this.attempt = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.floodFrom = const Value.absent(),
    this.legs = const Value.absent(),
  });
  DeliveriesCompanion.insert({
    this.message = const Value.absent(),
    this.attempt = const Value.absent(),
    required int dueAt,
    this.floodFrom = const Value.absent(),
    this.legs = const Value.absent(),
  }) : dueAt = Value(dueAt);
  static Insertable<DeliveryRow> custom({
    Expression<int>? message,
    Expression<int>? attempt,
    Expression<int>? dueAt,
    Expression<int>? floodFrom,
    Expression<String>? legs,
  }) {
    return RawValuesInsertable({
      if (message != null) 'message': message,
      if (attempt != null) 'attempt': attempt,
      if (dueAt != null) 'due_at': dueAt,
      if (floodFrom != null) 'flood_from': floodFrom,
      if (legs != null) 'legs': legs,
    });
  }

  DeliveriesCompanion copyWith({
    Value<int>? message,
    Value<int>? attempt,
    Value<int>? dueAt,
    Value<int?>? floodFrom,
    Value<List<({int from, int hashSize, String path})>?>? legs,
  }) {
    return DeliveriesCompanion(
      message: message ?? this.message,
      attempt: attempt ?? this.attempt,
      dueAt: dueAt ?? this.dueAt,
      floodFrom: floodFrom ?? this.floodFrom,
      legs: legs ?? this.legs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (message.present) {
      map['message'] = Variable<int>(message.value);
    }
    if (attempt.present) {
      map['attempt'] = Variable<int>(attempt.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(dueAt.value);
    }
    if (floodFrom.present) {
      map['flood_from'] = Variable<int>(floodFrom.value);
    }
    if (legs.present) {
      map['legs'] = Variable<String>(
        $DeliveriesTable.$converterlegsn.toSql(legs.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeliveriesCompanion(')
          ..write('message: $message, ')
          ..write('attempt: $attempt, ')
          ..write('dueAt: $dueAt, ')
          ..write('floodFrom: $floodFrom, ')
          ..write('legs: $legs')
          ..write(')'))
        .toString();
  }
}

class $AcksTable extends Acks with TableInfo<$AcksTable, AckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AcksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<int> code = GeneratedColumn<int>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<int> message = GeneratedColumn<int>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES messages (n) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _attemptMeta = const VerificationMeta(
    'attempt',
  );
  @override
  late final GeneratedColumn<int> attempt = GeneratedColumn<int>(
    'attempt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<int> sentAt = GeneratedColumn<int>(
    'sent_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [code, message, attempt, sentAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'acks';
  @override
  VerificationContext validateIntegrity(
    Insertable<AckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('attempt')) {
      context.handle(
        _attemptMeta,
        attempt.isAcceptableOrUnknown(data['attempt']!, _attemptMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptMeta);
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_sentAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  AckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AckRow(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}code'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}message'],
      )!,
      attempt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt'],
      )!,
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sent_at'],
      )!,
    );
  }

  @override
  $AcksTable createAlias(String alias) {
    return $AcksTable(attachedDatabase, alias);
  }
}

class AckRow extends DataClass implements Insertable<AckRow> {
  final int code;
  final int message;
  final int attempt;

  /// Unix milliseconds.
  final int sentAt;
  const AckRow({
    required this.code,
    required this.message,
    required this.attempt,
    required this.sentAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<int>(code);
    map['message'] = Variable<int>(message);
    map['attempt'] = Variable<int>(attempt);
    map['sent_at'] = Variable<int>(sentAt);
    return map;
  }

  AcksCompanion toCompanion(bool nullToAbsent) {
    return AcksCompanion(
      code: Value(code),
      message: Value(message),
      attempt: Value(attempt),
      sentAt: Value(sentAt),
    );
  }

  factory AckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AckRow(
      code: serializer.fromJson<int>(json['code']),
      message: serializer.fromJson<int>(json['message']),
      attempt: serializer.fromJson<int>(json['attempt']),
      sentAt: serializer.fromJson<int>(json['sentAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<int>(code),
      'message': serializer.toJson<int>(message),
      'attempt': serializer.toJson<int>(attempt),
      'sentAt': serializer.toJson<int>(sentAt),
    };
  }

  AckRow copyWith({int? code, int? message, int? attempt, int? sentAt}) =>
      AckRow(
        code: code ?? this.code,
        message: message ?? this.message,
        attempt: attempt ?? this.attempt,
        sentAt: sentAt ?? this.sentAt,
      );
  AckRow copyWithCompanion(AcksCompanion data) {
    return AckRow(
      code: data.code.present ? data.code.value : this.code,
      message: data.message.present ? data.message.value : this.message,
      attempt: data.attempt.present ? data.attempt.value : this.attempt,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AckRow(')
          ..write('code: $code, ')
          ..write('message: $message, ')
          ..write('attempt: $attempt, ')
          ..write('sentAt: $sentAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, message, attempt, sentAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AckRow &&
          other.code == this.code &&
          other.message == this.message &&
          other.attempt == this.attempt &&
          other.sentAt == this.sentAt);
}

class AcksCompanion extends UpdateCompanion<AckRow> {
  final Value<int> code;
  final Value<int> message;
  final Value<int> attempt;
  final Value<int> sentAt;
  const AcksCompanion({
    this.code = const Value.absent(),
    this.message = const Value.absent(),
    this.attempt = const Value.absent(),
    this.sentAt = const Value.absent(),
  });
  AcksCompanion.insert({
    this.code = const Value.absent(),
    required int message,
    required int attempt,
    required int sentAt,
  }) : message = Value(message),
       attempt = Value(attempt),
       sentAt = Value(sentAt);
  static Insertable<AckRow> custom({
    Expression<int>? code,
    Expression<int>? message,
    Expression<int>? attempt,
    Expression<int>? sentAt,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (message != null) 'message': message,
      if (attempt != null) 'attempt': attempt,
      if (sentAt != null) 'sent_at': sentAt,
    });
  }

  AcksCompanion copyWith({
    Value<int>? code,
    Value<int>? message,
    Value<int>? attempt,
    Value<int>? sentAt,
  }) {
    return AcksCompanion(
      code: code ?? this.code,
      message: message ?? this.message,
      attempt: attempt ?? this.attempt,
      sentAt: sentAt ?? this.sentAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<int>(code.value);
    }
    if (message.present) {
      map['message'] = Variable<int>(message.value);
    }
    if (attempt.present) {
      map['attempt'] = Variable<int>(attempt.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<int>(sentAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AcksCompanion(')
          ..write('code: $code, ')
          ..write('message: $message, ')
          ..write('attempt: $attempt, ')
          ..write('sentAt: $sentAt')
          ..write(')'))
        .toString();
  }
}

class $RadioOutboxTable extends RadioOutbox
    with TableInfo<$RadioOutboxTable, RadioOutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RadioOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationMeta = const VerificationMeta(
    'conversation',
  );
  @override
  late final GeneratedColumn<String> conversation = GeneratedColumn<String>(
    'conversation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientId,
    conversation,
    body,
    createdAt,
    state,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<RadioOutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('conversation')) {
      context.handle(
        _conversationMeta,
        conversation.isAcceptableOrUnknown(
          data['conversation']!,
          _conversationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientId};
  @override
  RadioOutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RadioOutboxRow(
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      conversation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $RadioOutboxTable createAlias(String alias) {
    return $RadioOutboxTable(attachedDatabase, alias);
  }
}

class RadioOutboxRow extends DataClass implements Insertable<RadioOutboxRow> {
  final String clientId;
  final String conversation;
  final String body;

  /// Unix milliseconds the user sent it (or tried it again).
  final int createdAt;

  /// See [OutboxState].
  final String state;
  final String? error;
  const RadioOutboxRow({
    required this.clientId,
    required this.conversation,
    required this.body,
    required this.createdAt,
    required this.state,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_id'] = Variable<String>(clientId);
    map['conversation'] = Variable<String>(conversation);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<int>(createdAt);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  RadioOutboxCompanion toCompanion(bool nullToAbsent) {
    return RadioOutboxCompanion(
      clientId: Value(clientId),
      conversation: Value(conversation),
      body: Value(body),
      createdAt: Value(createdAt),
      state: Value(state),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory RadioOutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RadioOutboxRow(
      clientId: serializer.fromJson<String>(json['clientId']),
      conversation: serializer.fromJson<String>(json['conversation']),
      body: serializer.fromJson<String>(json['body']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      state: serializer.fromJson<String>(json['state']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientId': serializer.toJson<String>(clientId),
      'conversation': serializer.toJson<String>(conversation),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<int>(createdAt),
      'state': serializer.toJson<String>(state),
      'error': serializer.toJson<String?>(error),
    };
  }

  RadioOutboxRow copyWith({
    String? clientId,
    String? conversation,
    String? body,
    int? createdAt,
    String? state,
    Value<String?> error = const Value.absent(),
  }) => RadioOutboxRow(
    clientId: clientId ?? this.clientId,
    conversation: conversation ?? this.conversation,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    state: state ?? this.state,
    error: error.present ? error.value : this.error,
  );
  RadioOutboxRow copyWithCompanion(RadioOutboxCompanion data) {
    return RadioOutboxRow(
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      conversation: data.conversation.present
          ? data.conversation.value
          : this.conversation,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      state: data.state.present ? data.state.value : this.state,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RadioOutboxRow(')
          ..write('clientId: $clientId, ')
          ..write('conversation: $conversation, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(clientId, conversation, body, createdAt, state, error);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RadioOutboxRow &&
          other.clientId == this.clientId &&
          other.conversation == this.conversation &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.state == this.state &&
          other.error == this.error);
}

class RadioOutboxCompanion extends UpdateCompanion<RadioOutboxRow> {
  final Value<String> clientId;
  final Value<String> conversation;
  final Value<String> body;
  final Value<int> createdAt;
  final Value<String> state;
  final Value<String?> error;
  final Value<int> rowid;
  const RadioOutboxCompanion({
    this.clientId = const Value.absent(),
    this.conversation = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.state = const Value.absent(),
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RadioOutboxCompanion.insert({
    required String clientId,
    required String conversation,
    required String body,
    required int createdAt,
    required String state,
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       conversation = Value(conversation),
       body = Value(body),
       createdAt = Value(createdAt),
       state = Value(state);
  static Insertable<RadioOutboxRow> custom({
    Expression<String>? clientId,
    Expression<String>? conversation,
    Expression<String>? body,
    Expression<int>? createdAt,
    Expression<String>? state,
    Expression<String>? error,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientId != null) 'client_id': clientId,
      if (conversation != null) 'conversation': conversation,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (state != null) 'state': state,
      if (error != null) 'error': error,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RadioOutboxCompanion copyWith({
    Value<String>? clientId,
    Value<String>? conversation,
    Value<String>? body,
    Value<int>? createdAt,
    Value<String>? state,
    Value<String?>? error,
    Value<int>? rowid,
  }) {
    return RadioOutboxCompanion(
      clientId: clientId ?? this.clientId,
      conversation: conversation ?? this.conversation,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      state: state ?? this.state,
      error: error ?? this.error,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (conversation.present) {
      map['conversation'] = Variable<String>(conversation.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RadioOutboxCompanion(')
          ..write('clientId: $clientId, ')
          ..write('conversation: $conversation, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('error: $error, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadMarkersTable extends ReadMarkers
    with TableInfo<$ReadMarkersTable, ReadMarkerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadMarkersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _conversationMeta = const VerificationMeta(
    'conversation',
  );
  @override
  late final GeneratedColumn<String> conversation = GeneratedColumn<String>(
    'conversation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nMeta = const VerificationMeta('n');
  @override
  late final GeneratedColumn<int> n = GeneratedColumn<int>(
    'n',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tsMeta = const VerificationMeta('ts');
  @override
  late final GeneratedColumn<int> ts = GeneratedColumn<int>(
    'ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [conversation, n, ts];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'read_markers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadMarkerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('conversation')) {
      context.handle(
        _conversationMeta,
        conversation.isAcceptableOrUnknown(
          data['conversation']!,
          _conversationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('ts')) {
      context.handle(_tsMeta, ts.isAcceptableOrUnknown(data['ts']!, _tsMeta));
    } else if (isInserting) {
      context.missing(_tsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {conversation};
  @override
  ReadMarkerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadMarkerRow(
      conversation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      ts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ts'],
      )!,
    );
  }

  @override
  $ReadMarkersTable createAlias(String alias) {
    return $ReadMarkersTable(attachedDatabase, alias);
  }
}

class ReadMarkerRow extends DataClass implements Insertable<ReadMarkerRow> {
  final String conversation;

  /// Read up to this message number and time.
  final int n;
  final int ts;
  const ReadMarkerRow({
    required this.conversation,
    required this.n,
    required this.ts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['conversation'] = Variable<String>(conversation);
    map['n'] = Variable<int>(n);
    map['ts'] = Variable<int>(ts);
    return map;
  }

  ReadMarkersCompanion toCompanion(bool nullToAbsent) {
    return ReadMarkersCompanion(
      conversation: Value(conversation),
      n: Value(n),
      ts: Value(ts),
    );
  }

  factory ReadMarkerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadMarkerRow(
      conversation: serializer.fromJson<String>(json['conversation']),
      n: serializer.fromJson<int>(json['n']),
      ts: serializer.fromJson<int>(json['ts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'conversation': serializer.toJson<String>(conversation),
      'n': serializer.toJson<int>(n),
      'ts': serializer.toJson<int>(ts),
    };
  }

  ReadMarkerRow copyWith({String? conversation, int? n, int? ts}) =>
      ReadMarkerRow(
        conversation: conversation ?? this.conversation,
        n: n ?? this.n,
        ts: ts ?? this.ts,
      );
  ReadMarkerRow copyWithCompanion(ReadMarkersCompanion data) {
    return ReadMarkerRow(
      conversation: data.conversation.present
          ? data.conversation.value
          : this.conversation,
      n: data.n.present ? data.n.value : this.n,
      ts: data.ts.present ? data.ts.value : this.ts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadMarkerRow(')
          ..write('conversation: $conversation, ')
          ..write('n: $n, ')
          ..write('ts: $ts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(conversation, n, ts);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadMarkerRow &&
          other.conversation == this.conversation &&
          other.n == this.n &&
          other.ts == this.ts);
}

class ReadMarkersCompanion extends UpdateCompanion<ReadMarkerRow> {
  final Value<String> conversation;
  final Value<int> n;
  final Value<int> ts;
  final Value<int> rowid;
  const ReadMarkersCompanion({
    this.conversation = const Value.absent(),
    this.n = const Value.absent(),
    this.ts = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadMarkersCompanion.insert({
    required String conversation,
    required int n,
    required int ts,
    this.rowid = const Value.absent(),
  }) : conversation = Value(conversation),
       n = Value(n),
       ts = Value(ts);
  static Insertable<ReadMarkerRow> custom({
    Expression<String>? conversation,
    Expression<int>? n,
    Expression<int>? ts,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conversation != null) 'conversation': conversation,
      if (n != null) 'n': n,
      if (ts != null) 'ts': ts,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadMarkersCompanion copyWith({
    Value<String>? conversation,
    Value<int>? n,
    Value<int>? ts,
    Value<int>? rowid,
  }) {
    return ReadMarkersCompanion(
      conversation: conversation ?? this.conversation,
      n: n ?? this.n,
      ts: ts ?? this.ts,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (conversation.present) {
      map['conversation'] = Variable<String>(conversation.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (ts.present) {
      map['ts'] = Variable<int>(ts.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadMarkersCompanion(')
          ..write('conversation: $conversation, ')
          ..write('n: $n, ')
          ..write('ts: $ts, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RadioDraftsTable extends RadioDrafts
    with TableInfo<$RadioDraftsTable, RadioDraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RadioDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _conversationMeta = const VerificationMeta(
    'conversation',
  );
  @override
  late final GeneratedColumn<String> conversation = GeneratedColumn<String>(
    'conversation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [conversation, body, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<RadioDraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('conversation')) {
      context.handle(
        _conversationMeta,
        conversation.isAcceptableOrUnknown(
          data['conversation']!,
          _conversationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {conversation};
  @override
  RadioDraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RadioDraftRow(
      conversation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RadioDraftsTable createAlias(String alias) {
    return $RadioDraftsTable(attachedDatabase, alias);
  }
}

class RadioDraftRow extends DataClass implements Insertable<RadioDraftRow> {
  final String conversation;
  final String body;
  final int updatedAt;
  const RadioDraftRow({
    required this.conversation,
    required this.body,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['conversation'] = Variable<String>(conversation);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  RadioDraftsCompanion toCompanion(bool nullToAbsent) {
    return RadioDraftsCompanion(
      conversation: Value(conversation),
      body: Value(body),
      updatedAt: Value(updatedAt),
    );
  }

  factory RadioDraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RadioDraftRow(
      conversation: serializer.fromJson<String>(json['conversation']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'conversation': serializer.toJson<String>(conversation),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  RadioDraftRow copyWith({
    String? conversation,
    String? body,
    int? updatedAt,
  }) => RadioDraftRow(
    conversation: conversation ?? this.conversation,
    body: body ?? this.body,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RadioDraftRow copyWithCompanion(RadioDraftsCompanion data) {
    return RadioDraftRow(
      conversation: data.conversation.present
          ? data.conversation.value
          : this.conversation,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RadioDraftRow(')
          ..write('conversation: $conversation, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(conversation, body, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RadioDraftRow &&
          other.conversation == this.conversation &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt);
}

class RadioDraftsCompanion extends UpdateCompanion<RadioDraftRow> {
  final Value<String> conversation;
  final Value<String> body;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const RadioDraftsCompanion({
    this.conversation = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RadioDraftsCompanion.insert({
    required String conversation,
    required String body,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : conversation = Value(conversation),
       body = Value(body),
       updatedAt = Value(updatedAt);
  static Insertable<RadioDraftRow> custom({
    Expression<String>? conversation,
    Expression<String>? body,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conversation != null) 'conversation': conversation,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RadioDraftsCompanion copyWith({
    Value<String>? conversation,
    Value<String>? body,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return RadioDraftsCompanion(
      conversation: conversation ?? this.conversation,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (conversation.present) {
      map['conversation'] = Variable<String>(conversation.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RadioDraftsCompanion(')
          ..write('conversation: $conversation, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BlockedNamesTable extends BlockedNames
    with TableInfo<$BlockedNamesTable, BlockedNameRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BlockedNamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<int> since = GeneratedColumn<int>(
    'since',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, since];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'blocked_names';
  @override
  VerificationContext validateIntegrity(
    Insertable<BlockedNameRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('since')) {
      context.handle(
        _sinceMeta,
        since.isAcceptableOrUnknown(data['since']!, _sinceMeta),
      );
    } else if (isInserting) {
      context.missing(_sinceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  BlockedNameRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BlockedNameRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      since: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}since'],
      )!,
    );
  }

  @override
  $BlockedNamesTable createAlias(String alias) {
    return $BlockedNamesTable(attachedDatabase, alias);
  }
}

class BlockedNameRow extends DataClass implements Insertable<BlockedNameRow> {
  final String name;

  /// Unix seconds.
  final int since;
  const BlockedNameRow({required this.name, required this.since});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['since'] = Variable<int>(since);
    return map;
  }

  BlockedNamesCompanion toCompanion(bool nullToAbsent) {
    return BlockedNamesCompanion(name: Value(name), since: Value(since));
  }

  factory BlockedNameRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BlockedNameRow(
      name: serializer.fromJson<String>(json['name']),
      since: serializer.fromJson<int>(json['since']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'since': serializer.toJson<int>(since),
    };
  }

  BlockedNameRow copyWith({String? name, int? since}) =>
      BlockedNameRow(name: name ?? this.name, since: since ?? this.since);
  BlockedNameRow copyWithCompanion(BlockedNamesCompanion data) {
    return BlockedNameRow(
      name: data.name.present ? data.name.value : this.name,
      since: data.since.present ? data.since.value : this.since,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BlockedNameRow(')
          ..write('name: $name, ')
          ..write('since: $since')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, since);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BlockedNameRow &&
          other.name == this.name &&
          other.since == this.since);
}

class BlockedNamesCompanion extends UpdateCompanion<BlockedNameRow> {
  final Value<String> name;
  final Value<int> since;
  final Value<int> rowid;
  const BlockedNamesCompanion({
    this.name = const Value.absent(),
    this.since = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BlockedNamesCompanion.insert({
    required String name,
    required int since,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       since = Value(since);
  static Insertable<BlockedNameRow> custom({
    Expression<String>? name,
    Expression<int>? since,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (since != null) 'since': since,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BlockedNamesCompanion copyWith({
    Value<String>? name,
    Value<int>? since,
    Value<int>? rowid,
  }) {
    return BlockedNamesCompanion(
      name: name ?? this.name,
      since: since ?? this.since,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (since.present) {
      map['since'] = Variable<int>(since.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BlockedNamesCompanion(')
          ..write('name: $name, ')
          ..write('since: $since, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _publicKeyMeta = const VerificationMeta(
    'publicKey',
  );
  @override
  late final GeneratedColumn<String> publicKey = GeneratedColumn<String>(
    'public_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loginAtMeta = const VerificationMeta(
    'loginAt',
  );
  @override
  late final GeneratedColumn<int> loginAt = GeneratedColumn<int>(
    'login_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverTsMeta = const VerificationMeta(
    'serverTs',
  );
  @override
  late final GeneratedColumn<int> serverTs = GeneratedColumn<int>(
    'server_ts',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _floorTsMeta = const VerificationMeta(
    'floorTs',
  );
  @override
  late final GeneratedColumn<int> floorTs = GeneratedColumn<int>(
    'floor_ts',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heardAtMeta = const VerificationMeta(
    'heardAt',
  );
  @override
  late final GeneratedColumn<int> heardAt = GeneratedColumn<int>(
    'heard_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _staleMeta = const VerificationMeta('stale');
  @override
  late final GeneratedColumn<bool> stale = GeneratedColumn<bool>(
    'stale',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stale" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _autoLoginMeta = const VerificationMeta(
    'autoLogin',
  );
  @override
  late final GeneratedColumn<bool> autoLogin = GeneratedColumn<bool>(
    'auto_login',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_login" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    publicKey,
    role,
    loginAt,
    serverTs,
    floorTs,
    heardAt,
    stale,
    autoLogin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('public_key')) {
      context.handle(
        _publicKeyMeta,
        publicKey.isAcceptableOrUnknown(data['public_key']!, _publicKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_publicKeyMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('login_at')) {
      context.handle(
        _loginAtMeta,
        loginAt.isAcceptableOrUnknown(data['login_at']!, _loginAtMeta),
      );
    }
    if (data.containsKey('server_ts')) {
      context.handle(
        _serverTsMeta,
        serverTs.isAcceptableOrUnknown(data['server_ts']!, _serverTsMeta),
      );
    }
    if (data.containsKey('floor_ts')) {
      context.handle(
        _floorTsMeta,
        floorTs.isAcceptableOrUnknown(data['floor_ts']!, _floorTsMeta),
      );
    }
    if (data.containsKey('heard_at')) {
      context.handle(
        _heardAtMeta,
        heardAt.isAcceptableOrUnknown(data['heard_at']!, _heardAtMeta),
      );
    }
    if (data.containsKey('stale')) {
      context.handle(
        _staleMeta,
        stale.isAcceptableOrUnknown(data['stale']!, _staleMeta),
      );
    }
    if (data.containsKey('auto_login')) {
      context.handle(
        _autoLoginMeta,
        autoLogin.isAcceptableOrUnknown(data['auto_login']!, _autoLoginMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publicKey};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      publicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
      loginAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}login_at'],
      ),
      serverTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_ts'],
      ),
      floorTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}floor_ts'],
      ),
      heardAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}heard_at'],
      ),
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
      autoLogin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_login'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final String publicKey;

  /// See `NodeRole`. Null: not logged in.
  final String? role;

  /// Unix seconds of this phone.
  final int? loginAt;

  /// The node's clock at the login.
  final int? serverTs;

  /// The latest time the last login sent can carry, by the radio's clock: the
  /// node drops what carries an earlier one.
  final int? floorTs;

  /// This phone's clock when something last came from the node.
  final int? heardAt;

  /// A room may have stopped sending, or forgotten us: the radio was off since, or
  /// a post got no answer.
  final bool stale;

  /// The user lets the app log in again by itself.
  final bool autoLogin;
  const SessionRow({
    required this.publicKey,
    this.role,
    this.loginAt,
    this.serverTs,
    this.floorTs,
    this.heardAt,
    required this.stale,
    required this.autoLogin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['public_key'] = Variable<String>(publicKey);
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    if (!nullToAbsent || loginAt != null) {
      map['login_at'] = Variable<int>(loginAt);
    }
    if (!nullToAbsent || serverTs != null) {
      map['server_ts'] = Variable<int>(serverTs);
    }
    if (!nullToAbsent || floorTs != null) {
      map['floor_ts'] = Variable<int>(floorTs);
    }
    if (!nullToAbsent || heardAt != null) {
      map['heard_at'] = Variable<int>(heardAt);
    }
    map['stale'] = Variable<bool>(stale);
    map['auto_login'] = Variable<bool>(autoLogin);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      publicKey: Value(publicKey),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      loginAt: loginAt == null && nullToAbsent
          ? const Value.absent()
          : Value(loginAt),
      serverTs: serverTs == null && nullToAbsent
          ? const Value.absent()
          : Value(serverTs),
      floorTs: floorTs == null && nullToAbsent
          ? const Value.absent()
          : Value(floorTs),
      heardAt: heardAt == null && nullToAbsent
          ? const Value.absent()
          : Value(heardAt),
      stale: Value(stale),
      autoLogin: Value(autoLogin),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      publicKey: serializer.fromJson<String>(json['publicKey']),
      role: serializer.fromJson<String?>(json['role']),
      loginAt: serializer.fromJson<int?>(json['loginAt']),
      serverTs: serializer.fromJson<int?>(json['serverTs']),
      floorTs: serializer.fromJson<int?>(json['floorTs']),
      heardAt: serializer.fromJson<int?>(json['heardAt']),
      stale: serializer.fromJson<bool>(json['stale']),
      autoLogin: serializer.fromJson<bool>(json['autoLogin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publicKey': serializer.toJson<String>(publicKey),
      'role': serializer.toJson<String?>(role),
      'loginAt': serializer.toJson<int?>(loginAt),
      'serverTs': serializer.toJson<int?>(serverTs),
      'floorTs': serializer.toJson<int?>(floorTs),
      'heardAt': serializer.toJson<int?>(heardAt),
      'stale': serializer.toJson<bool>(stale),
      'autoLogin': serializer.toJson<bool>(autoLogin),
    };
  }

  SessionRow copyWith({
    String? publicKey,
    Value<String?> role = const Value.absent(),
    Value<int?> loginAt = const Value.absent(),
    Value<int?> serverTs = const Value.absent(),
    Value<int?> floorTs = const Value.absent(),
    Value<int?> heardAt = const Value.absent(),
    bool? stale,
    bool? autoLogin,
  }) => SessionRow(
    publicKey: publicKey ?? this.publicKey,
    role: role.present ? role.value : this.role,
    loginAt: loginAt.present ? loginAt.value : this.loginAt,
    serverTs: serverTs.present ? serverTs.value : this.serverTs,
    floorTs: floorTs.present ? floorTs.value : this.floorTs,
    heardAt: heardAt.present ? heardAt.value : this.heardAt,
    stale: stale ?? this.stale,
    autoLogin: autoLogin ?? this.autoLogin,
  );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      publicKey: data.publicKey.present ? data.publicKey.value : this.publicKey,
      role: data.role.present ? data.role.value : this.role,
      loginAt: data.loginAt.present ? data.loginAt.value : this.loginAt,
      serverTs: data.serverTs.present ? data.serverTs.value : this.serverTs,
      floorTs: data.floorTs.present ? data.floorTs.value : this.floorTs,
      heardAt: data.heardAt.present ? data.heardAt.value : this.heardAt,
      stale: data.stale.present ? data.stale.value : this.stale,
      autoLogin: data.autoLogin.present ? data.autoLogin.value : this.autoLogin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('publicKey: $publicKey, ')
          ..write('role: $role, ')
          ..write('loginAt: $loginAt, ')
          ..write('serverTs: $serverTs, ')
          ..write('floorTs: $floorTs, ')
          ..write('heardAt: $heardAt, ')
          ..write('stale: $stale, ')
          ..write('autoLogin: $autoLogin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    publicKey,
    role,
    loginAt,
    serverTs,
    floorTs,
    heardAt,
    stale,
    autoLogin,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.publicKey == this.publicKey &&
          other.role == this.role &&
          other.loginAt == this.loginAt &&
          other.serverTs == this.serverTs &&
          other.floorTs == this.floorTs &&
          other.heardAt == this.heardAt &&
          other.stale == this.stale &&
          other.autoLogin == this.autoLogin);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<String> publicKey;
  final Value<String?> role;
  final Value<int?> loginAt;
  final Value<int?> serverTs;
  final Value<int?> floorTs;
  final Value<int?> heardAt;
  final Value<bool> stale;
  final Value<bool> autoLogin;
  final Value<int> rowid;
  const SessionsCompanion({
    this.publicKey = const Value.absent(),
    this.role = const Value.absent(),
    this.loginAt = const Value.absent(),
    this.serverTs = const Value.absent(),
    this.floorTs = const Value.absent(),
    this.heardAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.autoLogin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionsCompanion.insert({
    required String publicKey,
    this.role = const Value.absent(),
    this.loginAt = const Value.absent(),
    this.serverTs = const Value.absent(),
    this.floorTs = const Value.absent(),
    this.heardAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.autoLogin = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : publicKey = Value(publicKey);
  static Insertable<SessionRow> custom({
    Expression<String>? publicKey,
    Expression<String>? role,
    Expression<int>? loginAt,
    Expression<int>? serverTs,
    Expression<int>? floorTs,
    Expression<int>? heardAt,
    Expression<bool>? stale,
    Expression<bool>? autoLogin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publicKey != null) 'public_key': publicKey,
      if (role != null) 'role': role,
      if (loginAt != null) 'login_at': loginAt,
      if (serverTs != null) 'server_ts': serverTs,
      if (floorTs != null) 'floor_ts': floorTs,
      if (heardAt != null) 'heard_at': heardAt,
      if (stale != null) 'stale': stale,
      if (autoLogin != null) 'auto_login': autoLogin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionsCompanion copyWith({
    Value<String>? publicKey,
    Value<String?>? role,
    Value<int?>? loginAt,
    Value<int?>? serverTs,
    Value<int?>? floorTs,
    Value<int?>? heardAt,
    Value<bool>? stale,
    Value<bool>? autoLogin,
    Value<int>? rowid,
  }) {
    return SessionsCompanion(
      publicKey: publicKey ?? this.publicKey,
      role: role ?? this.role,
      loginAt: loginAt ?? this.loginAt,
      serverTs: serverTs ?? this.serverTs,
      floorTs: floorTs ?? this.floorTs,
      heardAt: heardAt ?? this.heardAt,
      stale: stale ?? this.stale,
      autoLogin: autoLogin ?? this.autoLogin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publicKey.present) {
      map['public_key'] = Variable<String>(publicKey.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (loginAt.present) {
      map['login_at'] = Variable<int>(loginAt.value);
    }
    if (serverTs.present) {
      map['server_ts'] = Variable<int>(serverTs.value);
    }
    if (floorTs.present) {
      map['floor_ts'] = Variable<int>(floorTs.value);
    }
    if (heardAt.present) {
      map['heard_at'] = Variable<int>(heardAt.value);
    }
    if (stale.present) {
      map['stale'] = Variable<bool>(stale.value);
    }
    if (autoLogin.present) {
      map['auto_login'] = Variable<bool>(autoLogin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('publicKey: $publicKey, ')
          ..write('role: $role, ')
          ..write('loginAt: $loginAt, ')
          ..write('serverTs: $serverTs, ')
          ..write('floorTs: $floorTs, ')
          ..write('heardAt: $heardAt, ')
          ..write('stale: $stale, ')
          ..write('autoLogin: $autoLogin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$RadioDb extends GeneratedDatabase {
  _$RadioDb(QueryExecutor e) : super(e);
  $RadioDbManager get managers => $RadioDbManager(this);
  late final $MetaTable meta = $MetaTable(this);
  late final $ChannelsTable channels = $ChannelsTable(this);
  late final $RadioContactsTable radioContacts = $RadioContactsTable(this);
  late final $SavedPathsTable savedPaths = $SavedPathsTable(this);
  late final $RegionsTable regions = $RegionsTable(this);
  late final $RadioMessagesTable radioMessages = $RadioMessagesTable(this);
  late final $CopiesTable copies = $CopiesTable(this);
  late final $DeliveriesTable deliveries = $DeliveriesTable(this);
  late final $AcksTable acks = $AcksTable(this);
  late final $RadioOutboxTable radioOutbox = $RadioOutboxTable(this);
  late final $ReadMarkersTable readMarkers = $ReadMarkersTable(this);
  late final $RadioDraftsTable radioDrafts = $RadioDraftsTable(this);
  late final $BlockedNamesTable blockedNames = $BlockedNamesTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final Index savedPathsRoute = Index(
    'saved_paths_route',
    'CREATE UNIQUE INDEX saved_paths_route ON saved_paths (public_key, path, hash_size)',
  );
  late final Index messagesByTime = Index(
    'messages_by_time',
    'CREATE INDEX messages_by_time ON messages (conversation, ts, n)',
  );
  late final Index messagesByN = Index(
    'messages_by_n',
    'CREATE INDEX messages_by_n ON messages (conversation, n)',
  );
  late final Index messagesTs = Index(
    'messages_ts',
    'CREATE INDEX messages_ts ON messages (ts)',
  );
  late final Index messagesByHash = Index(
    'messages_by_hash',
    'CREATE INDEX messages_by_hash ON messages (packet_hash)',
  );
  late final Index copiesByMessage = Index(
    'copies_by_message',
    'CREATE INDEX copies_by_message ON copies (message)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    meta,
    channels,
    radioContacts,
    savedPaths,
    regions,
    radioMessages,
    copies,
    deliveries,
    acks,
    radioOutbox,
    readMarkers,
    radioDrafts,
    blockedNames,
    sessions,
    savedPathsRoute,
    messagesByTime,
    messagesByN,
    messagesTs,
    messagesByHash,
    copiesByMessage,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'messages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('copies', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'messages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deliveries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'messages',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('acks', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MetaTableCreateCompanionBuilder = MetaCompanion Function({
  required String key,
  Value<String?> value,
  Value<int> rowid,
});
typedef $$MetaTableUpdateCompanionBuilder = MetaCompanion Function({
  Value<String> key,
  Value<String?> value,
  Value<int> rowid,
});

class $$MetaTableFilterComposer extends Composer<_$RadioDb, $MetaTable> {
  $$MetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetaTableOrderingComposer extends Composer<_$RadioDb, $MetaTable> {
  $$MetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetaTableAnnotationComposer extends Composer<_$RadioDb, $MetaTable> {
  $$MetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$MetaTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $MetaTable,
          MetaData,
          $$MetaTableFilterComposer,
          $$MetaTableOrderingComposer,
          $$MetaTableAnnotationComposer,
          $$MetaTableCreateCompanionBuilder,
          $$MetaTableUpdateCompanionBuilder,
          (MetaData, BaseReferences<_$RadioDb, $MetaTable, MetaData>),
          MetaData,
          PrefetchHooks Function()
        > {
  $$MetaTableTableManager(_$RadioDb db, $MetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String?> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            Value<String?> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetaTable, MetaData>(table),
                  BaseReferences<_$RadioDb, $MetaTable, MetaData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetaTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $MetaTable,
      MetaData,
      $$MetaTableFilterComposer,
      $$MetaTableOrderingComposer,
      $$MetaTableAnnotationComposer,
      $$MetaTableCreateCompanionBuilder,
      $$MetaTableUpdateCompanionBuilder,
      (MetaData, BaseReferences<_$RadioDb, $MetaTable, MetaData>),
      MetaData,
      PrefetchHooks Function()
    >;
typedef $$ChannelsTableCreateCompanionBuilder = ChannelsCompanion Function({
  required String channelId,
  required String name,
  Value<int?> slot,
  Value<bool> muted,
  Value<bool> favourite,
  Value<String?> notifyProfile,
  Value<String?> region,
  Value<int> rowid,
});
typedef $$ChannelsTableUpdateCompanionBuilder = ChannelsCompanion Function({
  Value<String> channelId,
  Value<String> name,
  Value<int?> slot,
  Value<bool> muted,
  Value<bool> favourite,
  Value<String?> notifyProfile,
  Value<String?> region,
  Value<int> rowid,
});

class $$ChannelsTableFilterComposer
    extends Composer<_$RadioDb, $ChannelsTable> {
  $$ChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favourite => $composableBuilder(
    column: $table.favourite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notifyProfile => $composableBuilder(
    column: $table.notifyProfile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChannelsTableOrderingComposer
    extends Composer<_$RadioDb, $ChannelsTable> {
  $$ChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get channelId => $composableBuilder(
    column: $table.channelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favourite => $composableBuilder(
    column: $table.favourite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notifyProfile => $composableBuilder(
    column: $table.notifyProfile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChannelsTableAnnotationComposer
    extends Composer<_$RadioDb, $ChannelsTable> {
  $$ChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<bool> get muted =>
      $composableBuilder(column: $table.muted, builder: (column) => column);

  GeneratedColumn<bool> get favourite =>
      $composableBuilder(column: $table.favourite, builder: (column) => column);

  GeneratedColumn<String> get notifyProfile => $composableBuilder(
    column: $table.notifyProfile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);
}

class $$ChannelsTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $ChannelsTable,
          ChannelRow,
          $$ChannelsTableFilterComposer,
          $$ChannelsTableOrderingComposer,
          $$ChannelsTableAnnotationComposer,
          $$ChannelsTableCreateCompanionBuilder,
          $$ChannelsTableUpdateCompanionBuilder,
          (ChannelRow, BaseReferences<_$RadioDb, $ChannelsTable, ChannelRow>),
          ChannelRow,
          PrefetchHooks Function()
        > {
  $$ChannelsTableTableManager(_$RadioDb db, $ChannelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> channelId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> slot = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<bool> favourite = const Value.absent(),
                Value<String?> notifyProfile = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChannelsCompanion(
                channelId: channelId,
                name: name,
                slot: slot,
                muted: muted,
                favourite: favourite,
                notifyProfile: notifyProfile,
                region: region,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String channelId,
                required String name,
                Value<int?> slot = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<bool> favourite = const Value.absent(),
                Value<String?> notifyProfile = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChannelsCompanion.insert(
                channelId: channelId,
                name: name,
                slot: slot,
                muted: muted,
                favourite: favourite,
                notifyProfile: notifyProfile,
                region: region,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChannelsTable, ChannelRow>(table),
                  BaseReferences<_$RadioDb, $ChannelsTable, ChannelRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChannelsTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $ChannelsTable,
      ChannelRow,
      $$ChannelsTableFilterComposer,
      $$ChannelsTableOrderingComposer,
      $$ChannelsTableAnnotationComposer,
      $$ChannelsTableCreateCompanionBuilder,
      $$ChannelsTableUpdateCompanionBuilder,
      (ChannelRow, BaseReferences<_$RadioDb, $ChannelsTable, ChannelRow>),
      ChannelRow,
      PrefetchHooks Function()
    >;
typedef $$RadioContactsTableCreateCompanionBuilder =
    RadioContactsCompanion Function({
      required String publicKey,
      required String name,
      required int type,
      Value<int> flags,
      Value<int?> lastAdvert,
      Value<int?> lastSeen,
      Value<int?> firstSeen,
      Value<double?> lat,
      Value<double?> lon,
      Value<String?> path,
      Value<int?> hops,
      Value<int?> hashSize,
      Value<bool> onDevice,
      Value<bool> blocked,
      Value<bool> ignored,
      Value<bool> isProtected,
      Value<bool> noAutoFlood,
      Value<int?> lastMod,
      Value<int?> editedMod,
      Value<bool> pending,
      Value<bool> muted,
      Value<bool> pathTried,
      Value<int> rowid,
    });
typedef $$RadioContactsTableUpdateCompanionBuilder =
    RadioContactsCompanion Function({
      Value<String> publicKey,
      Value<String> name,
      Value<int> type,
      Value<int> flags,
      Value<int?> lastAdvert,
      Value<int?> lastSeen,
      Value<int?> firstSeen,
      Value<double?> lat,
      Value<double?> lon,
      Value<String?> path,
      Value<int?> hops,
      Value<int?> hashSize,
      Value<bool> onDevice,
      Value<bool> blocked,
      Value<bool> ignored,
      Value<bool> isProtected,
      Value<bool> noAutoFlood,
      Value<int?> lastMod,
      Value<int?> editedMod,
      Value<bool> pending,
      Value<bool> muted,
      Value<bool> pathTried,
      Value<int> rowid,
    });

class $$RadioContactsTableFilterComposer
    extends Composer<_$RadioDb, $RadioContactsTable> {
  $$RadioContactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get flags => $composableBuilder(
    column: $table.flags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastAdvert => $composableBuilder(
    column: $table.lastAdvert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hops => $composableBuilder(
    column: $table.hops,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onDevice => $composableBuilder(
    column: $table.onDevice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blocked => $composableBuilder(
    column: $table.blocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ignored => $composableBuilder(
    column: $table.ignored,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get noAutoFlood => $composableBuilder(
    column: $table.noAutoFlood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastMod => $composableBuilder(
    column: $table.lastMod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get editedMod => $composableBuilder(
    column: $table.editedMod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pathTried => $composableBuilder(
    column: $table.pathTried,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RadioContactsTableOrderingComposer
    extends Composer<_$RadioDb, $RadioContactsTable> {
  $$RadioContactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get flags => $composableBuilder(
    column: $table.flags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAdvert => $composableBuilder(
    column: $table.lastAdvert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lon => $composableBuilder(
    column: $table.lon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hops => $composableBuilder(
    column: $table.hops,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onDevice => $composableBuilder(
    column: $table.onDevice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blocked => $composableBuilder(
    column: $table.blocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ignored => $composableBuilder(
    column: $table.ignored,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get noAutoFlood => $composableBuilder(
    column: $table.noAutoFlood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastMod => $composableBuilder(
    column: $table.lastMod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get editedMod => $composableBuilder(
    column: $table.editedMod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pending => $composableBuilder(
    column: $table.pending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pathTried => $composableBuilder(
    column: $table.pathTried,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RadioContactsTableAnnotationComposer
    extends Composer<_$RadioDb, $RadioContactsTable> {
  $$RadioContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publicKey =>
      $composableBuilder(column: $table.publicKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get flags =>
      $composableBuilder(column: $table.flags, builder: (column) => column);

  GeneratedColumn<int> get lastAdvert => $composableBuilder(
    column: $table.lastAdvert,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<int> get firstSeen =>
      $composableBuilder(column: $table.firstSeen, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get hops =>
      $composableBuilder(column: $table.hops, builder: (column) => column);

  GeneratedColumn<int> get hashSize =>
      $composableBuilder(column: $table.hashSize, builder: (column) => column);

  GeneratedColumn<bool> get onDevice =>
      $composableBuilder(column: $table.onDevice, builder: (column) => column);

  GeneratedColumn<bool> get blocked =>
      $composableBuilder(column: $table.blocked, builder: (column) => column);

  GeneratedColumn<bool> get ignored =>
      $composableBuilder(column: $table.ignored, builder: (column) => column);

  GeneratedColumn<bool> get isProtected => $composableBuilder(
    column: $table.isProtected,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get noAutoFlood => $composableBuilder(
    column: $table.noAutoFlood,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastMod =>
      $composableBuilder(column: $table.lastMod, builder: (column) => column);

  GeneratedColumn<int> get editedMod =>
      $composableBuilder(column: $table.editedMod, builder: (column) => column);

  GeneratedColumn<bool> get pending =>
      $composableBuilder(column: $table.pending, builder: (column) => column);

  GeneratedColumn<bool> get muted =>
      $composableBuilder(column: $table.muted, builder: (column) => column);

  GeneratedColumn<bool> get pathTried =>
      $composableBuilder(column: $table.pathTried, builder: (column) => column);
}

class $$RadioContactsTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $RadioContactsTable,
          RadioContactRow,
          $$RadioContactsTableFilterComposer,
          $$RadioContactsTableOrderingComposer,
          $$RadioContactsTableAnnotationComposer,
          $$RadioContactsTableCreateCompanionBuilder,
          $$RadioContactsTableUpdateCompanionBuilder,
          (
            RadioContactRow,
            BaseReferences<_$RadioDb, $RadioContactsTable, RadioContactRow>,
          ),
          RadioContactRow,
          PrefetchHooks Function()
        > {
  $$RadioContactsTableTableManager(_$RadioDb db, $RadioContactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RadioContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RadioContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RadioContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> publicKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> flags = const Value.absent(),
                Value<int?> lastAdvert = const Value.absent(),
                Value<int?> lastSeen = const Value.absent(),
                Value<int?> firstSeen = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<int?> hops = const Value.absent(),
                Value<int?> hashSize = const Value.absent(),
                Value<bool> onDevice = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<bool> ignored = const Value.absent(),
                Value<bool> isProtected = const Value.absent(),
                Value<bool> noAutoFlood = const Value.absent(),
                Value<int?> lastMod = const Value.absent(),
                Value<int?> editedMod = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<bool> pathTried = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RadioContactsCompanion(
                publicKey: publicKey,
                name: name,
                type: type,
                flags: flags,
                lastAdvert: lastAdvert,
                lastSeen: lastSeen,
                firstSeen: firstSeen,
                lat: lat,
                lon: lon,
                path: path,
                hops: hops,
                hashSize: hashSize,
                onDevice: onDevice,
                blocked: blocked,
                ignored: ignored,
                isProtected: isProtected,
                noAutoFlood: noAutoFlood,
                lastMod: lastMod,
                editedMod: editedMod,
                pending: pending,
                muted: muted,
                pathTried: pathTried,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String publicKey,
                required String name,
                required int type,
                Value<int> flags = const Value.absent(),
                Value<int?> lastAdvert = const Value.absent(),
                Value<int?> lastSeen = const Value.absent(),
                Value<int?> firstSeen = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<int?> hops = const Value.absent(),
                Value<int?> hashSize = const Value.absent(),
                Value<bool> onDevice = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<bool> ignored = const Value.absent(),
                Value<bool> isProtected = const Value.absent(),
                Value<bool> noAutoFlood = const Value.absent(),
                Value<int?> lastMod = const Value.absent(),
                Value<int?> editedMod = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<bool> pathTried = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RadioContactsCompanion.insert(
                publicKey: publicKey,
                name: name,
                type: type,
                flags: flags,
                lastAdvert: lastAdvert,
                lastSeen: lastSeen,
                firstSeen: firstSeen,
                lat: lat,
                lon: lon,
                path: path,
                hops: hops,
                hashSize: hashSize,
                onDevice: onDevice,
                blocked: blocked,
                ignored: ignored,
                isProtected: isProtected,
                noAutoFlood: noAutoFlood,
                lastMod: lastMod,
                editedMod: editedMod,
                pending: pending,
                muted: muted,
                pathTried: pathTried,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RadioContactsTable, RadioContactRow>(table),
                  BaseReferences<
                    _$RadioDb,
                    $RadioContactsTable,
                    RadioContactRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RadioContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $RadioContactsTable,
      RadioContactRow,
      $$RadioContactsTableFilterComposer,
      $$RadioContactsTableOrderingComposer,
      $$RadioContactsTableAnnotationComposer,
      $$RadioContactsTableCreateCompanionBuilder,
      $$RadioContactsTableUpdateCompanionBuilder,
      (
        RadioContactRow,
        BaseReferences<_$RadioDb, $RadioContactsTable, RadioContactRow>,
      ),
      RadioContactRow,
      PrefetchHooks Function()
    >;
typedef $$SavedPathsTableCreateCompanionBuilder = SavedPathsCompanion Function({
  Value<int> id,
  required String publicKey,
  required String path,
  required int hashSize,
  Value<String> label,
  Value<bool> isPrimary,
  Value<int> sort,
});
typedef $$SavedPathsTableUpdateCompanionBuilder = SavedPathsCompanion Function({
  Value<int> id,
  Value<String> publicKey,
  Value<String> path,
  Value<int> hashSize,
  Value<String> label,
  Value<bool> isPrimary,
  Value<int> sort,
});

class $$SavedPathsTableFilterComposer
    extends Composer<_$RadioDb, $SavedPathsTable> {
  $$SavedPathsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedPathsTableOrderingComposer
    extends Composer<_$RadioDb, $SavedPathsTable> {
  $$SavedPathsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedPathsTableAnnotationComposer
    extends Composer<_$RadioDb, $SavedPathsTable> {
  $$SavedPathsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get publicKey =>
      $composableBuilder(column: $table.publicKey, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get hashSize =>
      $composableBuilder(column: $table.hashSize, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);
}

class $$SavedPathsTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $SavedPathsTable,
          SavedPathRow,
          $$SavedPathsTableFilterComposer,
          $$SavedPathsTableOrderingComposer,
          $$SavedPathsTableAnnotationComposer,
          $$SavedPathsTableCreateCompanionBuilder,
          $$SavedPathsTableUpdateCompanionBuilder,
          (
            SavedPathRow,
            BaseReferences<_$RadioDb, $SavedPathsTable, SavedPathRow>,
          ),
          SavedPathRow,
          PrefetchHooks Function()
        > {
  $$SavedPathsTableTableManager(_$RadioDb db, $SavedPathsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedPathsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedPathsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedPathsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> publicKey = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> hashSize = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> sort = const Value.absent(),
              }) => SavedPathsCompanion(
                id: id,
                publicKey: publicKey,
                path: path,
                hashSize: hashSize,
                label: label,
                isPrimary: isPrimary,
                sort: sort,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String publicKey,
                required String path,
                required int hashSize,
                Value<String> label = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> sort = const Value.absent(),
              }) => SavedPathsCompanion.insert(
                id: id,
                publicKey: publicKey,
                path: path,
                hashSize: hashSize,
                label: label,
                isPrimary: isPrimary,
                sort: sort,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedPathsTable, SavedPathRow>(table),
                  BaseReferences<_$RadioDb, $SavedPathsTable, SavedPathRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedPathsTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $SavedPathsTable,
      SavedPathRow,
      $$SavedPathsTableFilterComposer,
      $$SavedPathsTableOrderingComposer,
      $$SavedPathsTableAnnotationComposer,
      $$SavedPathsTableCreateCompanionBuilder,
      $$SavedPathsTableUpdateCompanionBuilder,
      (SavedPathRow, BaseReferences<_$RadioDb, $SavedPathsTable, SavedPathRow>),
      SavedPathRow,
      PrefetchHooks Function()
    >;
typedef $$RegionsTableCreateCompanionBuilder = RegionsCompanion Function({
  Value<int> id,
  required String name,
  Value<bool> isDefault,
});
typedef $$RegionsTableUpdateCompanionBuilder = RegionsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<bool> isDefault,
});

class $$RegionsTableFilterComposer extends Composer<_$RadioDb, $RegionsTable> {
  $$RegionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RegionsTableOrderingComposer
    extends Composer<_$RadioDb, $RegionsTable> {
  $$RegionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RegionsTableAnnotationComposer
    extends Composer<_$RadioDb, $RegionsTable> {
  $$RegionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);
}

class $$RegionsTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $RegionsTable,
          RegionRow,
          $$RegionsTableFilterComposer,
          $$RegionsTableOrderingComposer,
          $$RegionsTableAnnotationComposer,
          $$RegionsTableCreateCompanionBuilder,
          $$RegionsTableUpdateCompanionBuilder,
          (RegionRow, BaseReferences<_$RadioDb, $RegionsTable, RegionRow>),
          RegionRow,
          PrefetchHooks Function()
        > {
  $$RegionsTableTableManager(_$RadioDb db, $RegionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<bool> isDefault = const Value.absent(),
          }) => RegionsCompanion(id: id, name: name, isDefault: isDefault),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> isDefault = const Value.absent(),
              }) => RegionsCompanion.insert(
                id: id,
                name: name,
                isDefault: isDefault,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RegionsTable, RegionRow>(table),
                  BaseReferences<_$RadioDb, $RegionsTable, RegionRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RegionsTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $RegionsTable,
      RegionRow,
      $$RegionsTableFilterComposer,
      $$RegionsTableOrderingComposer,
      $$RegionsTableAnnotationComposer,
      $$RegionsTableCreateCompanionBuilder,
      $$RegionsTableUpdateCompanionBuilder,
      (RegionRow, BaseReferences<_$RadioDb, $RegionsTable, RegionRow>),
      RegionRow,
      PrefetchHooks Function()
    >;
typedef $$RadioMessagesTableCreateCompanionBuilder =
    RadioMessagesCompanion Function({
      Value<int> n,
      required String conversation,
      required String dedup,
      required String body,
      required int ts,
      required int senderTs,
      Value<bool> own,
      Value<String?> sender,
      Value<int> txtType,
      Value<int?> hops,
      Value<int?> hashSize,
      Value<double?> snr,
      Value<int?> rssi,
      Value<bool> cut,
      Value<String?> region,
      Value<String?> packetHash,
      Value<Uint8List?> rawPacket,
      Value<String?> deliveryStatus,
      Value<int?> deliveryAttempt,
      Value<int?> deliveryMaxAttempts,
      Value<String?> deliveryPath,
      Value<int?> deliveryHashSize,
      Value<String?> echoState,
      Value<bool> autoResent,
    });
typedef $$RadioMessagesTableUpdateCompanionBuilder =
    RadioMessagesCompanion Function({
      Value<int> n,
      Value<String> conversation,
      Value<String> dedup,
      Value<String> body,
      Value<int> ts,
      Value<int> senderTs,
      Value<bool> own,
      Value<String?> sender,
      Value<int> txtType,
      Value<int?> hops,
      Value<int?> hashSize,
      Value<double?> snr,
      Value<int?> rssi,
      Value<bool> cut,
      Value<String?> region,
      Value<String?> packetHash,
      Value<Uint8List?> rawPacket,
      Value<String?> deliveryStatus,
      Value<int?> deliveryAttempt,
      Value<int?> deliveryMaxAttempts,
      Value<String?> deliveryPath,
      Value<int?> deliveryHashSize,
      Value<String?> echoState,
      Value<bool> autoResent,
    });

final class $$RadioMessagesTableReferences
    extends BaseReferences<_$RadioDb, $RadioMessagesTable, RadioMessageRow> {
  $$RadioMessagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CopiesTable, List<CopyRow>> _copiesRefsTable(
    _$RadioDb db,
  ) => MultiTypedResultKey.fromTable(
    db.copies,
    aliasName: 'messages__n__copies__message',
  );

  $$CopiesTableProcessedTableManager get copiesRefs {
    final manager = $$CopiesTableTableManager(
      $_db,
      $_db.copies,
    ).filter((f) => f.message.n.sqlEquals($_itemColumn<int>('n')!));

    final cache = $_typedResult.readTableOrNull(_copiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DeliveriesTable, List<DeliveryRow>>
  _deliveriesRefsTable(_$RadioDb db) => MultiTypedResultKey.fromTable(
    db.deliveries,
    aliasName: 'messages__n__deliveries__message',
  );

  $$DeliveriesTableProcessedTableManager get deliveriesRefs {
    final manager = $$DeliveriesTableTableManager(
      $_db,
      $_db.deliveries,
    ).filter((f) => f.message.n.sqlEquals($_itemColumn<int>('n')!));

    final cache = $_typedResult.readTableOrNull(_deliveriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AcksTable, List<AckRow>> _acksRefsTable(
    _$RadioDb db,
  ) => MultiTypedResultKey.fromTable(
    db.acks,
    aliasName: 'messages__n__acks__message',
  );

  $$AcksTableProcessedTableManager get acksRefs {
    final manager = $$AcksTableTableManager(
      $_db,
      $_db.acks,
    ).filter((f) => f.message.n.sqlEquals($_itemColumn<int>('n')!));

    final cache = $_typedResult.readTableOrNull(_acksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RadioMessagesTableFilterComposer
    extends Composer<_$RadioDb, $RadioMessagesTable> {
  $$RadioMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedup => $composableBuilder(
    column: $table.dedup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get senderTs => $composableBuilder(
    column: $table.senderTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get own => $composableBuilder(
    column: $table.own,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get txtType => $composableBuilder(
    column: $table.txtType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hops => $composableBuilder(
    column: $table.hops,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get snr => $composableBuilder(
    column: $table.snr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rssi => $composableBuilder(
    column: $table.rssi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get cut => $composableBuilder(
    column: $table.cut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packetHash => $composableBuilder(
    column: $table.packetHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get rawPacket => $composableBuilder(
    column: $table.rawPacket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deliveryAttempt => $composableBuilder(
    column: $table.deliveryAttempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deliveryMaxAttempts => $composableBuilder(
    column: $table.deliveryMaxAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryPath => $composableBuilder(
    column: $table.deliveryPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deliveryHashSize => $composableBuilder(
    column: $table.deliveryHashSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get echoState => $composableBuilder(
    column: $table.echoState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoResent => $composableBuilder(
    column: $table.autoResent,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> copiesRefs(
    Expression<bool> Function($$CopiesTableFilterComposer f) f,
  ) {
    final $$CopiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.n,
      referencedTable: $db.copies,
      getReferencedColumn: (t) => t.message,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CopiesTableFilterComposer(
            $db: $db,
            $table: $db.copies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deliveriesRefs(
    Expression<bool> Function($$DeliveriesTableFilterComposer f) f,
  ) {
    final $$DeliveriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.n,
      referencedTable: $db.deliveries,
      getReferencedColumn: (t) => t.message,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveriesTableFilterComposer(
            $db: $db,
            $table: $db.deliveries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> acksRefs(
    Expression<bool> Function($$AcksTableFilterComposer f) f,
  ) {
    final $$AcksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.n,
      referencedTable: $db.acks,
      getReferencedColumn: (t) => t.message,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcksTableFilterComposer(
            $db: $db,
            $table: $db.acks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RadioMessagesTableOrderingComposer
    extends Composer<_$RadioDb, $RadioMessagesTable> {
  $$RadioMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedup => $composableBuilder(
    column: $table.dedup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get senderTs => $composableBuilder(
    column: $table.senderTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get own => $composableBuilder(
    column: $table.own,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get txtType => $composableBuilder(
    column: $table.txtType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hops => $composableBuilder(
    column: $table.hops,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get snr => $composableBuilder(
    column: $table.snr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rssi => $composableBuilder(
    column: $table.rssi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get cut => $composableBuilder(
    column: $table.cut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packetHash => $composableBuilder(
    column: $table.packetHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get rawPacket => $composableBuilder(
    column: $table.rawPacket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deliveryAttempt => $composableBuilder(
    column: $table.deliveryAttempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deliveryMaxAttempts => $composableBuilder(
    column: $table.deliveryMaxAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryPath => $composableBuilder(
    column: $table.deliveryPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deliveryHashSize => $composableBuilder(
    column: $table.deliveryHashSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get echoState => $composableBuilder(
    column: $table.echoState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoResent => $composableBuilder(
    column: $table.autoResent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RadioMessagesTableAnnotationComposer
    extends Composer<_$RadioDb, $RadioMessagesTable> {
  $$RadioMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dedup =>
      $composableBuilder(column: $table.dedup, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get ts =>
      $composableBuilder(column: $table.ts, builder: (column) => column);

  GeneratedColumn<int> get senderTs =>
      $composableBuilder(column: $table.senderTs, builder: (column) => column);

  GeneratedColumn<bool> get own =>
      $composableBuilder(column: $table.own, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<int> get txtType =>
      $composableBuilder(column: $table.txtType, builder: (column) => column);

  GeneratedColumn<int> get hops =>
      $composableBuilder(column: $table.hops, builder: (column) => column);

  GeneratedColumn<int> get hashSize =>
      $composableBuilder(column: $table.hashSize, builder: (column) => column);

  GeneratedColumn<double> get snr =>
      $composableBuilder(column: $table.snr, builder: (column) => column);

  GeneratedColumn<int> get rssi =>
      $composableBuilder(column: $table.rssi, builder: (column) => column);

  GeneratedColumn<bool> get cut =>
      $composableBuilder(column: $table.cut, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get packetHash => $composableBuilder(
    column: $table.packetHash,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get rawPacket =>
      $composableBuilder(column: $table.rawPacket, builder: (column) => column);

  GeneratedColumn<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deliveryAttempt => $composableBuilder(
    column: $table.deliveryAttempt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deliveryMaxAttempts => $composableBuilder(
    column: $table.deliveryMaxAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveryPath => $composableBuilder(
    column: $table.deliveryPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deliveryHashSize => $composableBuilder(
    column: $table.deliveryHashSize,
    builder: (column) => column,
  );

  GeneratedColumn<String> get echoState =>
      $composableBuilder(column: $table.echoState, builder: (column) => column);

  GeneratedColumn<bool> get autoResent => $composableBuilder(
    column: $table.autoResent,
    builder: (column) => column,
  );

  Expression<T> copiesRefs<T extends Object>(
    Expression<T> Function($$CopiesTableAnnotationComposer a) f,
  ) {
    final $$CopiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.n,
      referencedTable: $db.copies,
      getReferencedColumn: (t) => t.message,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CopiesTableAnnotationComposer(
            $db: $db,
            $table: $db.copies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> deliveriesRefs<T extends Object>(
    Expression<T> Function($$DeliveriesTableAnnotationComposer a) f,
  ) {
    final $$DeliveriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.n,
      referencedTable: $db.deliveries,
      getReferencedColumn: (t) => t.message,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeliveriesTableAnnotationComposer(
            $db: $db,
            $table: $db.deliveries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> acksRefs<T extends Object>(
    Expression<T> Function($$AcksTableAnnotationComposer a) f,
  ) {
    final $$AcksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.n,
      referencedTable: $db.acks,
      getReferencedColumn: (t) => t.message,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcksTableAnnotationComposer(
            $db: $db,
            $table: $db.acks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RadioMessagesTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $RadioMessagesTable,
          RadioMessageRow,
          $$RadioMessagesTableFilterComposer,
          $$RadioMessagesTableOrderingComposer,
          $$RadioMessagesTableAnnotationComposer,
          $$RadioMessagesTableCreateCompanionBuilder,
          $$RadioMessagesTableUpdateCompanionBuilder,
          (RadioMessageRow, $$RadioMessagesTableReferences),
          RadioMessageRow,
          PrefetchHooks Function({
            bool copiesRefs,
            bool deliveriesRefs,
            bool acksRefs,
          })
        > {
  $$RadioMessagesTableTableManager(_$RadioDb db, $RadioMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RadioMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RadioMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RadioMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> n = const Value.absent(),
                Value<String> conversation = const Value.absent(),
                Value<String> dedup = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> ts = const Value.absent(),
                Value<int> senderTs = const Value.absent(),
                Value<bool> own = const Value.absent(),
                Value<String?> sender = const Value.absent(),
                Value<int> txtType = const Value.absent(),
                Value<int?> hops = const Value.absent(),
                Value<int?> hashSize = const Value.absent(),
                Value<double?> snr = const Value.absent(),
                Value<int?> rssi = const Value.absent(),
                Value<bool> cut = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<String?> packetHash = const Value.absent(),
                Value<Uint8List?> rawPacket = const Value.absent(),
                Value<String?> deliveryStatus = const Value.absent(),
                Value<int?> deliveryAttempt = const Value.absent(),
                Value<int?> deliveryMaxAttempts = const Value.absent(),
                Value<String?> deliveryPath = const Value.absent(),
                Value<int?> deliveryHashSize = const Value.absent(),
                Value<String?> echoState = const Value.absent(),
                Value<bool> autoResent = const Value.absent(),
              }) => RadioMessagesCompanion(
                n: n,
                conversation: conversation,
                dedup: dedup,
                body: body,
                ts: ts,
                senderTs: senderTs,
                own: own,
                sender: sender,
                txtType: txtType,
                hops: hops,
                hashSize: hashSize,
                snr: snr,
                rssi: rssi,
                cut: cut,
                region: region,
                packetHash: packetHash,
                rawPacket: rawPacket,
                deliveryStatus: deliveryStatus,
                deliveryAttempt: deliveryAttempt,
                deliveryMaxAttempts: deliveryMaxAttempts,
                deliveryPath: deliveryPath,
                deliveryHashSize: deliveryHashSize,
                echoState: echoState,
                autoResent: autoResent,
              ),
          createCompanionCallback:
              ({
                Value<int> n = const Value.absent(),
                required String conversation,
                required String dedup,
                required String body,
                required int ts,
                required int senderTs,
                Value<bool> own = const Value.absent(),
                Value<String?> sender = const Value.absent(),
                Value<int> txtType = const Value.absent(),
                Value<int?> hops = const Value.absent(),
                Value<int?> hashSize = const Value.absent(),
                Value<double?> snr = const Value.absent(),
                Value<int?> rssi = const Value.absent(),
                Value<bool> cut = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<String?> packetHash = const Value.absent(),
                Value<Uint8List?> rawPacket = const Value.absent(),
                Value<String?> deliveryStatus = const Value.absent(),
                Value<int?> deliveryAttempt = const Value.absent(),
                Value<int?> deliveryMaxAttempts = const Value.absent(),
                Value<String?> deliveryPath = const Value.absent(),
                Value<int?> deliveryHashSize = const Value.absent(),
                Value<String?> echoState = const Value.absent(),
                Value<bool> autoResent = const Value.absent(),
              }) => RadioMessagesCompanion.insert(
                n: n,
                conversation: conversation,
                dedup: dedup,
                body: body,
                ts: ts,
                senderTs: senderTs,
                own: own,
                sender: sender,
                txtType: txtType,
                hops: hops,
                hashSize: hashSize,
                snr: snr,
                rssi: rssi,
                cut: cut,
                region: region,
                packetHash: packetHash,
                rawPacket: rawPacket,
                deliveryStatus: deliveryStatus,
                deliveryAttempt: deliveryAttempt,
                deliveryMaxAttempts: deliveryMaxAttempts,
                deliveryPath: deliveryPath,
                deliveryHashSize: deliveryHashSize,
                echoState: echoState,
                autoResent: autoResent,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RadioMessagesTable, RadioMessageRow>(table),
                  $$RadioMessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({copiesRefs = false, deliveriesRefs = false, acksRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (copiesRefs) db.copies,
                    if (deliveriesRefs) db.deliveries,
                    if (acksRefs) db.acks,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (copiesRefs)
                        await $_getPrefetchedDataByColumns<
                          RadioMessageRow,
                          $RadioMessagesTable,
                          CopyRow,
                          $CopiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RadioMessagesTableReferences
                              ._copiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RadioMessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).copiesRefs,
                          currentColumn: 'n',
                          referencedColumn: 'message',
                          typedResults: items,
                        ),
                      if (deliveriesRefs)
                        await $_getPrefetchedDataByColumns<
                          RadioMessageRow,
                          $RadioMessagesTable,
                          DeliveryRow,
                          $DeliveriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RadioMessagesTableReferences
                              ._deliveriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RadioMessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).deliveriesRefs,
                          currentColumn: 'n',
                          referencedColumn: 'message',
                          typedResults: items,
                        ),
                      if (acksRefs)
                        await $_getPrefetchedDataByColumns<
                          RadioMessageRow,
                          $RadioMessagesTable,
                          AckRow,
                          $AcksTable
                        >(
                          currentTable: table,
                          referencedTable: $$RadioMessagesTableReferences
                              ._acksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RadioMessagesTableReferences(
                                db,
                                table,
                                p0,
                              ).acksRefs,
                          currentColumn: 'n',
                          referencedColumn: 'message',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RadioMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $RadioMessagesTable,
      RadioMessageRow,
      $$RadioMessagesTableFilterComposer,
      $$RadioMessagesTableOrderingComposer,
      $$RadioMessagesTableAnnotationComposer,
      $$RadioMessagesTableCreateCompanionBuilder,
      $$RadioMessagesTableUpdateCompanionBuilder,
      (RadioMessageRow, $$RadioMessagesTableReferences),
      RadioMessageRow,
      PrefetchHooks Function({
        bool copiesRefs,
        bool deliveriesRefs,
        bool acksRefs,
      })
    >;
typedef $$CopiesTableCreateCompanionBuilder = CopiesCompanion Function({
  Value<int> id,
  required int message,
  required String path,
  required int hashSize,
  Value<double?> snr,
  Value<int?> rssi,
  required int heardAt,
});
typedef $$CopiesTableUpdateCompanionBuilder = CopiesCompanion Function({
  Value<int> id,
  Value<int> message,
  Value<String> path,
  Value<int> hashSize,
  Value<double?> snr,
  Value<int?> rssi,
  Value<int> heardAt,
});

final class $$CopiesTableReferences
    extends BaseReferences<_$RadioDb, $CopiesTable, CopyRow> {
  $$CopiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RadioMessagesTable _messageTable(_$RadioDb db) =>
      db.radioMessages.createAlias('copies__message__messages__n');

  $$RadioMessagesTableProcessedTableManager get message {
    final $_column = $_itemColumn<int>('message')!;

    final manager = $$RadioMessagesTableTableManager(
      $_db,
      $_db.radioMessages,
    ).filter((f) => f.n.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CopiesTableFilterComposer extends Composer<_$RadioDb, $CopiesTable> {
  $$CopiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get snr => $composableBuilder(
    column: $table.snr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rssi => $composableBuilder(
    column: $table.rssi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heardAt => $composableBuilder(
    column: $table.heardAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RadioMessagesTableFilterComposer get message {
    final $$RadioMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableFilterComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CopiesTableOrderingComposer extends Composer<_$RadioDb, $CopiesTable> {
  $$CopiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get snr => $composableBuilder(
    column: $table.snr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rssi => $composableBuilder(
    column: $table.rssi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heardAt => $composableBuilder(
    column: $table.heardAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RadioMessagesTableOrderingComposer get message {
    final $$RadioMessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableOrderingComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CopiesTableAnnotationComposer
    extends Composer<_$RadioDb, $CopiesTable> {
  $$CopiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get hashSize =>
      $composableBuilder(column: $table.hashSize, builder: (column) => column);

  GeneratedColumn<double> get snr =>
      $composableBuilder(column: $table.snr, builder: (column) => column);

  GeneratedColumn<int> get rssi =>
      $composableBuilder(column: $table.rssi, builder: (column) => column);

  GeneratedColumn<int> get heardAt =>
      $composableBuilder(column: $table.heardAt, builder: (column) => column);

  $$RadioMessagesTableAnnotationComposer get message {
    final $$RadioMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CopiesTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $CopiesTable,
          CopyRow,
          $$CopiesTableFilterComposer,
          $$CopiesTableOrderingComposer,
          $$CopiesTableAnnotationComposer,
          $$CopiesTableCreateCompanionBuilder,
          $$CopiesTableUpdateCompanionBuilder,
          (CopyRow, $$CopiesTableReferences),
          CopyRow,
          PrefetchHooks Function({bool message})
        > {
  $$CopiesTableTableManager(_$RadioDb db, $CopiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CopiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CopiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CopiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> message = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> hashSize = const Value.absent(),
                Value<double?> snr = const Value.absent(),
                Value<int?> rssi = const Value.absent(),
                Value<int> heardAt = const Value.absent(),
              }) => CopiesCompanion(
                id: id,
                message: message,
                path: path,
                hashSize: hashSize,
                snr: snr,
                rssi: rssi,
                heardAt: heardAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int message,
                required String path,
                required int hashSize,
                Value<double?> snr = const Value.absent(),
                Value<int?> rssi = const Value.absent(),
                required int heardAt,
              }) => CopiesCompanion.insert(
                id: id,
                message: message,
                path: path,
                hashSize: hashSize,
                snr: snr,
                rssi: rssi,
                heardAt: heardAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CopiesTable, CopyRow>(table),
                  $$CopiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({message = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (message) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.message,
                        referencedTable: $$CopiesTableReferences._messageTable(
                          db,
                        ),
                        referencedColumn: $$CopiesTableReferences
                            ._messageTable(db)
                            .n,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CopiesTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $CopiesTable,
      CopyRow,
      $$CopiesTableFilterComposer,
      $$CopiesTableOrderingComposer,
      $$CopiesTableAnnotationComposer,
      $$CopiesTableCreateCompanionBuilder,
      $$CopiesTableUpdateCompanionBuilder,
      (CopyRow, $$CopiesTableReferences),
      CopyRow,
      PrefetchHooks Function({bool message})
    >;
typedef $$DeliveriesTableCreateCompanionBuilder = DeliveriesCompanion Function({
  Value<int> message,
  Value<int> attempt,
  required int dueAt,
  Value<int?> floodFrom,
  Value<List<({int from, int hashSize, String path})>?> legs,
});
typedef $$DeliveriesTableUpdateCompanionBuilder = DeliveriesCompanion Function({
  Value<int> message,
  Value<int> attempt,
  Value<int> dueAt,
  Value<int?> floodFrom,
  Value<List<({int from, int hashSize, String path})>?> legs,
});

final class $$DeliveriesTableReferences
    extends BaseReferences<_$RadioDb, $DeliveriesTable, DeliveryRow> {
  $$DeliveriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RadioMessagesTable _messageTable(_$RadioDb db) =>
      db.radioMessages.createAlias('deliveries__message__messages__n');

  $$RadioMessagesTableProcessedTableManager get message {
    final $_column = $_itemColumn<int>('message')!;

    final manager = $$RadioMessagesTableTableManager(
      $_db,
      $_db.radioMessages,
    ).filter((f) => f.n.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeliveriesTableFilterComposer
    extends Composer<_$RadioDb, $DeliveriesTable> {
  $$DeliveriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get floodFrom => $composableBuilder(
    column: $table.floodFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<({int from, int hashSize, String path})>?,
    List<({int from, int hashSize, String path})>,
    String
  >
  get legs => $composableBuilder(
    column: $table.legs,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$RadioMessagesTableFilterComposer get message {
    final $$RadioMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableFilterComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeliveriesTableOrderingComposer
    extends Composer<_$RadioDb, $DeliveriesTable> {
  $$DeliveriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get floodFrom => $composableBuilder(
    column: $table.floodFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get legs => $composableBuilder(
    column: $table.legs,
    builder: (column) => ColumnOrderings(column),
  );

  $$RadioMessagesTableOrderingComposer get message {
    final $$RadioMessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableOrderingComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeliveriesTableAnnotationComposer
    extends Composer<_$RadioDb, $DeliveriesTable> {
  $$DeliveriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get attempt =>
      $composableBuilder(column: $table.attempt, builder: (column) => column);

  GeneratedColumn<int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<int> get floodFrom =>
      $composableBuilder(column: $table.floodFrom, builder: (column) => column);

  GeneratedColumnWithTypeConverter<
    List<({int from, int hashSize, String path})>?,
    String
  >
  get legs =>
      $composableBuilder(column: $table.legs, builder: (column) => column);

  $$RadioMessagesTableAnnotationComposer get message {
    final $$RadioMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeliveriesTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $DeliveriesTable,
          DeliveryRow,
          $$DeliveriesTableFilterComposer,
          $$DeliveriesTableOrderingComposer,
          $$DeliveriesTableAnnotationComposer,
          $$DeliveriesTableCreateCompanionBuilder,
          $$DeliveriesTableUpdateCompanionBuilder,
          (DeliveryRow, $$DeliveriesTableReferences),
          DeliveryRow,
          PrefetchHooks Function({bool message})
        > {
  $$DeliveriesTableTableManager(_$RadioDb db, $DeliveriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeliveriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeliveriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeliveriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> message = const Value.absent(),
                Value<int> attempt = const Value.absent(),
                Value<int> dueAt = const Value.absent(),
                Value<int?> floodFrom = const Value.absent(),
                Value<List<({int from, int hashSize, String path})>?> legs =
                    const Value.absent(),
              }) => DeliveriesCompanion(
                message: message,
                attempt: attempt,
                dueAt: dueAt,
                floodFrom: floodFrom,
                legs: legs,
              ),
          createCompanionCallback:
              ({
                Value<int> message = const Value.absent(),
                Value<int> attempt = const Value.absent(),
                required int dueAt,
                Value<int?> floodFrom = const Value.absent(),
                Value<List<({int from, int hashSize, String path})>?> legs =
                    const Value.absent(),
              }) => DeliveriesCompanion.insert(
                message: message,
                attempt: attempt,
                dueAt: dueAt,
                floodFrom: floodFrom,
                legs: legs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeliveriesTable, DeliveryRow>(table),
                  $$DeliveriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({message = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (message) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.message,
                        referencedTable: $$DeliveriesTableReferences
                            ._messageTable(db),
                        referencedColumn: $$DeliveriesTableReferences
                            ._messageTable(db)
                            .n,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DeliveriesTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $DeliveriesTable,
      DeliveryRow,
      $$DeliveriesTableFilterComposer,
      $$DeliveriesTableOrderingComposer,
      $$DeliveriesTableAnnotationComposer,
      $$DeliveriesTableCreateCompanionBuilder,
      $$DeliveriesTableUpdateCompanionBuilder,
      (DeliveryRow, $$DeliveriesTableReferences),
      DeliveryRow,
      PrefetchHooks Function({bool message})
    >;
typedef $$AcksTableCreateCompanionBuilder = AcksCompanion Function({
  Value<int> code,
  required int message,
  required int attempt,
  required int sentAt,
});
typedef $$AcksTableUpdateCompanionBuilder = AcksCompanion Function({
  Value<int> code,
  Value<int> message,
  Value<int> attempt,
  Value<int> sentAt,
});

final class $$AcksTableReferences
    extends BaseReferences<_$RadioDb, $AcksTable, AckRow> {
  $$AcksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RadioMessagesTable _messageTable(_$RadioDb db) =>
      db.radioMessages.createAlias('acks__message__messages__n');

  $$RadioMessagesTableProcessedTableManager get message {
    final $_column = $_itemColumn<int>('message')!;

    final manager = $$RadioMessagesTableTableManager(
      $_db,
      $_db.radioMessages,
    ).filter((f) => f.n.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_messageTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AcksTableFilterComposer extends Composer<_$RadioDb, $AcksTable> {
  $$AcksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RadioMessagesTableFilterComposer get message {
    final $$RadioMessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableFilterComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcksTableOrderingComposer extends Composer<_$RadioDb, $AcksTable> {
  $$AcksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RadioMessagesTableOrderingComposer get message {
    final $$RadioMessagesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableOrderingComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcksTableAnnotationComposer extends Composer<_$RadioDb, $AcksTable> {
  $$AcksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get attempt =>
      $composableBuilder(column: $table.attempt, builder: (column) => column);

  GeneratedColumn<int> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  $$RadioMessagesTableAnnotationComposer get message {
    final $$RadioMessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.message,
      referencedTable: $db.radioMessages,
      getReferencedColumn: (t) => t.n,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RadioMessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.radioMessages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcksTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $AcksTable,
          AckRow,
          $$AcksTableFilterComposer,
          $$AcksTableOrderingComposer,
          $$AcksTableAnnotationComposer,
          $$AcksTableCreateCompanionBuilder,
          $$AcksTableUpdateCompanionBuilder,
          (AckRow, $$AcksTableReferences),
          AckRow,
          PrefetchHooks Function({bool message})
        > {
  $$AcksTableTableManager(_$RadioDb db, $AcksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AcksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AcksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AcksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                Value<int> message = const Value.absent(),
                Value<int> attempt = const Value.absent(),
                Value<int> sentAt = const Value.absent(),
              }) => AcksCompanion(
                code: code,
                message: message,
                attempt: attempt,
                sentAt: sentAt,
              ),
          createCompanionCallback:
              ({
                Value<int> code = const Value.absent(),
                required int message,
                required int attempt,
                required int sentAt,
              }) => AcksCompanion.insert(
                code: code,
                message: message,
                attempt: attempt,
                sentAt: sentAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AcksTable, AckRow>(table),
                  $$AcksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({message = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (message) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.message,
                        referencedTable: $$AcksTableReferences._messageTable(
                          db,
                        ),
                        referencedColumn: $$AcksTableReferences
                            ._messageTable(db)
                            .n,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AcksTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $AcksTable,
      AckRow,
      $$AcksTableFilterComposer,
      $$AcksTableOrderingComposer,
      $$AcksTableAnnotationComposer,
      $$AcksTableCreateCompanionBuilder,
      $$AcksTableUpdateCompanionBuilder,
      (AckRow, $$AcksTableReferences),
      AckRow,
      PrefetchHooks Function({bool message})
    >;
typedef $$RadioOutboxTableCreateCompanionBuilder =
    RadioOutboxCompanion Function({
      required String clientId,
      required String conversation,
      required String body,
      required int createdAt,
      required String state,
      Value<String?> error,
      Value<int> rowid,
    });
typedef $$RadioOutboxTableUpdateCompanionBuilder =
    RadioOutboxCompanion Function({
      Value<String> clientId,
      Value<String> conversation,
      Value<String> body,
      Value<int> createdAt,
      Value<String> state,
      Value<String?> error,
      Value<int> rowid,
    });

class $$RadioOutboxTableFilterComposer
    extends Composer<_$RadioDb, $RadioOutboxTable> {
  $$RadioOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RadioOutboxTableOrderingComposer
    extends Composer<_$RadioDb, $RadioOutboxTable> {
  $$RadioOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RadioOutboxTableAnnotationComposer
    extends Composer<_$RadioDb, $RadioOutboxTable> {
  $$RadioOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);
}

class $$RadioOutboxTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $RadioOutboxTable,
          RadioOutboxRow,
          $$RadioOutboxTableFilterComposer,
          $$RadioOutboxTableOrderingComposer,
          $$RadioOutboxTableAnnotationComposer,
          $$RadioOutboxTableCreateCompanionBuilder,
          $$RadioOutboxTableUpdateCompanionBuilder,
          (
            RadioOutboxRow,
            BaseReferences<_$RadioDb, $RadioOutboxTable, RadioOutboxRow>,
          ),
          RadioOutboxRow,
          PrefetchHooks Function()
        > {
  $$RadioOutboxTableTableManager(_$RadioDb db, $RadioOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RadioOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RadioOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RadioOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientId = const Value.absent(),
                Value<String> conversation = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RadioOutboxCompanion(
                clientId: clientId,
                conversation: conversation,
                body: body,
                createdAt: createdAt,
                state: state,
                error: error,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientId,
                required String conversation,
                required String body,
                required int createdAt,
                required String state,
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RadioOutboxCompanion.insert(
                clientId: clientId,
                conversation: conversation,
                body: body,
                createdAt: createdAt,
                state: state,
                error: error,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RadioOutboxTable, RadioOutboxRow>(table),
                  BaseReferences<_$RadioDb, $RadioOutboxTable, RadioOutboxRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RadioOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $RadioOutboxTable,
      RadioOutboxRow,
      $$RadioOutboxTableFilterComposer,
      $$RadioOutboxTableOrderingComposer,
      $$RadioOutboxTableAnnotationComposer,
      $$RadioOutboxTableCreateCompanionBuilder,
      $$RadioOutboxTableUpdateCompanionBuilder,
      (
        RadioOutboxRow,
        BaseReferences<_$RadioDb, $RadioOutboxTable, RadioOutboxRow>,
      ),
      RadioOutboxRow,
      PrefetchHooks Function()
    >;
typedef $$ReadMarkersTableCreateCompanionBuilder =
    ReadMarkersCompanion Function({
      required String conversation,
      required int n,
      required int ts,
      Value<int> rowid,
    });
typedef $$ReadMarkersTableUpdateCompanionBuilder =
    ReadMarkersCompanion Function({
      Value<String> conversation,
      Value<int> n,
      Value<int> ts,
      Value<int> rowid,
    });

class $$ReadMarkersTableFilterComposer
    extends Composer<_$RadioDb, $ReadMarkersTable> {
  $$ReadMarkersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadMarkersTableOrderingComposer
    extends Composer<_$RadioDb, $ReadMarkersTable> {
  $$ReadMarkersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ts => $composableBuilder(
    column: $table.ts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadMarkersTableAnnotationComposer
    extends Composer<_$RadioDb, $ReadMarkersTable> {
  $$ReadMarkersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<int> get ts =>
      $composableBuilder(column: $table.ts, builder: (column) => column);
}

class $$ReadMarkersTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $ReadMarkersTable,
          ReadMarkerRow,
          $$ReadMarkersTableFilterComposer,
          $$ReadMarkersTableOrderingComposer,
          $$ReadMarkersTableAnnotationComposer,
          $$ReadMarkersTableCreateCompanionBuilder,
          $$ReadMarkersTableUpdateCompanionBuilder,
          (
            ReadMarkerRow,
            BaseReferences<_$RadioDb, $ReadMarkersTable, ReadMarkerRow>,
          ),
          ReadMarkerRow,
          PrefetchHooks Function()
        > {
  $$ReadMarkersTableTableManager(_$RadioDb db, $ReadMarkersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadMarkersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadMarkersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadMarkersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> conversation = const Value.absent(),
                Value<int> n = const Value.absent(),
                Value<int> ts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadMarkersCompanion(
                conversation: conversation,
                n: n,
                ts: ts,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conversation,
                required int n,
                required int ts,
                Value<int> rowid = const Value.absent(),
              }) => ReadMarkersCompanion.insert(
                conversation: conversation,
                n: n,
                ts: ts,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadMarkersTable, ReadMarkerRow>(table),
                  BaseReferences<_$RadioDb, $ReadMarkersTable, ReadMarkerRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadMarkersTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $ReadMarkersTable,
      ReadMarkerRow,
      $$ReadMarkersTableFilterComposer,
      $$ReadMarkersTableOrderingComposer,
      $$ReadMarkersTableAnnotationComposer,
      $$ReadMarkersTableCreateCompanionBuilder,
      $$ReadMarkersTableUpdateCompanionBuilder,
      (
        ReadMarkerRow,
        BaseReferences<_$RadioDb, $ReadMarkersTable, ReadMarkerRow>,
      ),
      ReadMarkerRow,
      PrefetchHooks Function()
    >;
typedef $$RadioDraftsTableCreateCompanionBuilder =
    RadioDraftsCompanion Function({
      required String conversation,
      required String body,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$RadioDraftsTableUpdateCompanionBuilder =
    RadioDraftsCompanion Function({
      Value<String> conversation,
      Value<String> body,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$RadioDraftsTableFilterComposer
    extends Composer<_$RadioDb, $RadioDraftsTable> {
  $$RadioDraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RadioDraftsTableOrderingComposer
    extends Composer<_$RadioDb, $RadioDraftsTable> {
  $$RadioDraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RadioDraftsTableAnnotationComposer
    extends Composer<_$RadioDb, $RadioDraftsTable> {
  $$RadioDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RadioDraftsTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $RadioDraftsTable,
          RadioDraftRow,
          $$RadioDraftsTableFilterComposer,
          $$RadioDraftsTableOrderingComposer,
          $$RadioDraftsTableAnnotationComposer,
          $$RadioDraftsTableCreateCompanionBuilder,
          $$RadioDraftsTableUpdateCompanionBuilder,
          (
            RadioDraftRow,
            BaseReferences<_$RadioDb, $RadioDraftsTable, RadioDraftRow>,
          ),
          RadioDraftRow,
          PrefetchHooks Function()
        > {
  $$RadioDraftsTableTableManager(_$RadioDb db, $RadioDraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RadioDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RadioDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RadioDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> conversation = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RadioDraftsCompanion(
                conversation: conversation,
                body: body,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conversation,
                required String body,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RadioDraftsCompanion.insert(
                conversation: conversation,
                body: body,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RadioDraftsTable, RadioDraftRow>(table),
                  BaseReferences<_$RadioDb, $RadioDraftsTable, RadioDraftRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RadioDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $RadioDraftsTable,
      RadioDraftRow,
      $$RadioDraftsTableFilterComposer,
      $$RadioDraftsTableOrderingComposer,
      $$RadioDraftsTableAnnotationComposer,
      $$RadioDraftsTableCreateCompanionBuilder,
      $$RadioDraftsTableUpdateCompanionBuilder,
      (
        RadioDraftRow,
        BaseReferences<_$RadioDb, $RadioDraftsTable, RadioDraftRow>,
      ),
      RadioDraftRow,
      PrefetchHooks Function()
    >;
typedef $$BlockedNamesTableCreateCompanionBuilder =
    BlockedNamesCompanion Function({
      required String name,
      required int since,
      Value<int> rowid,
    });
typedef $$BlockedNamesTableUpdateCompanionBuilder =
    BlockedNamesCompanion Function({
      Value<String> name,
      Value<int> since,
      Value<int> rowid,
    });

class $$BlockedNamesTableFilterComposer
    extends Composer<_$RadioDb, $BlockedNamesTable> {
  $$BlockedNamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BlockedNamesTableOrderingComposer
    extends Composer<_$RadioDb, $BlockedNamesTable> {
  $$BlockedNamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BlockedNamesTableAnnotationComposer
    extends Composer<_$RadioDb, $BlockedNamesTable> {
  $$BlockedNamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);
}

class $$BlockedNamesTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $BlockedNamesTable,
          BlockedNameRow,
          $$BlockedNamesTableFilterComposer,
          $$BlockedNamesTableOrderingComposer,
          $$BlockedNamesTableAnnotationComposer,
          $$BlockedNamesTableCreateCompanionBuilder,
          $$BlockedNamesTableUpdateCompanionBuilder,
          (
            BlockedNameRow,
            BaseReferences<_$RadioDb, $BlockedNamesTable, BlockedNameRow>,
          ),
          BlockedNameRow,
          PrefetchHooks Function()
        > {
  $$BlockedNamesTableTableManager(_$RadioDb db, $BlockedNamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BlockedNamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BlockedNamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BlockedNamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<int> since = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BlockedNamesCompanion(name: name, since: since, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required int since,
                Value<int> rowid = const Value.absent(),
              }) => BlockedNamesCompanion.insert(
                name: name,
                since: since,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BlockedNamesTable, BlockedNameRow>(table),
                  BaseReferences<_$RadioDb, $BlockedNamesTable, BlockedNameRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BlockedNamesTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $BlockedNamesTable,
      BlockedNameRow,
      $$BlockedNamesTableFilterComposer,
      $$BlockedNamesTableOrderingComposer,
      $$BlockedNamesTableAnnotationComposer,
      $$BlockedNamesTableCreateCompanionBuilder,
      $$BlockedNamesTableUpdateCompanionBuilder,
      (
        BlockedNameRow,
        BaseReferences<_$RadioDb, $BlockedNamesTable, BlockedNameRow>,
      ),
      BlockedNameRow,
      PrefetchHooks Function()
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  required String publicKey,
  Value<String?> role,
  Value<int?> loginAt,
  Value<int?> serverTs,
  Value<int?> floorTs,
  Value<int?> heardAt,
  Value<bool> stale,
  Value<bool> autoLogin,
  Value<int> rowid,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<String> publicKey,
  Value<String?> role,
  Value<int?> loginAt,
  Value<int?> serverTs,
  Value<int?> floorTs,
  Value<int?> heardAt,
  Value<bool> stale,
  Value<bool> autoLogin,
  Value<int> rowid,
});

class $$SessionsTableFilterComposer
    extends Composer<_$RadioDb, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loginAt => $composableBuilder(
    column: $table.loginAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverTs => $composableBuilder(
    column: $table.serverTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get floorTs => $composableBuilder(
    column: $table.floorTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heardAt => $composableBuilder(
    column: $table.heardAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoLogin => $composableBuilder(
    column: $table.autoLogin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionsTableOrderingComposer
    extends Composer<_$RadioDb, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loginAt => $composableBuilder(
    column: $table.loginAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverTs => $composableBuilder(
    column: $table.serverTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get floorTs => $composableBuilder(
    column: $table.floorTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heardAt => $composableBuilder(
    column: $table.heardAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoLogin => $composableBuilder(
    column: $table.autoLogin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$RadioDb, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publicKey =>
      $composableBuilder(column: $table.publicKey, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get loginAt =>
      $composableBuilder(column: $table.loginAt, builder: (column) => column);

  GeneratedColumn<int> get serverTs =>
      $composableBuilder(column: $table.serverTs, builder: (column) => column);

  GeneratedColumn<int> get floorTs =>
      $composableBuilder(column: $table.floorTs, builder: (column) => column);

  GeneratedColumn<int> get heardAt =>
      $composableBuilder(column: $table.heardAt, builder: (column) => column);

  GeneratedColumn<bool> get stale =>
      $composableBuilder(column: $table.stale, builder: (column) => column);

  GeneratedColumn<bool> get autoLogin =>
      $composableBuilder(column: $table.autoLogin, builder: (column) => column);
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$RadioDb,
          $SessionsTable,
          SessionRow,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (SessionRow, BaseReferences<_$RadioDb, $SessionsTable, SessionRow>),
          SessionRow,
          PrefetchHooks Function()
        > {
  $$SessionsTableTableManager(_$RadioDb db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> publicKey = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<int?> loginAt = const Value.absent(),
                Value<int?> serverTs = const Value.absent(),
                Value<int?> floorTs = const Value.absent(),
                Value<int?> heardAt = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<bool> autoLogin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion(
                publicKey: publicKey,
                role: role,
                loginAt: loginAt,
                serverTs: serverTs,
                floorTs: floorTs,
                heardAt: heardAt,
                stale: stale,
                autoLogin: autoLogin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String publicKey,
                Value<String?> role = const Value.absent(),
                Value<int?> loginAt = const Value.absent(),
                Value<int?> serverTs = const Value.absent(),
                Value<int?> floorTs = const Value.absent(),
                Value<int?> heardAt = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<bool> autoLogin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionsCompanion.insert(
                publicKey: publicKey,
                role: role,
                loginAt: loginAt,
                serverTs: serverTs,
                floorTs: floorTs,
                heardAt: heardAt,
                stale: stale,
                autoLogin: autoLogin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, SessionRow>(table),
                  BaseReferences<_$RadioDb, $SessionsTable, SessionRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$RadioDb,
      $SessionsTable,
      SessionRow,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (SessionRow, BaseReferences<_$RadioDb, $SessionsTable, SessionRow>),
      SessionRow,
      PrefetchHooks Function()
    >;

class $RadioDbManager {
  final _$RadioDb _db;
  $RadioDbManager(this._db);
  $$MetaTableTableManager get meta => $$MetaTableTableManager(_db, _db.meta);
  $$ChannelsTableTableManager get channels =>
      $$ChannelsTableTableManager(_db, _db.channels);
  $$RadioContactsTableTableManager get radioContacts =>
      $$RadioContactsTableTableManager(_db, _db.radioContacts);
  $$SavedPathsTableTableManager get savedPaths =>
      $$SavedPathsTableTableManager(_db, _db.savedPaths);
  $$RegionsTableTableManager get regions =>
      $$RegionsTableTableManager(_db, _db.regions);
  $$RadioMessagesTableTableManager get radioMessages =>
      $$RadioMessagesTableTableManager(_db, _db.radioMessages);
  $$CopiesTableTableManager get copies =>
      $$CopiesTableTableManager(_db, _db.copies);
  $$DeliveriesTableTableManager get deliveries =>
      $$DeliveriesTableTableManager(_db, _db.deliveries);
  $$AcksTableTableManager get acks => $$AcksTableTableManager(_db, _db.acks);
  $$RadioOutboxTableTableManager get radioOutbox =>
      $$RadioOutboxTableTableManager(_db, _db.radioOutbox);
  $$ReadMarkersTableTableManager get readMarkers =>
      $$ReadMarkersTableTableManager(_db, _db.readMarkers);
  $$RadioDraftsTableTableManager get radioDrafts =>
      $$RadioDraftsTableTableManager(_db, _db.radioDrafts);
  $$BlockedNamesTableTableManager get blockedNames =>
      $$BlockedNamesTableTableManager(_db, _db.blockedNames);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
}
