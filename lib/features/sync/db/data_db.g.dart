// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_db.dart';

// ignore_for_file: type=lint
class $ConversationsTable extends Conversations
    with TableInfo<$ConversationsTable, ConversationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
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
  static const VerificationMeta _unreadCountMeta = const VerificationMeta(
    'unreadCount',
  );
  @override
  late final GeneratedColumn<int> unreadCount = GeneratedColumn<int>(
    'unread_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attentionCountMeta = const VerificationMeta(
    'attentionCount',
  );
  @override
  late final GeneratedColumn<int> attentionCount = GeneratedColumn<int>(
    'attention_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastMessageIdMeta = const VerificationMeta(
    'lastMessageId',
  );
  @override
  late final GeneratedColumn<String> lastMessageId = GeneratedColumn<String>(
    'last_message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastTextMeta = const VerificationMeta(
    'lastText',
  );
  @override
  late final GeneratedColumn<String> lastText = GeneratedColumn<String>(
    'last_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSenderMeta = const VerificationMeta(
    'lastSender',
  );
  @override
  late final GeneratedColumn<String> lastSender = GeneratedColumn<String>(
    'last_sender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastTsMeta = const VerificationMeta('lastTs');
  @override
  late final GeneratedColumn<int> lastTs = GeneratedColumn<int>(
    'last_ts',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readTsMeta = const VerificationMeta('readTs');
  @override
  late final GeneratedColumn<int> readTs = GeneratedColumn<int>(
    'read_ts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    unreadCount,
    attentionCount,
    muted,
    favorite,
    lastMessageId,
    lastText,
    lastSender,
    lastTs,
    readTs,
    notifyProfile,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConversationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('unread_count')) {
      context.handle(
        _unreadCountMeta,
        unreadCount.isAcceptableOrUnknown(
          data['unread_count']!,
          _unreadCountMeta,
        ),
      );
    }
    if (data.containsKey('attention_count')) {
      context.handle(
        _attentionCountMeta,
        attentionCount.isAcceptableOrUnknown(
          data['attention_count']!,
          _attentionCountMeta,
        ),
      );
    }
    if (data.containsKey('muted')) {
      context.handle(
        _mutedMeta,
        muted.isAcceptableOrUnknown(data['muted']!, _mutedMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('last_message_id')) {
      context.handle(
        _lastMessageIdMeta,
        lastMessageId.isAcceptableOrUnknown(
          data['last_message_id']!,
          _lastMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('last_text')) {
      context.handle(
        _lastTextMeta,
        lastText.isAcceptableOrUnknown(data['last_text']!, _lastTextMeta),
      );
    }
    if (data.containsKey('last_sender')) {
      context.handle(
        _lastSenderMeta,
        lastSender.isAcceptableOrUnknown(data['last_sender']!, _lastSenderMeta),
      );
    }
    if (data.containsKey('last_ts')) {
      context.handle(
        _lastTsMeta,
        lastTs.isAcceptableOrUnknown(data['last_ts']!, _lastTsMeta),
      );
    }
    if (data.containsKey('read_ts')) {
      context.handle(
        _readTsMeta,
        readTs.isAcceptableOrUnknown(data['read_ts']!, _readTsMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConversationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConversationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      unreadCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unread_count'],
      )!,
      attentionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attention_count'],
      )!,
      muted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}muted'],
      )!,
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      lastMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_message_id'],
      ),
      lastText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_text'],
      ),
      lastSender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_sender'],
      ),
      lastTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_ts'],
      ),
      readTs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_ts'],
      )!,
      notifyProfile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notify_profile'],
      ),
    );
  }

  @override
  $ConversationsTable createAlias(String alias) {
    return $ConversationsTable(attachedDatabase, alias);
  }
}

class ConversationRow extends DataClass implements Insertable<ConversationRow> {
  /// `c:<channel id>` or `d:<public key>`
  final String id;

  /// channel, direct, room (unknown values stored as they come)
  final String kind;
  final String name;
  final int unreadCount;
  final int attentionCount;
  final bool muted;
  final bool favorite;
  final String? lastMessageId;
  final String? lastText;
  final String? lastSender;
  final int? lastTs;

  /// Read up to (unix seconds), 0 = never (schema 4).
  final int readTs;

  /// The channel's notification profile id (schema 6).
  final String? notifyProfile;
  const ConversationRow({
    required this.id,
    required this.kind,
    required this.name,
    required this.unreadCount,
    required this.attentionCount,
    required this.muted,
    required this.favorite,
    this.lastMessageId,
    this.lastText,
    this.lastSender,
    this.lastTs,
    required this.readTs,
    this.notifyProfile,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['unread_count'] = Variable<int>(unreadCount);
    map['attention_count'] = Variable<int>(attentionCount);
    map['muted'] = Variable<bool>(muted);
    map['favorite'] = Variable<bool>(favorite);
    if (!nullToAbsent || lastMessageId != null) {
      map['last_message_id'] = Variable<String>(lastMessageId);
    }
    if (!nullToAbsent || lastText != null) {
      map['last_text'] = Variable<String>(lastText);
    }
    if (!nullToAbsent || lastSender != null) {
      map['last_sender'] = Variable<String>(lastSender);
    }
    if (!nullToAbsent || lastTs != null) {
      map['last_ts'] = Variable<int>(lastTs);
    }
    map['read_ts'] = Variable<int>(readTs);
    if (!nullToAbsent || notifyProfile != null) {
      map['notify_profile'] = Variable<String>(notifyProfile);
    }
    return map;
  }

  ConversationsCompanion toCompanion(bool nullToAbsent) {
    return ConversationsCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      unreadCount: Value(unreadCount),
      attentionCount: Value(attentionCount),
      muted: Value(muted),
      favorite: Value(favorite),
      lastMessageId: lastMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastMessageId),
      lastText: lastText == null && nullToAbsent
          ? const Value.absent()
          : Value(lastText),
      lastSender: lastSender == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSender),
      lastTs: lastTs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastTs),
      readTs: Value(readTs),
      notifyProfile: notifyProfile == null && nullToAbsent
          ? const Value.absent()
          : Value(notifyProfile),
    );
  }

  factory ConversationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConversationRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      unreadCount: serializer.fromJson<int>(json['unreadCount']),
      attentionCount: serializer.fromJson<int>(json['attentionCount']),
      muted: serializer.fromJson<bool>(json['muted']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      lastMessageId: serializer.fromJson<String?>(json['lastMessageId']),
      lastText: serializer.fromJson<String?>(json['lastText']),
      lastSender: serializer.fromJson<String?>(json['lastSender']),
      lastTs: serializer.fromJson<int?>(json['lastTs']),
      readTs: serializer.fromJson<int>(json['readTs']),
      notifyProfile: serializer.fromJson<String?>(json['notifyProfile']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'unreadCount': serializer.toJson<int>(unreadCount),
      'attentionCount': serializer.toJson<int>(attentionCount),
      'muted': serializer.toJson<bool>(muted),
      'favorite': serializer.toJson<bool>(favorite),
      'lastMessageId': serializer.toJson<String?>(lastMessageId),
      'lastText': serializer.toJson<String?>(lastText),
      'lastSender': serializer.toJson<String?>(lastSender),
      'lastTs': serializer.toJson<int?>(lastTs),
      'readTs': serializer.toJson<int>(readTs),
      'notifyProfile': serializer.toJson<String?>(notifyProfile),
    };
  }

  ConversationRow copyWith({
    String? id,
    String? kind,
    String? name,
    int? unreadCount,
    int? attentionCount,
    bool? muted,
    bool? favorite,
    Value<String?> lastMessageId = const Value.absent(),
    Value<String?> lastText = const Value.absent(),
    Value<String?> lastSender = const Value.absent(),
    Value<int?> lastTs = const Value.absent(),
    int? readTs,
    Value<String?> notifyProfile = const Value.absent(),
  }) => ConversationRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    unreadCount: unreadCount ?? this.unreadCount,
    attentionCount: attentionCount ?? this.attentionCount,
    muted: muted ?? this.muted,
    favorite: favorite ?? this.favorite,
    lastMessageId: lastMessageId.present
        ? lastMessageId.value
        : this.lastMessageId,
    lastText: lastText.present ? lastText.value : this.lastText,
    lastSender: lastSender.present ? lastSender.value : this.lastSender,
    lastTs: lastTs.present ? lastTs.value : this.lastTs,
    readTs: readTs ?? this.readTs,
    notifyProfile: notifyProfile.present
        ? notifyProfile.value
        : this.notifyProfile,
  );
  ConversationRow copyWithCompanion(ConversationsCompanion data) {
    return ConversationRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      unreadCount: data.unreadCount.present
          ? data.unreadCount.value
          : this.unreadCount,
      attentionCount: data.attentionCount.present
          ? data.attentionCount.value
          : this.attentionCount,
      muted: data.muted.present ? data.muted.value : this.muted,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      lastMessageId: data.lastMessageId.present
          ? data.lastMessageId.value
          : this.lastMessageId,
      lastText: data.lastText.present ? data.lastText.value : this.lastText,
      lastSender: data.lastSender.present
          ? data.lastSender.value
          : this.lastSender,
      lastTs: data.lastTs.present ? data.lastTs.value : this.lastTs,
      readTs: data.readTs.present ? data.readTs.value : this.readTs,
      notifyProfile: data.notifyProfile.present
          ? data.notifyProfile.value
          : this.notifyProfile,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConversationRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('attentionCount: $attentionCount, ')
          ..write('muted: $muted, ')
          ..write('favorite: $favorite, ')
          ..write('lastMessageId: $lastMessageId, ')
          ..write('lastText: $lastText, ')
          ..write('lastSender: $lastSender, ')
          ..write('lastTs: $lastTs, ')
          ..write('readTs: $readTs, ')
          ..write('notifyProfile: $notifyProfile')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    unreadCount,
    attentionCount,
    muted,
    favorite,
    lastMessageId,
    lastText,
    lastSender,
    lastTs,
    readTs,
    notifyProfile,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConversationRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.unreadCount == this.unreadCount &&
          other.attentionCount == this.attentionCount &&
          other.muted == this.muted &&
          other.favorite == this.favorite &&
          other.lastMessageId == this.lastMessageId &&
          other.lastText == this.lastText &&
          other.lastSender == this.lastSender &&
          other.lastTs == this.lastTs &&
          other.readTs == this.readTs &&
          other.notifyProfile == this.notifyProfile);
}

class ConversationsCompanion extends UpdateCompanion<ConversationRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<int> unreadCount;
  final Value<int> attentionCount;
  final Value<bool> muted;
  final Value<bool> favorite;
  final Value<String?> lastMessageId;
  final Value<String?> lastText;
  final Value<String?> lastSender;
  final Value<int?> lastTs;
  final Value<int> readTs;
  final Value<String?> notifyProfile;
  final Value<int> rowid;
  const ConversationsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.attentionCount = const Value.absent(),
    this.muted = const Value.absent(),
    this.favorite = const Value.absent(),
    this.lastMessageId = const Value.absent(),
    this.lastText = const Value.absent(),
    this.lastSender = const Value.absent(),
    this.lastTs = const Value.absent(),
    this.readTs = const Value.absent(),
    this.notifyProfile = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConversationsCompanion.insert({
    required String id,
    required String kind,
    required String name,
    this.unreadCount = const Value.absent(),
    this.attentionCount = const Value.absent(),
    this.muted = const Value.absent(),
    this.favorite = const Value.absent(),
    this.lastMessageId = const Value.absent(),
    this.lastText = const Value.absent(),
    this.lastSender = const Value.absent(),
    this.lastTs = const Value.absent(),
    this.readTs = const Value.absent(),
    this.notifyProfile = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       name = Value(name);
  static Insertable<ConversationRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<int>? unreadCount,
    Expression<int>? attentionCount,
    Expression<bool>? muted,
    Expression<bool>? favorite,
    Expression<String>? lastMessageId,
    Expression<String>? lastText,
    Expression<String>? lastSender,
    Expression<int>? lastTs,
    Expression<int>? readTs,
    Expression<String>? notifyProfile,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (unreadCount != null) 'unread_count': unreadCount,
      if (attentionCount != null) 'attention_count': attentionCount,
      if (muted != null) 'muted': muted,
      if (favorite != null) 'favorite': favorite,
      if (lastMessageId != null) 'last_message_id': lastMessageId,
      if (lastText != null) 'last_text': lastText,
      if (lastSender != null) 'last_sender': lastSender,
      if (lastTs != null) 'last_ts': lastTs,
      if (readTs != null) 'read_ts': readTs,
      if (notifyProfile != null) 'notify_profile': notifyProfile,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConversationsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<int>? unreadCount,
    Value<int>? attentionCount,
    Value<bool>? muted,
    Value<bool>? favorite,
    Value<String?>? lastMessageId,
    Value<String?>? lastText,
    Value<String?>? lastSender,
    Value<int?>? lastTs,
    Value<int>? readTs,
    Value<String?>? notifyProfile,
    Value<int>? rowid,
  }) {
    return ConversationsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      unreadCount: unreadCount ?? this.unreadCount,
      attentionCount: attentionCount ?? this.attentionCount,
      muted: muted ?? this.muted,
      favorite: favorite ?? this.favorite,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastText: lastText ?? this.lastText,
      lastSender: lastSender ?? this.lastSender,
      lastTs: lastTs ?? this.lastTs,
      readTs: readTs ?? this.readTs,
      notifyProfile: notifyProfile ?? this.notifyProfile,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (unreadCount.present) {
      map['unread_count'] = Variable<int>(unreadCount.value);
    }
    if (attentionCount.present) {
      map['attention_count'] = Variable<int>(attentionCount.value);
    }
    if (muted.present) {
      map['muted'] = Variable<bool>(muted.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (lastMessageId.present) {
      map['last_message_id'] = Variable<String>(lastMessageId.value);
    }
    if (lastText.present) {
      map['last_text'] = Variable<String>(lastText.value);
    }
    if (lastSender.present) {
      map['last_sender'] = Variable<String>(lastSender.value);
    }
    if (lastTs.present) {
      map['last_ts'] = Variable<int>(lastTs.value);
    }
    if (readTs.present) {
      map['read_ts'] = Variable<int>(readTs.value);
    }
    if (notifyProfile.present) {
      map['notify_profile'] = Variable<String>(notifyProfile.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('attentionCount: $attentionCount, ')
          ..write('muted: $muted, ')
          ..write('favorite: $favorite, ')
          ..write('lastMessageId: $lastMessageId, ')
          ..write('lastText: $lastText, ')
          ..write('lastSender: $lastSender, ')
          ..write('lastTs: $lastTs, ')
          ..write('readTs: $readTs, ')
          ..write('notifyProfile: $notifyProfile, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages
    with TableInfo<$MessagesTable, MessageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _tsMeta = const VerificationMeta('ts');
  @override
  late final GeneratedColumn<int> ts = GeneratedColumn<int>(
    'ts',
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
  static const VerificationMeta _hopsMeta = const VerificationMeta('hops');
  @override
  late final GeneratedColumn<int> hops = GeneratedColumn<int>(
    'hops',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canResendMeta = const VerificationMeta(
    'canResend',
  );
  @override
  late final GeneratedColumn<bool> canResend = GeneratedColumn<bool>(
    'can_resend',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("can_resend" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _echoesMeta = const VerificationMeta('echoes');
  @override
  late final GeneratedColumn<int> echoes = GeneratedColumn<int>(
    'echoes',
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
  static const VerificationMeta _txtTypeMeta = const VerificationMeta(
    'txtType',
  );
  @override
  late final GeneratedColumn<int> txtType = GeneratedColumn<int>(
    'txt_type',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  static const VerificationMeta _rssiMeta = const VerificationMeta('rssi');
  @override
  late final GeneratedColumn<int> rssi = GeneratedColumn<int>(
    'rssi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationId,
    seq,
    body,
    ts,
    own,
    sender,
    deliveryStatus,
    hops,
    canResend,
    echoes,
    snr,
    hashSize,
    region,
    packetHash,
    txtType,
    deliveryAttempt,
    deliveryMaxAttempts,
    deliveryPath,
    deliveryHashSize,
    echoState,
    autoResent,
    rssi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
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
    if (data.containsKey('delivery_status')) {
      context.handle(
        _deliveryStatusMeta,
        deliveryStatus.isAcceptableOrUnknown(
          data['delivery_status']!,
          _deliveryStatusMeta,
        ),
      );
    }
    if (data.containsKey('hops')) {
      context.handle(
        _hopsMeta,
        hops.isAcceptableOrUnknown(data['hops']!, _hopsMeta),
      );
    }
    if (data.containsKey('can_resend')) {
      context.handle(
        _canResendMeta,
        canResend.isAcceptableOrUnknown(data['can_resend']!, _canResendMeta),
      );
    }
    if (data.containsKey('echoes')) {
      context.handle(
        _echoesMeta,
        echoes.isAcceptableOrUnknown(data['echoes']!, _echoesMeta),
      );
    }
    if (data.containsKey('snr')) {
      context.handle(
        _snrMeta,
        snr.isAcceptableOrUnknown(data['snr']!, _snrMeta),
      );
    }
    if (data.containsKey('hash_size')) {
      context.handle(
        _hashSizeMeta,
        hashSize.isAcceptableOrUnknown(data['hash_size']!, _hashSizeMeta),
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
    if (data.containsKey('txt_type')) {
      context.handle(
        _txtTypeMeta,
        txtType.isAcceptableOrUnknown(data['txt_type']!, _txtTypeMeta),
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
    if (data.containsKey('rssi')) {
      context.handle(
        _rssiMeta,
        rssi.isAcceptableOrUnknown(data['rssi']!, _rssiMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      ts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ts'],
      )!,
      own: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}own'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      ),
      deliveryStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_status'],
      ),
      hops: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hops'],
      ),
      canResend: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}can_resend'],
      )!,
      echoes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}echoes'],
      ),
      snr: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}snr'],
      ),
      hashSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hash_size'],
      ),
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      ),
      packetHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}packet_hash'],
      ),
      txtType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}txt_type'],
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
      rssi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rssi'],
      ),
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class MessageRow extends DataClass implements Insertable<MessageRow> {
  /// `cm:<n>` or `dm:<n>`
  final String id;
  final String conversationId;

  /// The numeric part of the id: orders messages with the same timestamp.
  final int seq;
  final String body;
  final int ts;
  final bool own;
  final String? sender;
  final String? deliveryStatus;
  final int? hops;

  /// Own channel message whose packet the server can send again (schema 2).
  final bool canResend;

  /// Copies heard of a channel message (schema 2).
  final int? echoes;
  final double? snr;

  /// Bytes per hop of the path, 1 to 3.
  final int? hashSize;
  final String? region;
  final String? packetHash;

  /// 0 plain, 2 room post, 3 a remote CLI command (shown verbatim).
  final int? txtType;

  /// Own direct messages: the attempt that was delivered, of how many, and
  /// the route it took.
  final int? deliveryAttempt;
  final int? deliveryMaxAttempts;
  final String? deliveryPath;
  final int? deliveryHashSize;
  final String? echoState;
  final bool autoResent;
  final int? rssi;
  const MessageRow({
    required this.id,
    required this.conversationId,
    required this.seq,
    required this.body,
    required this.ts,
    required this.own,
    this.sender,
    this.deliveryStatus,
    this.hops,
    required this.canResend,
    this.echoes,
    this.snr,
    this.hashSize,
    this.region,
    this.packetHash,
    this.txtType,
    this.deliveryAttempt,
    this.deliveryMaxAttempts,
    this.deliveryPath,
    this.deliveryHashSize,
    this.echoState,
    required this.autoResent,
    this.rssi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    map['seq'] = Variable<int>(seq);
    map['body'] = Variable<String>(body);
    map['ts'] = Variable<int>(ts);
    map['own'] = Variable<bool>(own);
    if (!nullToAbsent || sender != null) {
      map['sender'] = Variable<String>(sender);
    }
    if (!nullToAbsent || deliveryStatus != null) {
      map['delivery_status'] = Variable<String>(deliveryStatus);
    }
    if (!nullToAbsent || hops != null) {
      map['hops'] = Variable<int>(hops);
    }
    map['can_resend'] = Variable<bool>(canResend);
    if (!nullToAbsent || echoes != null) {
      map['echoes'] = Variable<int>(echoes);
    }
    if (!nullToAbsent || snr != null) {
      map['snr'] = Variable<double>(snr);
    }
    if (!nullToAbsent || hashSize != null) {
      map['hash_size'] = Variable<int>(hashSize);
    }
    if (!nullToAbsent || region != null) {
      map['region'] = Variable<String>(region);
    }
    if (!nullToAbsent || packetHash != null) {
      map['packet_hash'] = Variable<String>(packetHash);
    }
    if (!nullToAbsent || txtType != null) {
      map['txt_type'] = Variable<int>(txtType);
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
    if (!nullToAbsent || rssi != null) {
      map['rssi'] = Variable<int>(rssi);
    }
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      seq: Value(seq),
      body: Value(body),
      ts: Value(ts),
      own: Value(own),
      sender: sender == null && nullToAbsent
          ? const Value.absent()
          : Value(sender),
      deliveryStatus: deliveryStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveryStatus),
      hops: hops == null && nullToAbsent ? const Value.absent() : Value(hops),
      canResend: Value(canResend),
      echoes: echoes == null && nullToAbsent
          ? const Value.absent()
          : Value(echoes),
      snr: snr == null && nullToAbsent ? const Value.absent() : Value(snr),
      hashSize: hashSize == null && nullToAbsent
          ? const Value.absent()
          : Value(hashSize),
      region: region == null && nullToAbsent
          ? const Value.absent()
          : Value(region),
      packetHash: packetHash == null && nullToAbsent
          ? const Value.absent()
          : Value(packetHash),
      txtType: txtType == null && nullToAbsent
          ? const Value.absent()
          : Value(txtType),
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
      rssi: rssi == null && nullToAbsent ? const Value.absent() : Value(rssi),
    );
  }

  factory MessageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageRow(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      seq: serializer.fromJson<int>(json['seq']),
      body: serializer.fromJson<String>(json['body']),
      ts: serializer.fromJson<int>(json['ts']),
      own: serializer.fromJson<bool>(json['own']),
      sender: serializer.fromJson<String?>(json['sender']),
      deliveryStatus: serializer.fromJson<String?>(json['deliveryStatus']),
      hops: serializer.fromJson<int?>(json['hops']),
      canResend: serializer.fromJson<bool>(json['canResend']),
      echoes: serializer.fromJson<int?>(json['echoes']),
      snr: serializer.fromJson<double?>(json['snr']),
      hashSize: serializer.fromJson<int?>(json['hashSize']),
      region: serializer.fromJson<String?>(json['region']),
      packetHash: serializer.fromJson<String?>(json['packetHash']),
      txtType: serializer.fromJson<int?>(json['txtType']),
      deliveryAttempt: serializer.fromJson<int?>(json['deliveryAttempt']),
      deliveryMaxAttempts: serializer.fromJson<int?>(
        json['deliveryMaxAttempts'],
      ),
      deliveryPath: serializer.fromJson<String?>(json['deliveryPath']),
      deliveryHashSize: serializer.fromJson<int?>(json['deliveryHashSize']),
      echoState: serializer.fromJson<String?>(json['echoState']),
      autoResent: serializer.fromJson<bool>(json['autoResent']),
      rssi: serializer.fromJson<int?>(json['rssi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'seq': serializer.toJson<int>(seq),
      'body': serializer.toJson<String>(body),
      'ts': serializer.toJson<int>(ts),
      'own': serializer.toJson<bool>(own),
      'sender': serializer.toJson<String?>(sender),
      'deliveryStatus': serializer.toJson<String?>(deliveryStatus),
      'hops': serializer.toJson<int?>(hops),
      'canResend': serializer.toJson<bool>(canResend),
      'echoes': serializer.toJson<int?>(echoes),
      'snr': serializer.toJson<double?>(snr),
      'hashSize': serializer.toJson<int?>(hashSize),
      'region': serializer.toJson<String?>(region),
      'packetHash': serializer.toJson<String?>(packetHash),
      'txtType': serializer.toJson<int?>(txtType),
      'deliveryAttempt': serializer.toJson<int?>(deliveryAttempt),
      'deliveryMaxAttempts': serializer.toJson<int?>(deliveryMaxAttempts),
      'deliveryPath': serializer.toJson<String?>(deliveryPath),
      'deliveryHashSize': serializer.toJson<int?>(deliveryHashSize),
      'echoState': serializer.toJson<String?>(echoState),
      'autoResent': serializer.toJson<bool>(autoResent),
      'rssi': serializer.toJson<int?>(rssi),
    };
  }

  MessageRow copyWith({
    String? id,
    String? conversationId,
    int? seq,
    String? body,
    int? ts,
    bool? own,
    Value<String?> sender = const Value.absent(),
    Value<String?> deliveryStatus = const Value.absent(),
    Value<int?> hops = const Value.absent(),
    bool? canResend,
    Value<int?> echoes = const Value.absent(),
    Value<double?> snr = const Value.absent(),
    Value<int?> hashSize = const Value.absent(),
    Value<String?> region = const Value.absent(),
    Value<String?> packetHash = const Value.absent(),
    Value<int?> txtType = const Value.absent(),
    Value<int?> deliveryAttempt = const Value.absent(),
    Value<int?> deliveryMaxAttempts = const Value.absent(),
    Value<String?> deliveryPath = const Value.absent(),
    Value<int?> deliveryHashSize = const Value.absent(),
    Value<String?> echoState = const Value.absent(),
    bool? autoResent,
    Value<int?> rssi = const Value.absent(),
  }) => MessageRow(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    seq: seq ?? this.seq,
    body: body ?? this.body,
    ts: ts ?? this.ts,
    own: own ?? this.own,
    sender: sender.present ? sender.value : this.sender,
    deliveryStatus: deliveryStatus.present
        ? deliveryStatus.value
        : this.deliveryStatus,
    hops: hops.present ? hops.value : this.hops,
    canResend: canResend ?? this.canResend,
    echoes: echoes.present ? echoes.value : this.echoes,
    snr: snr.present ? snr.value : this.snr,
    hashSize: hashSize.present ? hashSize.value : this.hashSize,
    region: region.present ? region.value : this.region,
    packetHash: packetHash.present ? packetHash.value : this.packetHash,
    txtType: txtType.present ? txtType.value : this.txtType,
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
    rssi: rssi.present ? rssi.value : this.rssi,
  );
  MessageRow copyWithCompanion(MessagesCompanion data) {
    return MessageRow(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      seq: data.seq.present ? data.seq.value : this.seq,
      body: data.body.present ? data.body.value : this.body,
      ts: data.ts.present ? data.ts.value : this.ts,
      own: data.own.present ? data.own.value : this.own,
      sender: data.sender.present ? data.sender.value : this.sender,
      deliveryStatus: data.deliveryStatus.present
          ? data.deliveryStatus.value
          : this.deliveryStatus,
      hops: data.hops.present ? data.hops.value : this.hops,
      canResend: data.canResend.present ? data.canResend.value : this.canResend,
      echoes: data.echoes.present ? data.echoes.value : this.echoes,
      snr: data.snr.present ? data.snr.value : this.snr,
      hashSize: data.hashSize.present ? data.hashSize.value : this.hashSize,
      region: data.region.present ? data.region.value : this.region,
      packetHash: data.packetHash.present
          ? data.packetHash.value
          : this.packetHash,
      txtType: data.txtType.present ? data.txtType.value : this.txtType,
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
      rssi: data.rssi.present ? data.rssi.value : this.rssi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageRow(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('seq: $seq, ')
          ..write('body: $body, ')
          ..write('ts: $ts, ')
          ..write('own: $own, ')
          ..write('sender: $sender, ')
          ..write('deliveryStatus: $deliveryStatus, ')
          ..write('hops: $hops, ')
          ..write('canResend: $canResend, ')
          ..write('echoes: $echoes, ')
          ..write('snr: $snr, ')
          ..write('hashSize: $hashSize, ')
          ..write('region: $region, ')
          ..write('packetHash: $packetHash, ')
          ..write('txtType: $txtType, ')
          ..write('deliveryAttempt: $deliveryAttempt, ')
          ..write('deliveryMaxAttempts: $deliveryMaxAttempts, ')
          ..write('deliveryPath: $deliveryPath, ')
          ..write('deliveryHashSize: $deliveryHashSize, ')
          ..write('echoState: $echoState, ')
          ..write('autoResent: $autoResent, ')
          ..write('rssi: $rssi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    conversationId,
    seq,
    body,
    ts,
    own,
    sender,
    deliveryStatus,
    hops,
    canResend,
    echoes,
    snr,
    hashSize,
    region,
    packetHash,
    txtType,
    deliveryAttempt,
    deliveryMaxAttempts,
    deliveryPath,
    deliveryHashSize,
    echoState,
    autoResent,
    rssi,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageRow &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.seq == this.seq &&
          other.body == this.body &&
          other.ts == this.ts &&
          other.own == this.own &&
          other.sender == this.sender &&
          other.deliveryStatus == this.deliveryStatus &&
          other.hops == this.hops &&
          other.canResend == this.canResend &&
          other.echoes == this.echoes &&
          other.snr == this.snr &&
          other.hashSize == this.hashSize &&
          other.region == this.region &&
          other.packetHash == this.packetHash &&
          other.txtType == this.txtType &&
          other.deliveryAttempt == this.deliveryAttempt &&
          other.deliveryMaxAttempts == this.deliveryMaxAttempts &&
          other.deliveryPath == this.deliveryPath &&
          other.deliveryHashSize == this.deliveryHashSize &&
          other.echoState == this.echoState &&
          other.autoResent == this.autoResent &&
          other.rssi == this.rssi);
}

class MessagesCompanion extends UpdateCompanion<MessageRow> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<int> seq;
  final Value<String> body;
  final Value<int> ts;
  final Value<bool> own;
  final Value<String?> sender;
  final Value<String?> deliveryStatus;
  final Value<int?> hops;
  final Value<bool> canResend;
  final Value<int?> echoes;
  final Value<double?> snr;
  final Value<int?> hashSize;
  final Value<String?> region;
  final Value<String?> packetHash;
  final Value<int?> txtType;
  final Value<int?> deliveryAttempt;
  final Value<int?> deliveryMaxAttempts;
  final Value<String?> deliveryPath;
  final Value<int?> deliveryHashSize;
  final Value<String?> echoState;
  final Value<bool> autoResent;
  final Value<int?> rssi;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.seq = const Value.absent(),
    this.body = const Value.absent(),
    this.ts = const Value.absent(),
    this.own = const Value.absent(),
    this.sender = const Value.absent(),
    this.deliveryStatus = const Value.absent(),
    this.hops = const Value.absent(),
    this.canResend = const Value.absent(),
    this.echoes = const Value.absent(),
    this.snr = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.region = const Value.absent(),
    this.packetHash = const Value.absent(),
    this.txtType = const Value.absent(),
    this.deliveryAttempt = const Value.absent(),
    this.deliveryMaxAttempts = const Value.absent(),
    this.deliveryPath = const Value.absent(),
    this.deliveryHashSize = const Value.absent(),
    this.echoState = const Value.absent(),
    this.autoResent = const Value.absent(),
    this.rssi = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required String conversationId,
    required int seq,
    required String body,
    required int ts,
    this.own = const Value.absent(),
    this.sender = const Value.absent(),
    this.deliveryStatus = const Value.absent(),
    this.hops = const Value.absent(),
    this.canResend = const Value.absent(),
    this.echoes = const Value.absent(),
    this.snr = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.region = const Value.absent(),
    this.packetHash = const Value.absent(),
    this.txtType = const Value.absent(),
    this.deliveryAttempt = const Value.absent(),
    this.deliveryMaxAttempts = const Value.absent(),
    this.deliveryPath = const Value.absent(),
    this.deliveryHashSize = const Value.absent(),
    this.echoState = const Value.absent(),
    this.autoResent = const Value.absent(),
    this.rssi = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       seq = Value(seq),
       body = Value(body),
       ts = Value(ts);
  static Insertable<MessageRow> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<int>? seq,
    Expression<String>? body,
    Expression<int>? ts,
    Expression<bool>? own,
    Expression<String>? sender,
    Expression<String>? deliveryStatus,
    Expression<int>? hops,
    Expression<bool>? canResend,
    Expression<int>? echoes,
    Expression<double>? snr,
    Expression<int>? hashSize,
    Expression<String>? region,
    Expression<String>? packetHash,
    Expression<int>? txtType,
    Expression<int>? deliveryAttempt,
    Expression<int>? deliveryMaxAttempts,
    Expression<String>? deliveryPath,
    Expression<int>? deliveryHashSize,
    Expression<String>? echoState,
    Expression<bool>? autoResent,
    Expression<int>? rssi,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (seq != null) 'seq': seq,
      if (body != null) 'body': body,
      if (ts != null) 'ts': ts,
      if (own != null) 'own': own,
      if (sender != null) 'sender': sender,
      if (deliveryStatus != null) 'delivery_status': deliveryStatus,
      if (hops != null) 'hops': hops,
      if (canResend != null) 'can_resend': canResend,
      if (echoes != null) 'echoes': echoes,
      if (snr != null) 'snr': snr,
      if (hashSize != null) 'hash_size': hashSize,
      if (region != null) 'region': region,
      if (packetHash != null) 'packet_hash': packetHash,
      if (txtType != null) 'txt_type': txtType,
      if (deliveryAttempt != null) 'delivery_attempt': deliveryAttempt,
      if (deliveryMaxAttempts != null)
        'delivery_max_attempts': deliveryMaxAttempts,
      if (deliveryPath != null) 'delivery_path': deliveryPath,
      if (deliveryHashSize != null) 'delivery_hash_size': deliveryHashSize,
      if (echoState != null) 'echo_state': echoState,
      if (autoResent != null) 'auto_resent': autoResent,
      if (rssi != null) 'rssi': rssi,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<int>? seq,
    Value<String>? body,
    Value<int>? ts,
    Value<bool>? own,
    Value<String?>? sender,
    Value<String?>? deliveryStatus,
    Value<int?>? hops,
    Value<bool>? canResend,
    Value<int?>? echoes,
    Value<double?>? snr,
    Value<int?>? hashSize,
    Value<String?>? region,
    Value<String?>? packetHash,
    Value<int?>? txtType,
    Value<int?>? deliveryAttempt,
    Value<int?>? deliveryMaxAttempts,
    Value<String?>? deliveryPath,
    Value<int?>? deliveryHashSize,
    Value<String?>? echoState,
    Value<bool>? autoResent,
    Value<int?>? rssi,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      seq: seq ?? this.seq,
      body: body ?? this.body,
      ts: ts ?? this.ts,
      own: own ?? this.own,
      sender: sender ?? this.sender,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      hops: hops ?? this.hops,
      canResend: canResend ?? this.canResend,
      echoes: echoes ?? this.echoes,
      snr: snr ?? this.snr,
      hashSize: hashSize ?? this.hashSize,
      region: region ?? this.region,
      packetHash: packetHash ?? this.packetHash,
      txtType: txtType ?? this.txtType,
      deliveryAttempt: deliveryAttempt ?? this.deliveryAttempt,
      deliveryMaxAttempts: deliveryMaxAttempts ?? this.deliveryMaxAttempts,
      deliveryPath: deliveryPath ?? this.deliveryPath,
      deliveryHashSize: deliveryHashSize ?? this.deliveryHashSize,
      echoState: echoState ?? this.echoState,
      autoResent: autoResent ?? this.autoResent,
      rssi: rssi ?? this.rssi,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (ts.present) {
      map['ts'] = Variable<int>(ts.value);
    }
    if (own.present) {
      map['own'] = Variable<bool>(own.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (deliveryStatus.present) {
      map['delivery_status'] = Variable<String>(deliveryStatus.value);
    }
    if (hops.present) {
      map['hops'] = Variable<int>(hops.value);
    }
    if (canResend.present) {
      map['can_resend'] = Variable<bool>(canResend.value);
    }
    if (echoes.present) {
      map['echoes'] = Variable<int>(echoes.value);
    }
    if (snr.present) {
      map['snr'] = Variable<double>(snr.value);
    }
    if (hashSize.present) {
      map['hash_size'] = Variable<int>(hashSize.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (packetHash.present) {
      map['packet_hash'] = Variable<String>(packetHash.value);
    }
    if (txtType.present) {
      map['txt_type'] = Variable<int>(txtType.value);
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
    if (rssi.present) {
      map['rssi'] = Variable<int>(rssi.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('seq: $seq, ')
          ..write('body: $body, ')
          ..write('ts: $ts, ')
          ..write('own: $own, ')
          ..write('sender: $sender, ')
          ..write('deliveryStatus: $deliveryStatus, ')
          ..write('hops: $hops, ')
          ..write('canResend: $canResend, ')
          ..write('echoes: $echoes, ')
          ..write('snr: $snr, ')
          ..write('hashSize: $hashSize, ')
          ..write('region: $region, ')
          ..write('packetHash: $packetHash, ')
          ..write('txtType: $txtType, ')
          ..write('deliveryAttempt: $deliveryAttempt, ')
          ..write('deliveryMaxAttempts: $deliveryMaxAttempts, ')
          ..write('deliveryPath: $deliveryPath, ')
          ..write('deliveryHashSize: $deliveryHashSize, ')
          ..write('echoState: $echoState, ')
          ..write('autoResent: $autoResent, ')
          ..write('rssi: $rssi, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateData> instance, {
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
  SyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateData(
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
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateData extends DataClass implements Insertable<SyncStateData> {
  final String key;
  final String? value;
  const SyncStateData({required this.key, this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      key: Value(key),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
    );
  }

  factory SyncStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateData(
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

  SyncStateData copyWith({
    String? key,
    Value<String?> value = const Value.absent(),
  }) => SyncStateData(
    key: key ?? this.key,
    value: value.present ? value.value : this.value,
  );
  SyncStateData copyWithCompanion(SyncStateCompanion data) {
    return SyncStateData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateData(')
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
      (other is SyncStateData &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateData> {
  final Value<String> key;
  final Value<String?> value;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String key,
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<SyncStateData> custom({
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

  SyncStateCompanion copyWith({
    Value<String>? key,
    Value<String?>? value,
    Value<int>? rowid,
  }) {
    return SyncStateCompanion(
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
    return (StringBuffer('SyncStateCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxItemsTable extends OutboxItems
    with TableInfo<$OutboxItemsTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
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
    conversationId,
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
    Insertable<OutboxRow> instance, {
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
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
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
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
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
  $OutboxItemsTable createAlias(String alias) {
    return $OutboxItemsTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  /// The send's client_id (a random UUID): repeating it never transmits twice.
  final String clientId;
  final String conversationId;
  final String body;

  /// Unix milliseconds of the first attempt.
  final int createdAt;

  /// sending: being tried with this id (safe to repeat); unknown: the radio
  /// did not answer or refused, it may be on air (only the user decides to
  /// send again, with a new id); failed: surely not sent ([error] says why).
  final String state;
  final String? error;
  const OutboxRow({
    required this.clientId,
    required this.conversationId,
    required this.body,
    required this.createdAt,
    required this.state,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_id'] = Variable<String>(clientId);
    map['conversation_id'] = Variable<String>(conversationId);
    map['body'] = Variable<String>(body);
    map['created_at'] = Variable<int>(createdAt);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  OutboxItemsCompanion toCompanion(bool nullToAbsent) {
    return OutboxItemsCompanion(
      clientId: Value(clientId),
      conversationId: Value(conversationId),
      body: Value(body),
      createdAt: Value(createdAt),
      state: Value(state),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      clientId: serializer.fromJson<String>(json['clientId']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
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
      'conversationId': serializer.toJson<String>(conversationId),
      'body': serializer.toJson<String>(body),
      'createdAt': serializer.toJson<int>(createdAt),
      'state': serializer.toJson<String>(state),
      'error': serializer.toJson<String?>(error),
    };
  }

  OutboxRow copyWith({
    String? clientId,
    String? conversationId,
    String? body,
    int? createdAt,
    String? state,
    Value<String?> error = const Value.absent(),
  }) => OutboxRow(
    clientId: clientId ?? this.clientId,
    conversationId: conversationId ?? this.conversationId,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    state: state ?? this.state,
    error: error.present ? error.value : this.error,
  );
  OutboxRow copyWithCompanion(OutboxItemsCompanion data) {
    return OutboxRow(
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      body: data.body.present ? data.body.value : this.body,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      state: data.state.present ? data.state.value : this.state,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('clientId: $clientId, ')
          ..write('conversationId: $conversationId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(clientId, conversationId, body, createdAt, state, error);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.clientId == this.clientId &&
          other.conversationId == this.conversationId &&
          other.body == this.body &&
          other.createdAt == this.createdAt &&
          other.state == this.state &&
          other.error == this.error);
}

class OutboxItemsCompanion extends UpdateCompanion<OutboxRow> {
  final Value<String> clientId;
  final Value<String> conversationId;
  final Value<String> body;
  final Value<int> createdAt;
  final Value<String> state;
  final Value<String?> error;
  final Value<int> rowid;
  const OutboxItemsCompanion({
    this.clientId = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.body = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.state = const Value.absent(),
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxItemsCompanion.insert({
    required String clientId,
    required String conversationId,
    required String body,
    required int createdAt,
    required String state,
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientId = Value(clientId),
       conversationId = Value(conversationId),
       body = Value(body),
       createdAt = Value(createdAt),
       state = Value(state);
  static Insertable<OutboxRow> custom({
    Expression<String>? clientId,
    Expression<String>? conversationId,
    Expression<String>? body,
    Expression<int>? createdAt,
    Expression<String>? state,
    Expression<String>? error,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientId != null) 'client_id': clientId,
      if (conversationId != null) 'conversation_id': conversationId,
      if (body != null) 'body': body,
      if (createdAt != null) 'created_at': createdAt,
      if (state != null) 'state': state,
      if (error != null) 'error': error,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxItemsCompanion copyWith({
    Value<String>? clientId,
    Value<String>? conversationId,
    Value<String>? body,
    Value<int>? createdAt,
    Value<String>? state,
    Value<String?>? error,
    Value<int>? rowid,
  }) {
    return OutboxItemsCompanion(
      clientId: clientId ?? this.clientId,
      conversationId: conversationId ?? this.conversationId,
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
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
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
    return (StringBuffer('OutboxItemsCompanion(')
          ..write('clientId: $clientId, ')
          ..write('conversationId: $conversationId, ')
          ..write('body: $body, ')
          ..write('createdAt: $createdAt, ')
          ..write('state: $state, ')
          ..write('error: $error, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactsTable extends Contacts
    with TableInfo<$ContactsTable, ContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _outPathLenMeta = const VerificationMeta(
    'outPathLen',
  );
  @override
  late final GeneratedColumn<int> outPathLen = GeneratedColumn<int>(
    'out_path_len',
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
    defaultValue: const Constant(false),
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conversationMeta = const VerificationMeta(
    'conversation',
  );
  @override
  late final GeneratedColumn<String> conversation = GeneratedColumn<String>(
    'conversation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    publicKey,
    name,
    type,
    flags,
    lastSeen,
    lastAdvert,
    firstSeen,
    lat,
    lon,
    path,
    outPathLen,
    hashSize,
    onDevice,
    pending,
    blocked,
    ignored,
    isProtected,
    noAutoFlood,
    source,
    conversation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContactRow> instance, {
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
    if (data.containsKey('last_seen')) {
      context.handle(
        _lastSeenMeta,
        lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta),
      );
    }
    if (data.containsKey('last_advert')) {
      context.handle(
        _lastAdvertMeta,
        lastAdvert.isAcceptableOrUnknown(data['last_advert']!, _lastAdvertMeta),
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
    if (data.containsKey('out_path_len')) {
      context.handle(
        _outPathLenMeta,
        outPathLen.isAcceptableOrUnknown(
          data['out_path_len']!,
          _outPathLenMeta,
        ),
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
    if (data.containsKey('pending')) {
      context.handle(
        _pendingMeta,
        pending.isAcceptableOrUnknown(data['pending']!, _pendingMeta),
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
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('conversation')) {
      context.handle(
        _conversationMeta,
        conversation.isAcceptableOrUnknown(
          data['conversation']!,
          _conversationMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publicKey};
  @override
  ContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactRow(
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
      lastSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen'],
      ),
      lastAdvert: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_advert'],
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
      outPathLen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}out_path_len'],
      ),
      hashSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hash_size'],
      ),
      onDevice: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}on_device'],
      )!,
      pending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pending'],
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
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      conversation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation'],
      ),
    );
  }

  @override
  $ContactsTable createAlias(String alias) {
    return $ContactsTable(attachedDatabase, alias);
  }
}

class ContactRow extends DataClass implements Insertable<ContactRow> {
  final String publicKey;
  final String name;
  final int type;
  final int flags;
  final int? lastSeen;
  final int? lastAdvert;
  final int? firstSeen;
  final double? lat;
  final double? lon;
  final String? path;
  final int? outPathLen;
  final int? hashSize;
  final bool onDevice;
  final bool pending;
  final bool blocked;
  final bool ignored;
  final bool isProtected;
  final bool noAutoFlood;
  final String? source;
  final String? conversation;
  const ContactRow({
    required this.publicKey,
    required this.name,
    required this.type,
    required this.flags,
    this.lastSeen,
    this.lastAdvert,
    this.firstSeen,
    this.lat,
    this.lon,
    this.path,
    this.outPathLen,
    this.hashSize,
    required this.onDevice,
    required this.pending,
    required this.blocked,
    required this.ignored,
    required this.isProtected,
    required this.noAutoFlood,
    this.source,
    this.conversation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['public_key'] = Variable<String>(publicKey);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<int>(type);
    map['flags'] = Variable<int>(flags);
    if (!nullToAbsent || lastSeen != null) {
      map['last_seen'] = Variable<int>(lastSeen);
    }
    if (!nullToAbsent || lastAdvert != null) {
      map['last_advert'] = Variable<int>(lastAdvert);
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
    if (!nullToAbsent || outPathLen != null) {
      map['out_path_len'] = Variable<int>(outPathLen);
    }
    if (!nullToAbsent || hashSize != null) {
      map['hash_size'] = Variable<int>(hashSize);
    }
    map['on_device'] = Variable<bool>(onDevice);
    map['pending'] = Variable<bool>(pending);
    map['blocked'] = Variable<bool>(blocked);
    map['ignored'] = Variable<bool>(ignored);
    map['protected'] = Variable<bool>(isProtected);
    map['no_auto_flood'] = Variable<bool>(noAutoFlood);
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || conversation != null) {
      map['conversation'] = Variable<String>(conversation);
    }
    return map;
  }

  ContactsCompanion toCompanion(bool nullToAbsent) {
    return ContactsCompanion(
      publicKey: Value(publicKey),
      name: Value(name),
      type: Value(type),
      flags: Value(flags),
      lastSeen: lastSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSeen),
      lastAdvert: lastAdvert == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAdvert),
      firstSeen: firstSeen == null && nullToAbsent
          ? const Value.absent()
          : Value(firstSeen),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lon: lon == null && nullToAbsent ? const Value.absent() : Value(lon),
      path: path == null && nullToAbsent ? const Value.absent() : Value(path),
      outPathLen: outPathLen == null && nullToAbsent
          ? const Value.absent()
          : Value(outPathLen),
      hashSize: hashSize == null && nullToAbsent
          ? const Value.absent()
          : Value(hashSize),
      onDevice: Value(onDevice),
      pending: Value(pending),
      blocked: Value(blocked),
      ignored: Value(ignored),
      isProtected: Value(isProtected),
      noAutoFlood: Value(noAutoFlood),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      conversation: conversation == null && nullToAbsent
          ? const Value.absent()
          : Value(conversation),
    );
  }

  factory ContactRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactRow(
      publicKey: serializer.fromJson<String>(json['publicKey']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<int>(json['type']),
      flags: serializer.fromJson<int>(json['flags']),
      lastSeen: serializer.fromJson<int?>(json['lastSeen']),
      lastAdvert: serializer.fromJson<int?>(json['lastAdvert']),
      firstSeen: serializer.fromJson<int?>(json['firstSeen']),
      lat: serializer.fromJson<double?>(json['lat']),
      lon: serializer.fromJson<double?>(json['lon']),
      path: serializer.fromJson<String?>(json['path']),
      outPathLen: serializer.fromJson<int?>(json['outPathLen']),
      hashSize: serializer.fromJson<int?>(json['hashSize']),
      onDevice: serializer.fromJson<bool>(json['onDevice']),
      pending: serializer.fromJson<bool>(json['pending']),
      blocked: serializer.fromJson<bool>(json['blocked']),
      ignored: serializer.fromJson<bool>(json['ignored']),
      isProtected: serializer.fromJson<bool>(json['isProtected']),
      noAutoFlood: serializer.fromJson<bool>(json['noAutoFlood']),
      source: serializer.fromJson<String?>(json['source']),
      conversation: serializer.fromJson<String?>(json['conversation']),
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
      'lastSeen': serializer.toJson<int?>(lastSeen),
      'lastAdvert': serializer.toJson<int?>(lastAdvert),
      'firstSeen': serializer.toJson<int?>(firstSeen),
      'lat': serializer.toJson<double?>(lat),
      'lon': serializer.toJson<double?>(lon),
      'path': serializer.toJson<String?>(path),
      'outPathLen': serializer.toJson<int?>(outPathLen),
      'hashSize': serializer.toJson<int?>(hashSize),
      'onDevice': serializer.toJson<bool>(onDevice),
      'pending': serializer.toJson<bool>(pending),
      'blocked': serializer.toJson<bool>(blocked),
      'ignored': serializer.toJson<bool>(ignored),
      'isProtected': serializer.toJson<bool>(isProtected),
      'noAutoFlood': serializer.toJson<bool>(noAutoFlood),
      'source': serializer.toJson<String?>(source),
      'conversation': serializer.toJson<String?>(conversation),
    };
  }

  ContactRow copyWith({
    String? publicKey,
    String? name,
    int? type,
    int? flags,
    Value<int?> lastSeen = const Value.absent(),
    Value<int?> lastAdvert = const Value.absent(),
    Value<int?> firstSeen = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lon = const Value.absent(),
    Value<String?> path = const Value.absent(),
    Value<int?> outPathLen = const Value.absent(),
    Value<int?> hashSize = const Value.absent(),
    bool? onDevice,
    bool? pending,
    bool? blocked,
    bool? ignored,
    bool? isProtected,
    bool? noAutoFlood,
    Value<String?> source = const Value.absent(),
    Value<String?> conversation = const Value.absent(),
  }) => ContactRow(
    publicKey: publicKey ?? this.publicKey,
    name: name ?? this.name,
    type: type ?? this.type,
    flags: flags ?? this.flags,
    lastSeen: lastSeen.present ? lastSeen.value : this.lastSeen,
    lastAdvert: lastAdvert.present ? lastAdvert.value : this.lastAdvert,
    firstSeen: firstSeen.present ? firstSeen.value : this.firstSeen,
    lat: lat.present ? lat.value : this.lat,
    lon: lon.present ? lon.value : this.lon,
    path: path.present ? path.value : this.path,
    outPathLen: outPathLen.present ? outPathLen.value : this.outPathLen,
    hashSize: hashSize.present ? hashSize.value : this.hashSize,
    onDevice: onDevice ?? this.onDevice,
    pending: pending ?? this.pending,
    blocked: blocked ?? this.blocked,
    ignored: ignored ?? this.ignored,
    isProtected: isProtected ?? this.isProtected,
    noAutoFlood: noAutoFlood ?? this.noAutoFlood,
    source: source.present ? source.value : this.source,
    conversation: conversation.present ? conversation.value : this.conversation,
  );
  ContactRow copyWithCompanion(ContactsCompanion data) {
    return ContactRow(
      publicKey: data.publicKey.present ? data.publicKey.value : this.publicKey,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      flags: data.flags.present ? data.flags.value : this.flags,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      lastAdvert: data.lastAdvert.present
          ? data.lastAdvert.value
          : this.lastAdvert,
      firstSeen: data.firstSeen.present ? data.firstSeen.value : this.firstSeen,
      lat: data.lat.present ? data.lat.value : this.lat,
      lon: data.lon.present ? data.lon.value : this.lon,
      path: data.path.present ? data.path.value : this.path,
      outPathLen: data.outPathLen.present
          ? data.outPathLen.value
          : this.outPathLen,
      hashSize: data.hashSize.present ? data.hashSize.value : this.hashSize,
      onDevice: data.onDevice.present ? data.onDevice.value : this.onDevice,
      pending: data.pending.present ? data.pending.value : this.pending,
      blocked: data.blocked.present ? data.blocked.value : this.blocked,
      ignored: data.ignored.present ? data.ignored.value : this.ignored,
      isProtected: data.isProtected.present
          ? data.isProtected.value
          : this.isProtected,
      noAutoFlood: data.noAutoFlood.present
          ? data.noAutoFlood.value
          : this.noAutoFlood,
      source: data.source.present ? data.source.value : this.source,
      conversation: data.conversation.present
          ? data.conversation.value
          : this.conversation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactRow(')
          ..write('publicKey: $publicKey, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('flags: $flags, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('lastAdvert: $lastAdvert, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('path: $path, ')
          ..write('outPathLen: $outPathLen, ')
          ..write('hashSize: $hashSize, ')
          ..write('onDevice: $onDevice, ')
          ..write('pending: $pending, ')
          ..write('blocked: $blocked, ')
          ..write('ignored: $ignored, ')
          ..write('isProtected: $isProtected, ')
          ..write('noAutoFlood: $noAutoFlood, ')
          ..write('source: $source, ')
          ..write('conversation: $conversation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    publicKey,
    name,
    type,
    flags,
    lastSeen,
    lastAdvert,
    firstSeen,
    lat,
    lon,
    path,
    outPathLen,
    hashSize,
    onDevice,
    pending,
    blocked,
    ignored,
    isProtected,
    noAutoFlood,
    source,
    conversation,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactRow &&
          other.publicKey == this.publicKey &&
          other.name == this.name &&
          other.type == this.type &&
          other.flags == this.flags &&
          other.lastSeen == this.lastSeen &&
          other.lastAdvert == this.lastAdvert &&
          other.firstSeen == this.firstSeen &&
          other.lat == this.lat &&
          other.lon == this.lon &&
          other.path == this.path &&
          other.outPathLen == this.outPathLen &&
          other.hashSize == this.hashSize &&
          other.onDevice == this.onDevice &&
          other.pending == this.pending &&
          other.blocked == this.blocked &&
          other.ignored == this.ignored &&
          other.isProtected == this.isProtected &&
          other.noAutoFlood == this.noAutoFlood &&
          other.source == this.source &&
          other.conversation == this.conversation);
}

class ContactsCompanion extends UpdateCompanion<ContactRow> {
  final Value<String> publicKey;
  final Value<String> name;
  final Value<int> type;
  final Value<int> flags;
  final Value<int?> lastSeen;
  final Value<int?> lastAdvert;
  final Value<int?> firstSeen;
  final Value<double?> lat;
  final Value<double?> lon;
  final Value<String?> path;
  final Value<int?> outPathLen;
  final Value<int?> hashSize;
  final Value<bool> onDevice;
  final Value<bool> pending;
  final Value<bool> blocked;
  final Value<bool> ignored;
  final Value<bool> isProtected;
  final Value<bool> noAutoFlood;
  final Value<String?> source;
  final Value<String?> conversation;
  final Value<int> rowid;
  const ContactsCompanion({
    this.publicKey = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.flags = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.lastAdvert = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.path = const Value.absent(),
    this.outPathLen = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.onDevice = const Value.absent(),
    this.pending = const Value.absent(),
    this.blocked = const Value.absent(),
    this.ignored = const Value.absent(),
    this.isProtected = const Value.absent(),
    this.noAutoFlood = const Value.absent(),
    this.source = const Value.absent(),
    this.conversation = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactsCompanion.insert({
    required String publicKey,
    required String name,
    required int type,
    this.flags = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.lastAdvert = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lat = const Value.absent(),
    this.lon = const Value.absent(),
    this.path = const Value.absent(),
    this.outPathLen = const Value.absent(),
    this.hashSize = const Value.absent(),
    this.onDevice = const Value.absent(),
    this.pending = const Value.absent(),
    this.blocked = const Value.absent(),
    this.ignored = const Value.absent(),
    this.isProtected = const Value.absent(),
    this.noAutoFlood = const Value.absent(),
    this.source = const Value.absent(),
    this.conversation = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : publicKey = Value(publicKey),
       name = Value(name),
       type = Value(type);
  static Insertable<ContactRow> custom({
    Expression<String>? publicKey,
    Expression<String>? name,
    Expression<int>? type,
    Expression<int>? flags,
    Expression<int>? lastSeen,
    Expression<int>? lastAdvert,
    Expression<int>? firstSeen,
    Expression<double>? lat,
    Expression<double>? lon,
    Expression<String>? path,
    Expression<int>? outPathLen,
    Expression<int>? hashSize,
    Expression<bool>? onDevice,
    Expression<bool>? pending,
    Expression<bool>? blocked,
    Expression<bool>? ignored,
    Expression<bool>? isProtected,
    Expression<bool>? noAutoFlood,
    Expression<String>? source,
    Expression<String>? conversation,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publicKey != null) 'public_key': publicKey,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (flags != null) 'flags': flags,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (lastAdvert != null) 'last_advert': lastAdvert,
      if (firstSeen != null) 'first_seen': firstSeen,
      if (lat != null) 'lat': lat,
      if (lon != null) 'lon': lon,
      if (path != null) 'path': path,
      if (outPathLen != null) 'out_path_len': outPathLen,
      if (hashSize != null) 'hash_size': hashSize,
      if (onDevice != null) 'on_device': onDevice,
      if (pending != null) 'pending': pending,
      if (blocked != null) 'blocked': blocked,
      if (ignored != null) 'ignored': ignored,
      if (isProtected != null) 'protected': isProtected,
      if (noAutoFlood != null) 'no_auto_flood': noAutoFlood,
      if (source != null) 'source': source,
      if (conversation != null) 'conversation': conversation,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactsCompanion copyWith({
    Value<String>? publicKey,
    Value<String>? name,
    Value<int>? type,
    Value<int>? flags,
    Value<int?>? lastSeen,
    Value<int?>? lastAdvert,
    Value<int?>? firstSeen,
    Value<double?>? lat,
    Value<double?>? lon,
    Value<String?>? path,
    Value<int?>? outPathLen,
    Value<int?>? hashSize,
    Value<bool>? onDevice,
    Value<bool>? pending,
    Value<bool>? blocked,
    Value<bool>? ignored,
    Value<bool>? isProtected,
    Value<bool>? noAutoFlood,
    Value<String?>? source,
    Value<String?>? conversation,
    Value<int>? rowid,
  }) {
    return ContactsCompanion(
      publicKey: publicKey ?? this.publicKey,
      name: name ?? this.name,
      type: type ?? this.type,
      flags: flags ?? this.flags,
      lastSeen: lastSeen ?? this.lastSeen,
      lastAdvert: lastAdvert ?? this.lastAdvert,
      firstSeen: firstSeen ?? this.firstSeen,
      lat: lat ?? this.lat,
      lon: lon ?? this.lon,
      path: path ?? this.path,
      outPathLen: outPathLen ?? this.outPathLen,
      hashSize: hashSize ?? this.hashSize,
      onDevice: onDevice ?? this.onDevice,
      pending: pending ?? this.pending,
      blocked: blocked ?? this.blocked,
      ignored: ignored ?? this.ignored,
      isProtected: isProtected ?? this.isProtected,
      noAutoFlood: noAutoFlood ?? this.noAutoFlood,
      source: source ?? this.source,
      conversation: conversation ?? this.conversation,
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
    if (lastSeen.present) {
      map['last_seen'] = Variable<int>(lastSeen.value);
    }
    if (lastAdvert.present) {
      map['last_advert'] = Variable<int>(lastAdvert.value);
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
    if (outPathLen.present) {
      map['out_path_len'] = Variable<int>(outPathLen.value);
    }
    if (hashSize.present) {
      map['hash_size'] = Variable<int>(hashSize.value);
    }
    if (onDevice.present) {
      map['on_device'] = Variable<bool>(onDevice.value);
    }
    if (pending.present) {
      map['pending'] = Variable<bool>(pending.value);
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
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (conversation.present) {
      map['conversation'] = Variable<String>(conversation.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsCompanion(')
          ..write('publicKey: $publicKey, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('flags: $flags, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('lastAdvert: $lastAdvert, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lat: $lat, ')
          ..write('lon: $lon, ')
          ..write('path: $path, ')
          ..write('outPathLen: $outPathLen, ')
          ..write('hashSize: $hashSize, ')
          ..write('onDevice: $onDevice, ')
          ..write('pending: $pending, ')
          ..write('blocked: $blocked, ')
          ..write('ignored: $ignored, ')
          ..write('isProtected: $isProtected, ')
          ..write('noAutoFlood: $noAutoFlood, ')
          ..write('source: $source, ')
          ..write('conversation: $conversation, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftsTable extends Drafts with TableInfo<$DraftsTable, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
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
  List<GeneratedColumn> get $columns => [conversationId, body, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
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
  Set<GeneratedColumn> get $primaryKey => {conversationId};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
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
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final String conversationId;
  final String body;

  /// Unix milliseconds of the last change.
  final int updatedAt;
  const DraftRow({
    required this.conversationId,
    required this.body,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['conversation_id'] = Variable<String>(conversationId);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      conversationId: Value(conversationId),
      body: Value(body),
      updatedAt: Value(updatedAt),
    );
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      conversationId: serializer.fromJson<String>(json['conversationId']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'conversationId': serializer.toJson<String>(conversationId),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DraftRow copyWith({String? conversationId, String? body, int? updatedAt}) =>
      DraftRow(
        conversationId: conversationId ?? this.conversationId,
        body: body ?? this.body,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  DraftRow copyWithCompanion(DraftsCompanion data) {
    return DraftRow(
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('conversationId: $conversationId, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(conversationId, body, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.conversationId == this.conversationId &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt);
}

class DraftsCompanion extends UpdateCompanion<DraftRow> {
  final Value<String> conversationId;
  final Value<String> body;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DraftsCompanion({
    this.conversationId = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required String conversationId,
    required String body,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : conversationId = Value(conversationId),
       body = Value(body),
       updatedAt = Value(updatedAt);
  static Insertable<DraftRow> custom({
    Expression<String>? conversationId,
    Expression<String>? body,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (conversationId != null) 'conversation_id': conversationId,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<String>? conversationId,
    Value<String>? body,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      conversationId: conversationId ?? this.conversationId,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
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
    return (StringBuffer('DraftsCompanion(')
          ..write('conversationId: $conversationId, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactTelemetryTable extends ContactTelemetry
    with TableInfo<$ContactTelemetryTable, TelemetryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactTelemetryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _lppMeta = const VerificationMeta('lpp');
  @override
  late final GeneratedColumn<String> lpp = GeneratedColumn<String>(
    'lpp',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<int> receivedAt = GeneratedColumn<int>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [publicKey, lpp, receivedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contact_telemetry';
  @override
  VerificationContext validateIntegrity(
    Insertable<TelemetryRow> instance, {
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
    if (data.containsKey('lpp')) {
      context.handle(
        _lppMeta,
        lpp.isAcceptableOrUnknown(data['lpp']!, _lppMeta),
      );
    } else if (isInserting) {
      context.missing(_lppMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publicKey};
  @override
  TelemetryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TelemetryRow(
      publicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key'],
      )!,
      lpp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lpp'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at'],
      )!,
    );
  }

  @override
  $ContactTelemetryTable createAlias(String alias) {
    return $ContactTelemetryTable(attachedDatabase, alias);
  }
}

class TelemetryRow extends DataClass implements Insertable<TelemetryRow> {
  final String publicKey;

  /// The LPP values as JSON ([{channel, type, value}]).
  final String lpp;

  /// Unix milliseconds the answer came.
  final int receivedAt;
  const TelemetryRow({
    required this.publicKey,
    required this.lpp,
    required this.receivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['public_key'] = Variable<String>(publicKey);
    map['lpp'] = Variable<String>(lpp);
    map['received_at'] = Variable<int>(receivedAt);
    return map;
  }

  ContactTelemetryCompanion toCompanion(bool nullToAbsent) {
    return ContactTelemetryCompanion(
      publicKey: Value(publicKey),
      lpp: Value(lpp),
      receivedAt: Value(receivedAt),
    );
  }

  factory TelemetryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TelemetryRow(
      publicKey: serializer.fromJson<String>(json['publicKey']),
      lpp: serializer.fromJson<String>(json['lpp']),
      receivedAt: serializer.fromJson<int>(json['receivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publicKey': serializer.toJson<String>(publicKey),
      'lpp': serializer.toJson<String>(lpp),
      'receivedAt': serializer.toJson<int>(receivedAt),
    };
  }

  TelemetryRow copyWith({String? publicKey, String? lpp, int? receivedAt}) =>
      TelemetryRow(
        publicKey: publicKey ?? this.publicKey,
        lpp: lpp ?? this.lpp,
        receivedAt: receivedAt ?? this.receivedAt,
      );
  TelemetryRow copyWithCompanion(ContactTelemetryCompanion data) {
    return TelemetryRow(
      publicKey: data.publicKey.present ? data.publicKey.value : this.publicKey,
      lpp: data.lpp.present ? data.lpp.value : this.lpp,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TelemetryRow(')
          ..write('publicKey: $publicKey, ')
          ..write('lpp: $lpp, ')
          ..write('receivedAt: $receivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(publicKey, lpp, receivedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TelemetryRow &&
          other.publicKey == this.publicKey &&
          other.lpp == this.lpp &&
          other.receivedAt == this.receivedAt);
}

class ContactTelemetryCompanion extends UpdateCompanion<TelemetryRow> {
  final Value<String> publicKey;
  final Value<String> lpp;
  final Value<int> receivedAt;
  final Value<int> rowid;
  const ContactTelemetryCompanion({
    this.publicKey = const Value.absent(),
    this.lpp = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactTelemetryCompanion.insert({
    required String publicKey,
    required String lpp,
    required int receivedAt,
    this.rowid = const Value.absent(),
  }) : publicKey = Value(publicKey),
       lpp = Value(lpp),
       receivedAt = Value(receivedAt);
  static Insertable<TelemetryRow> custom({
    Expression<String>? publicKey,
    Expression<String>? lpp,
    Expression<int>? receivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publicKey != null) 'public_key': publicKey,
      if (lpp != null) 'lpp': lpp,
      if (receivedAt != null) 'received_at': receivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactTelemetryCompanion copyWith({
    Value<String>? publicKey,
    Value<String>? lpp,
    Value<int>? receivedAt,
    Value<int>? rowid,
  }) {
    return ContactTelemetryCompanion(
      publicKey: publicKey ?? this.publicKey,
      lpp: lpp ?? this.lpp,
      receivedAt: receivedAt ?? this.receivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publicKey.present) {
      map['public_key'] = Variable<String>(publicKey.value);
    }
    if (lpp.present) {
      map['lpp'] = Variable<String>(lpp.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(receivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactTelemetryCompanion(')
          ..write('publicKey: $publicKey, ')
          ..write('lpp: $lpp, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$DataDb extends GeneratedDatabase {
  _$DataDb(QueryExecutor e) : super(e);
  $DataDbManager get managers => $DataDbManager(this);
  late final $ConversationsTable conversations = $ConversationsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $OutboxItemsTable outboxItems = $OutboxItemsTable(this);
  late final $ContactsTable contacts = $ContactsTable(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  late final $ContactTelemetryTable contactTelemetry = $ContactTelemetryTable(
    this,
  );
  late final Index messagesByConversation = Index(
    'messages_by_conversation',
    'CREATE INDEX messages_by_conversation ON messages (conversation_id, ts, seq)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    conversations,
    messages,
    syncState,
    outboxItems,
    contacts,
    drafts,
    contactTelemetry,
    messagesByConversation,
  ];
}

typedef $$ConversationsTableCreateCompanionBuilder =
    ConversationsCompanion Function({
      required String id,
      required String kind,
      required String name,
      Value<int> unreadCount,
      Value<int> attentionCount,
      Value<bool> muted,
      Value<bool> favorite,
      Value<String?> lastMessageId,
      Value<String?> lastText,
      Value<String?> lastSender,
      Value<int?> lastTs,
      Value<int> readTs,
      Value<String?> notifyProfile,
      Value<int> rowid,
    });
typedef $$ConversationsTableUpdateCompanionBuilder =
    ConversationsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> name,
      Value<int> unreadCount,
      Value<int> attentionCount,
      Value<bool> muted,
      Value<bool> favorite,
      Value<String?> lastMessageId,
      Value<String?> lastText,
      Value<String?> lastSender,
      Value<int?> lastTs,
      Value<int> readTs,
      Value<String?> notifyProfile,
      Value<int> rowid,
    });

class $$ConversationsTableFilterComposer
    extends Composer<_$DataDb, $ConversationsTable> {
  $$ConversationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attentionCount => $composableBuilder(
    column: $table.attentionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastMessageId => $composableBuilder(
    column: $table.lastMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastText => $composableBuilder(
    column: $table.lastText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastSender => $composableBuilder(
    column: $table.lastSender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastTs => $composableBuilder(
    column: $table.lastTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readTs => $composableBuilder(
    column: $table.readTs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notifyProfile => $composableBuilder(
    column: $table.notifyProfile,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConversationsTableOrderingComposer
    extends Composer<_$DataDb, $ConversationsTable> {
  $$ConversationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attentionCount => $composableBuilder(
    column: $table.attentionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastMessageId => $composableBuilder(
    column: $table.lastMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastText => $composableBuilder(
    column: $table.lastText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastSender => $composableBuilder(
    column: $table.lastSender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastTs => $composableBuilder(
    column: $table.lastTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readTs => $composableBuilder(
    column: $table.readTs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notifyProfile => $composableBuilder(
    column: $table.notifyProfile,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConversationsTableAnnotationComposer
    extends Composer<_$DataDb, $ConversationsTable> {
  $$ConversationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attentionCount => $composableBuilder(
    column: $table.attentionCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get muted =>
      $composableBuilder(column: $table.muted, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<String> get lastMessageId => $composableBuilder(
    column: $table.lastMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastText =>
      $composableBuilder(column: $table.lastText, builder: (column) => column);

  GeneratedColumn<String> get lastSender => $composableBuilder(
    column: $table.lastSender,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastTs =>
      $composableBuilder(column: $table.lastTs, builder: (column) => column);

  GeneratedColumn<int> get readTs =>
      $composableBuilder(column: $table.readTs, builder: (column) => column);

  GeneratedColumn<String> get notifyProfile => $composableBuilder(
    column: $table.notifyProfile,
    builder: (column) => column,
  );
}

class $$ConversationsTableTableManager
    extends
        RootTableManager<
          _$DataDb,
          $ConversationsTable,
          ConversationRow,
          $$ConversationsTableFilterComposer,
          $$ConversationsTableOrderingComposer,
          $$ConversationsTableAnnotationComposer,
          $$ConversationsTableCreateCompanionBuilder,
          $$ConversationsTableUpdateCompanionBuilder,
          (
            ConversationRow,
            BaseReferences<_$DataDb, $ConversationsTable, ConversationRow>,
          ),
          ConversationRow,
          PrefetchHooks Function()
        > {
  $$ConversationsTableTableManager(_$DataDb db, $ConversationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<int> attentionCount = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<String?> lastMessageId = const Value.absent(),
                Value<String?> lastText = const Value.absent(),
                Value<String?> lastSender = const Value.absent(),
                Value<int?> lastTs = const Value.absent(),
                Value<int> readTs = const Value.absent(),
                Value<String?> notifyProfile = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion(
                id: id,
                kind: kind,
                name: name,
                unreadCount: unreadCount,
                attentionCount: attentionCount,
                muted: muted,
                favorite: favorite,
                lastMessageId: lastMessageId,
                lastText: lastText,
                lastSender: lastSender,
                lastTs: lastTs,
                readTs: readTs,
                notifyProfile: notifyProfile,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String name,
                Value<int> unreadCount = const Value.absent(),
                Value<int> attentionCount = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<String?> lastMessageId = const Value.absent(),
                Value<String?> lastText = const Value.absent(),
                Value<String?> lastSender = const Value.absent(),
                Value<int?> lastTs = const Value.absent(),
                Value<int> readTs = const Value.absent(),
                Value<String?> notifyProfile = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                unreadCount: unreadCount,
                attentionCount: attentionCount,
                muted: muted,
                favorite: favorite,
                lastMessageId: lastMessageId,
                lastText: lastText,
                lastSender: lastSender,
                lastTs: lastTs,
                readTs: readTs,
                notifyProfile: notifyProfile,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConversationsTable, ConversationRow>(table),
                  BaseReferences<
                    _$DataDb,
                    $ConversationsTable,
                    ConversationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$DataDb,
      $ConversationsTable,
      ConversationRow,
      $$ConversationsTableFilterComposer,
      $$ConversationsTableOrderingComposer,
      $$ConversationsTableAnnotationComposer,
      $$ConversationsTableCreateCompanionBuilder,
      $$ConversationsTableUpdateCompanionBuilder,
      (
        ConversationRow,
        BaseReferences<_$DataDb, $ConversationsTable, ConversationRow>,
      ),
      ConversationRow,
      PrefetchHooks Function()
    >;
typedef $$MessagesTableCreateCompanionBuilder = MessagesCompanion Function({
  required String id,
  required String conversationId,
  required int seq,
  required String body,
  required int ts,
  Value<bool> own,
  Value<String?> sender,
  Value<String?> deliveryStatus,
  Value<int?> hops,
  Value<bool> canResend,
  Value<int?> echoes,
  Value<double?> snr,
  Value<int?> hashSize,
  Value<String?> region,
  Value<String?> packetHash,
  Value<int?> txtType,
  Value<int?> deliveryAttempt,
  Value<int?> deliveryMaxAttempts,
  Value<String?> deliveryPath,
  Value<int?> deliveryHashSize,
  Value<String?> echoState,
  Value<bool> autoResent,
  Value<int?> rssi,
  Value<int> rowid,
});
typedef $$MessagesTableUpdateCompanionBuilder = MessagesCompanion Function({
  Value<String> id,
  Value<String> conversationId,
  Value<int> seq,
  Value<String> body,
  Value<int> ts,
  Value<bool> own,
  Value<String?> sender,
  Value<String?> deliveryStatus,
  Value<int?> hops,
  Value<bool> canResend,
  Value<int?> echoes,
  Value<double?> snr,
  Value<int?> hashSize,
  Value<String?> region,
  Value<String?> packetHash,
  Value<int?> txtType,
  Value<int?> deliveryAttempt,
  Value<int?> deliveryMaxAttempts,
  Value<String?> deliveryPath,
  Value<int?> deliveryHashSize,
  Value<String?> echoState,
  Value<bool> autoResent,
  Value<int?> rssi,
  Value<int> rowid,
});

class $$MessagesTableFilterComposer extends Composer<_$DataDb, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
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

  ColumnFilters<bool> get own => $composableBuilder(
    column: $table.own,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hops => $composableBuilder(
    column: $table.hops,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canResend => $composableBuilder(
    column: $table.canResend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get echoes => $composableBuilder(
    column: $table.echoes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get snr => $composableBuilder(
    column: $table.snr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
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

  ColumnFilters<int> get txtType => $composableBuilder(
    column: $table.txtType,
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

  ColumnFilters<int> get rssi => $composableBuilder(
    column: $table.rssi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MessagesTableOrderingComposer
    extends Composer<_$DataDb, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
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

  ColumnOrderings<bool> get own => $composableBuilder(
    column: $table.own,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hops => $composableBuilder(
    column: $table.hops,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canResend => $composableBuilder(
    column: $table.canResend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get echoes => $composableBuilder(
    column: $table.echoes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get snr => $composableBuilder(
    column: $table.snr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hashSize => $composableBuilder(
    column: $table.hashSize,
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

  ColumnOrderings<int> get txtType => $composableBuilder(
    column: $table.txtType,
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

  ColumnOrderings<int> get rssi => $composableBuilder(
    column: $table.rssi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$DataDb, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get ts =>
      $composableBuilder(column: $table.ts, builder: (column) => column);

  GeneratedColumn<bool> get own =>
      $composableBuilder(column: $table.own, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get deliveryStatus => $composableBuilder(
    column: $table.deliveryStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hops =>
      $composableBuilder(column: $table.hops, builder: (column) => column);

  GeneratedColumn<bool> get canResend =>
      $composableBuilder(column: $table.canResend, builder: (column) => column);

  GeneratedColumn<int> get echoes =>
      $composableBuilder(column: $table.echoes, builder: (column) => column);

  GeneratedColumn<double> get snr =>
      $composableBuilder(column: $table.snr, builder: (column) => column);

  GeneratedColumn<int> get hashSize =>
      $composableBuilder(column: $table.hashSize, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get packetHash => $composableBuilder(
    column: $table.packetHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get txtType =>
      $composableBuilder(column: $table.txtType, builder: (column) => column);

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

  GeneratedColumn<int> get rssi =>
      $composableBuilder(column: $table.rssi, builder: (column) => column);
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$DataDb,
          $MessagesTable,
          MessageRow,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (MessageRow, BaseReferences<_$DataDb, $MessagesTable, MessageRow>),
          MessageRow,
          PrefetchHooks Function()
        > {
  $$MessagesTableTableManager(_$DataDb db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> ts = const Value.absent(),
                Value<bool> own = const Value.absent(),
                Value<String?> sender = const Value.absent(),
                Value<String?> deliveryStatus = const Value.absent(),
                Value<int?> hops = const Value.absent(),
                Value<bool> canResend = const Value.absent(),
                Value<int?> echoes = const Value.absent(),
                Value<double?> snr = const Value.absent(),
                Value<int?> hashSize = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<String?> packetHash = const Value.absent(),
                Value<int?> txtType = const Value.absent(),
                Value<int?> deliveryAttempt = const Value.absent(),
                Value<int?> deliveryMaxAttempts = const Value.absent(),
                Value<String?> deliveryPath = const Value.absent(),
                Value<int?> deliveryHashSize = const Value.absent(),
                Value<String?> echoState = const Value.absent(),
                Value<bool> autoResent = const Value.absent(),
                Value<int?> rssi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                conversationId: conversationId,
                seq: seq,
                body: body,
                ts: ts,
                own: own,
                sender: sender,
                deliveryStatus: deliveryStatus,
                hops: hops,
                canResend: canResend,
                echoes: echoes,
                snr: snr,
                hashSize: hashSize,
                region: region,
                packetHash: packetHash,
                txtType: txtType,
                deliveryAttempt: deliveryAttempt,
                deliveryMaxAttempts: deliveryMaxAttempts,
                deliveryPath: deliveryPath,
                deliveryHashSize: deliveryHashSize,
                echoState: echoState,
                autoResent: autoResent,
                rssi: rssi,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                required int seq,
                required String body,
                required int ts,
                Value<bool> own = const Value.absent(),
                Value<String?> sender = const Value.absent(),
                Value<String?> deliveryStatus = const Value.absent(),
                Value<int?> hops = const Value.absent(),
                Value<bool> canResend = const Value.absent(),
                Value<int?> echoes = const Value.absent(),
                Value<double?> snr = const Value.absent(),
                Value<int?> hashSize = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<String?> packetHash = const Value.absent(),
                Value<int?> txtType = const Value.absent(),
                Value<int?> deliveryAttempt = const Value.absent(),
                Value<int?> deliveryMaxAttempts = const Value.absent(),
                Value<String?> deliveryPath = const Value.absent(),
                Value<int?> deliveryHashSize = const Value.absent(),
                Value<String?> echoState = const Value.absent(),
                Value<bool> autoResent = const Value.absent(),
                Value<int?> rssi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                conversationId: conversationId,
                seq: seq,
                body: body,
                ts: ts,
                own: own,
                sender: sender,
                deliveryStatus: deliveryStatus,
                hops: hops,
                canResend: canResend,
                echoes: echoes,
                snr: snr,
                hashSize: hashSize,
                region: region,
                packetHash: packetHash,
                txtType: txtType,
                deliveryAttempt: deliveryAttempt,
                deliveryMaxAttempts: deliveryMaxAttempts,
                deliveryPath: deliveryPath,
                deliveryHashSize: deliveryHashSize,
                echoState: echoState,
                autoResent: autoResent,
                rssi: rssi,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessagesTable, MessageRow>(table),
                  BaseReferences<_$DataDb, $MessagesTable, MessageRow>(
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

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$DataDb,
      $MessagesTable,
      MessageRow,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (MessageRow, BaseReferences<_$DataDb, $MessagesTable, MessageRow>),
      MessageRow,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  required String key,
  Value<String?> value,
  Value<int> rowid,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<String> key,
  Value<String?> value,
  Value<int> rowid,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$DataDb, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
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

class $$SyncStateTableOrderingComposer
    extends Composer<_$DataDb, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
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

class $$SyncStateTableAnnotationComposer
    extends Composer<_$DataDb, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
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

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$DataDb,
          $SyncStateTable,
          SyncStateData,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateData,
            BaseReferences<_$DataDb, $SyncStateTable, SyncStateData>,
          ),
          SyncStateData,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$DataDb db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String?> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            Value<String?> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStateTable, SyncStateData>(table),
                  BaseReferences<_$DataDb, $SyncStateTable, SyncStateData>(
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

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$DataDb,
      $SyncStateTable,
      SyncStateData,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (SyncStateData, BaseReferences<_$DataDb, $SyncStateTable, SyncStateData>),
      SyncStateData,
      PrefetchHooks Function()
    >;
typedef $$OutboxItemsTableCreateCompanionBuilder =
    OutboxItemsCompanion Function({
      required String clientId,
      required String conversationId,
      required String body,
      required int createdAt,
      required String state,
      Value<String?> error,
      Value<int> rowid,
    });
typedef $$OutboxItemsTableUpdateCompanionBuilder =
    OutboxItemsCompanion Function({
      Value<String> clientId,
      Value<String> conversationId,
      Value<String> body,
      Value<int> createdAt,
      Value<String> state,
      Value<String?> error,
      Value<int> rowid,
    });

class $$OutboxItemsTableFilterComposer
    extends Composer<_$DataDb, $OutboxItemsTable> {
  $$OutboxItemsTableFilterComposer({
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

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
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

class $$OutboxItemsTableOrderingComposer
    extends Composer<_$DataDb, $OutboxItemsTable> {
  $$OutboxItemsTableOrderingComposer({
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

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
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

class $$OutboxItemsTableAnnotationComposer
    extends Composer<_$DataDb, $OutboxItemsTable> {
  $$OutboxItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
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

class $$OutboxItemsTableTableManager
    extends
        RootTableManager<
          _$DataDb,
          $OutboxItemsTable,
          OutboxRow,
          $$OutboxItemsTableFilterComposer,
          $$OutboxItemsTableOrderingComposer,
          $$OutboxItemsTableAnnotationComposer,
          $$OutboxItemsTableCreateCompanionBuilder,
          $$OutboxItemsTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$DataDb, $OutboxItemsTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxItemsTableTableManager(_$DataDb db, $OutboxItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientId = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxItemsCompanion(
                clientId: clientId,
                conversationId: conversationId,
                body: body,
                createdAt: createdAt,
                state: state,
                error: error,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientId,
                required String conversationId,
                required String body,
                required int createdAt,
                required String state,
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxItemsCompanion.insert(
                clientId: clientId,
                conversationId: conversationId,
                body: body,
                createdAt: createdAt,
                state: state,
                error: error,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxItemsTable, OutboxRow>(table),
                  BaseReferences<_$DataDb, $OutboxItemsTable, OutboxRow>(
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

typedef $$OutboxItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$DataDb,
      $OutboxItemsTable,
      OutboxRow,
      $$OutboxItemsTableFilterComposer,
      $$OutboxItemsTableOrderingComposer,
      $$OutboxItemsTableAnnotationComposer,
      $$OutboxItemsTableCreateCompanionBuilder,
      $$OutboxItemsTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$DataDb, $OutboxItemsTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$ContactsTableCreateCompanionBuilder = ContactsCompanion Function({
  required String publicKey,
  required String name,
  required int type,
  Value<int> flags,
  Value<int?> lastSeen,
  Value<int?> lastAdvert,
  Value<int?> firstSeen,
  Value<double?> lat,
  Value<double?> lon,
  Value<String?> path,
  Value<int?> outPathLen,
  Value<int?> hashSize,
  Value<bool> onDevice,
  Value<bool> pending,
  Value<bool> blocked,
  Value<bool> ignored,
  Value<bool> isProtected,
  Value<bool> noAutoFlood,
  Value<String?> source,
  Value<String?> conversation,
  Value<int> rowid,
});
typedef $$ContactsTableUpdateCompanionBuilder = ContactsCompanion Function({
  Value<String> publicKey,
  Value<String> name,
  Value<int> type,
  Value<int> flags,
  Value<int?> lastSeen,
  Value<int?> lastAdvert,
  Value<int?> firstSeen,
  Value<double?> lat,
  Value<double?> lon,
  Value<String?> path,
  Value<int?> outPathLen,
  Value<int?> hashSize,
  Value<bool> onDevice,
  Value<bool> pending,
  Value<bool> blocked,
  Value<bool> ignored,
  Value<bool> isProtected,
  Value<bool> noAutoFlood,
  Value<String?> source,
  Value<String?> conversation,
  Value<int> rowid,
});

class $$ContactsTableFilterComposer extends Composer<_$DataDb, $ContactsTable> {
  $$ContactsTableFilterComposer({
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

  ColumnFilters<int> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastAdvert => $composableBuilder(
    column: $table.lastAdvert,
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

  ColumnFilters<int> get outPathLen => $composableBuilder(
    column: $table.outPathLen,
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

  ColumnFilters<bool> get pending => $composableBuilder(
    column: $table.pending,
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

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactsTableOrderingComposer
    extends Composer<_$DataDb, $ContactsTable> {
  $$ContactsTableOrderingComposer({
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

  ColumnOrderings<int> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastAdvert => $composableBuilder(
    column: $table.lastAdvert,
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

  ColumnOrderings<int> get outPathLen => $composableBuilder(
    column: $table.outPathLen,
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

  ColumnOrderings<bool> get pending => $composableBuilder(
    column: $table.pending,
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

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactsTableAnnotationComposer
    extends Composer<_$DataDb, $ContactsTable> {
  $$ContactsTableAnnotationComposer({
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

  GeneratedColumn<int> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<int> get lastAdvert => $composableBuilder(
    column: $table.lastAdvert,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstSeen =>
      $composableBuilder(column: $table.firstSeen, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lon =>
      $composableBuilder(column: $table.lon, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get outPathLen => $composableBuilder(
    column: $table.outPathLen,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hashSize =>
      $composableBuilder(column: $table.hashSize, builder: (column) => column);

  GeneratedColumn<bool> get onDevice =>
      $composableBuilder(column: $table.onDevice, builder: (column) => column);

  GeneratedColumn<bool> get pending =>
      $composableBuilder(column: $table.pending, builder: (column) => column);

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

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => column,
  );
}

class $$ContactsTableTableManager
    extends
        RootTableManager<
          _$DataDb,
          $ContactsTable,
          ContactRow,
          $$ContactsTableFilterComposer,
          $$ContactsTableOrderingComposer,
          $$ContactsTableAnnotationComposer,
          $$ContactsTableCreateCompanionBuilder,
          $$ContactsTableUpdateCompanionBuilder,
          (ContactRow, BaseReferences<_$DataDb, $ContactsTable, ContactRow>),
          ContactRow,
          PrefetchHooks Function()
        > {
  $$ContactsTableTableManager(_$DataDb db, $ContactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> publicKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> flags = const Value.absent(),
                Value<int?> lastSeen = const Value.absent(),
                Value<int?> lastAdvert = const Value.absent(),
                Value<int?> firstSeen = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<int?> outPathLen = const Value.absent(),
                Value<int?> hashSize = const Value.absent(),
                Value<bool> onDevice = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<bool> ignored = const Value.absent(),
                Value<bool> isProtected = const Value.absent(),
                Value<bool> noAutoFlood = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> conversation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactsCompanion(
                publicKey: publicKey,
                name: name,
                type: type,
                flags: flags,
                lastSeen: lastSeen,
                lastAdvert: lastAdvert,
                firstSeen: firstSeen,
                lat: lat,
                lon: lon,
                path: path,
                outPathLen: outPathLen,
                hashSize: hashSize,
                onDevice: onDevice,
                pending: pending,
                blocked: blocked,
                ignored: ignored,
                isProtected: isProtected,
                noAutoFlood: noAutoFlood,
                source: source,
                conversation: conversation,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String publicKey,
                required String name,
                required int type,
                Value<int> flags = const Value.absent(),
                Value<int?> lastSeen = const Value.absent(),
                Value<int?> lastAdvert = const Value.absent(),
                Value<int?> firstSeen = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lon = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<int?> outPathLen = const Value.absent(),
                Value<int?> hashSize = const Value.absent(),
                Value<bool> onDevice = const Value.absent(),
                Value<bool> pending = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<bool> ignored = const Value.absent(),
                Value<bool> isProtected = const Value.absent(),
                Value<bool> noAutoFlood = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> conversation = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactsCompanion.insert(
                publicKey: publicKey,
                name: name,
                type: type,
                flags: flags,
                lastSeen: lastSeen,
                lastAdvert: lastAdvert,
                firstSeen: firstSeen,
                lat: lat,
                lon: lon,
                path: path,
                outPathLen: outPathLen,
                hashSize: hashSize,
                onDevice: onDevice,
                pending: pending,
                blocked: blocked,
                ignored: ignored,
                isProtected: isProtected,
                noAutoFlood: noAutoFlood,
                source: source,
                conversation: conversation,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactsTable, ContactRow>(table),
                  BaseReferences<_$DataDb, $ContactsTable, ContactRow>(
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

typedef $$ContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$DataDb,
      $ContactsTable,
      ContactRow,
      $$ContactsTableFilterComposer,
      $$ContactsTableOrderingComposer,
      $$ContactsTableAnnotationComposer,
      $$ContactsTableCreateCompanionBuilder,
      $$ContactsTableUpdateCompanionBuilder,
      (ContactRow, BaseReferences<_$DataDb, $ContactsTable, ContactRow>),
      ContactRow,
      PrefetchHooks Function()
    >;
typedef $$DraftsTableCreateCompanionBuilder = DraftsCompanion Function({
  required String conversationId,
  required String body,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$DraftsTableUpdateCompanionBuilder = DraftsCompanion Function({
  Value<String> conversationId,
  Value<String> body,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$DraftsTableFilterComposer extends Composer<_$DataDb, $DraftsTable> {
  $$DraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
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

class $$DraftsTableOrderingComposer extends Composer<_$DataDb, $DraftsTable> {
  $$DraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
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

class $$DraftsTableAnnotationComposer extends Composer<_$DataDb, $DraftsTable> {
  $$DraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DraftsTableTableManager
    extends
        RootTableManager<
          _$DataDb,
          $DraftsTable,
          DraftRow,
          $$DraftsTableFilterComposer,
          $$DraftsTableOrderingComposer,
          $$DraftsTableAnnotationComposer,
          $$DraftsTableCreateCompanionBuilder,
          $$DraftsTableUpdateCompanionBuilder,
          (DraftRow, BaseReferences<_$DataDb, $DraftsTable, DraftRow>),
          DraftRow,
          PrefetchHooks Function()
        > {
  $$DraftsTableTableManager(_$DataDb db, $DraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> conversationId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion(
                conversationId: conversationId,
                body: body,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String conversationId,
                required String body,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion.insert(
                conversationId: conversationId,
                body: body,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftsTable, DraftRow>(table),
                  BaseReferences<_$DataDb, $DraftsTable, DraftRow>(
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

typedef $$DraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$DataDb,
      $DraftsTable,
      DraftRow,
      $$DraftsTableFilterComposer,
      $$DraftsTableOrderingComposer,
      $$DraftsTableAnnotationComposer,
      $$DraftsTableCreateCompanionBuilder,
      $$DraftsTableUpdateCompanionBuilder,
      (DraftRow, BaseReferences<_$DataDb, $DraftsTable, DraftRow>),
      DraftRow,
      PrefetchHooks Function()
    >;
typedef $$ContactTelemetryTableCreateCompanionBuilder =
    ContactTelemetryCompanion Function({
      required String publicKey,
      required String lpp,
      required int receivedAt,
      Value<int> rowid,
    });
typedef $$ContactTelemetryTableUpdateCompanionBuilder =
    ContactTelemetryCompanion Function({
      Value<String> publicKey,
      Value<String> lpp,
      Value<int> receivedAt,
      Value<int> rowid,
    });

class $$ContactTelemetryTableFilterComposer
    extends Composer<_$DataDb, $ContactTelemetryTable> {
  $$ContactTelemetryTableFilterComposer({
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

  ColumnFilters<String> get lpp => $composableBuilder(
    column: $table.lpp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactTelemetryTableOrderingComposer
    extends Composer<_$DataDb, $ContactTelemetryTable> {
  $$ContactTelemetryTableOrderingComposer({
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

  ColumnOrderings<String> get lpp => $composableBuilder(
    column: $table.lpp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactTelemetryTableAnnotationComposer
    extends Composer<_$DataDb, $ContactTelemetryTable> {
  $$ContactTelemetryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publicKey =>
      $composableBuilder(column: $table.publicKey, builder: (column) => column);

  GeneratedColumn<String> get lpp =>
      $composableBuilder(column: $table.lpp, builder: (column) => column);

  GeneratedColumn<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );
}

class $$ContactTelemetryTableTableManager
    extends
        RootTableManager<
          _$DataDb,
          $ContactTelemetryTable,
          TelemetryRow,
          $$ContactTelemetryTableFilterComposer,
          $$ContactTelemetryTableOrderingComposer,
          $$ContactTelemetryTableAnnotationComposer,
          $$ContactTelemetryTableCreateCompanionBuilder,
          $$ContactTelemetryTableUpdateCompanionBuilder,
          (
            TelemetryRow,
            BaseReferences<_$DataDb, $ContactTelemetryTable, TelemetryRow>,
          ),
          TelemetryRow,
          PrefetchHooks Function()
        > {
  $$ContactTelemetryTableTableManager(_$DataDb db, $ContactTelemetryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactTelemetryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactTelemetryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactTelemetryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> publicKey = const Value.absent(),
                Value<String> lpp = const Value.absent(),
                Value<int> receivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactTelemetryCompanion(
                publicKey: publicKey,
                lpp: lpp,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String publicKey,
                required String lpp,
                required int receivedAt,
                Value<int> rowid = const Value.absent(),
              }) => ContactTelemetryCompanion.insert(
                publicKey: publicKey,
                lpp: lpp,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactTelemetryTable, TelemetryRow>(table),
                  BaseReferences<
                    _$DataDb,
                    $ContactTelemetryTable,
                    TelemetryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContactTelemetryTableProcessedTableManager =
    ProcessedTableManager<
      _$DataDb,
      $ContactTelemetryTable,
      TelemetryRow,
      $$ContactTelemetryTableFilterComposer,
      $$ContactTelemetryTableOrderingComposer,
      $$ContactTelemetryTableAnnotationComposer,
      $$ContactTelemetryTableCreateCompanionBuilder,
      $$ContactTelemetryTableUpdateCompanionBuilder,
      (
        TelemetryRow,
        BaseReferences<_$DataDb, $ContactTelemetryTable, TelemetryRow>,
      ),
      TelemetryRow,
      PrefetchHooks Function()
    >;

class $DataDbManager {
  final _$DataDb _db;
  $DataDbManager(this._db);
  $$ConversationsTableTableManager get conversations =>
      $$ConversationsTableTableManager(_db, _db.conversations);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$OutboxItemsTableTableManager get outboxItems =>
      $$OutboxItemsTableTableManager(_db, _db.outboxItems);
  $$ContactsTableTableManager get contacts =>
      $$ContactsTableTableManager(_db, _db.contacts);
  $$DraftsTableTableManager get drafts =>
      $$DraftsTableTableManager(_db, _db.drafts);
  $$ContactTelemetryTableTableManager get contactTelemetry =>
      $$ContactTelemetryTableTableManager(_db, _db.contactTelemetry);
}
