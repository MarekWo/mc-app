// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notify_db.dart';

// ignore_for_file: type=lint
class $SeenNotificationsTable extends SeenNotifications
    with TableInfo<$SeenNotificationsTable, SeenRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeenNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenAtMeta = const VerificationMeta('seenAt');
  @override
  late final GeneratedColumn<int> seenAt = GeneratedColumn<int>(
    'seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [serverId, messageId, seenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seen_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeenRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('seen_at')) {
      context.handle(
        _seenAtMeta,
        seenAt.isAcceptableOrUnknown(data['seen_at']!, _seenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_seenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {serverId, messageId};
  @override
  SeenRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeenRow(
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      seenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seen_at'],
      )!,
    );
  }

  @override
  $SeenNotificationsTable createAlias(String alias) {
    return $SeenNotificationsTable(attachedDatabase, alias);
  }
}

class SeenRow extends DataClass implements Insertable<SeenRow> {
  final String serverId;

  /// `cm:<n>` or `dm:<n>` (NotifyFrame.message).
  final String messageId;
  final int seenAt;
  const SeenRow({
    required this.serverId,
    required this.messageId,
    required this.seenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['server_id'] = Variable<String>(serverId);
    map['message_id'] = Variable<String>(messageId);
    map['seen_at'] = Variable<int>(seenAt);
    return map;
  }

  SeenNotificationsCompanion toCompanion(bool nullToAbsent) {
    return SeenNotificationsCompanion(
      serverId: Value(serverId),
      messageId: Value(messageId),
      seenAt: Value(seenAt),
    );
  }

  factory SeenRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeenRow(
      serverId: serializer.fromJson<String>(json['serverId']),
      messageId: serializer.fromJson<String>(json['messageId']),
      seenAt: serializer.fromJson<int>(json['seenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'serverId': serializer.toJson<String>(serverId),
      'messageId': serializer.toJson<String>(messageId),
      'seenAt': serializer.toJson<int>(seenAt),
    };
  }

  SeenRow copyWith({String? serverId, String? messageId, int? seenAt}) =>
      SeenRow(
        serverId: serverId ?? this.serverId,
        messageId: messageId ?? this.messageId,
        seenAt: seenAt ?? this.seenAt,
      );
  SeenRow copyWithCompanion(SeenNotificationsCompanion data) {
    return SeenRow(
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      seenAt: data.seenAt.present ? data.seenAt.value : this.seenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeenRow(')
          ..write('serverId: $serverId, ')
          ..write('messageId: $messageId, ')
          ..write('seenAt: $seenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(serverId, messageId, seenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeenRow &&
          other.serverId == this.serverId &&
          other.messageId == this.messageId &&
          other.seenAt == this.seenAt);
}

class SeenNotificationsCompanion extends UpdateCompanion<SeenRow> {
  final Value<String> serverId;
  final Value<String> messageId;
  final Value<int> seenAt;
  final Value<int> rowid;
  const SeenNotificationsCompanion({
    this.serverId = const Value.absent(),
    this.messageId = const Value.absent(),
    this.seenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeenNotificationsCompanion.insert({
    required String serverId,
    required String messageId,
    required int seenAt,
    this.rowid = const Value.absent(),
  }) : serverId = Value(serverId),
       messageId = Value(messageId),
       seenAt = Value(seenAt);
  static Insertable<SeenRow> custom({
    Expression<String>? serverId,
    Expression<String>? messageId,
    Expression<int>? seenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (serverId != null) 'server_id': serverId,
      if (messageId != null) 'message_id': messageId,
      if (seenAt != null) 'seen_at': seenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeenNotificationsCompanion copyWith({
    Value<String>? serverId,
    Value<String>? messageId,
    Value<int>? seenAt,
    Value<int>? rowid,
  }) {
    return SeenNotificationsCompanion(
      serverId: serverId ?? this.serverId,
      messageId: messageId ?? this.messageId,
      seenAt: seenAt ?? this.seenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (seenAt.present) {
      map['seen_at'] = Variable<int>(seenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeenNotificationsCompanion(')
          ..write('serverId: $serverId, ')
          ..write('messageId: $messageId, ')
          ..write('seenAt: $seenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LinkStatesTable extends LinkStates
    with TableInfo<$LinkStatesTable, LinkStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LinkStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liveCursorMeta = const VerificationMeta(
    'liveCursor',
  );
  @override
  late final GeneratedColumn<String> liveCursor = GeneratedColumn<String>(
    'live_cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pendingSinceMeta = const VerificationMeta(
    'pendingSince',
  );
  @override
  late final GeneratedColumn<String> pendingSince = GeneratedColumn<String>(
    'pending_since',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [serverId, liveCursor, pendingSince];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'link_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinkStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
    }
    if (data.containsKey('live_cursor')) {
      context.handle(
        _liveCursorMeta,
        liveCursor.isAcceptableOrUnknown(data['live_cursor']!, _liveCursorMeta),
      );
    }
    if (data.containsKey('pending_since')) {
      context.handle(
        _pendingSinceMeta,
        pendingSince.isAcceptableOrUnknown(
          data['pending_since']!,
          _pendingSinceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {serverId};
  @override
  LinkStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinkStateRow(
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      liveCursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}live_cursor'],
      ),
      pendingSince: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pending_since'],
      ),
    );
  }

  @override
  $LinkStatesTable createAlias(String alias) {
    return $LinkStatesTable(attachedDatabase, alias);
  }
}

class LinkStateRow extends DataClass implements Insertable<LinkStateRow> {
  final String serverId;

  /// Last cursor received while the socket was live.
  final String? liveCursor;

  /// Cursor to fetch /notifications from; null when nothing is owed.
  final String? pendingSince;
  const LinkStateRow({
    required this.serverId,
    this.liveCursor,
    this.pendingSince,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['server_id'] = Variable<String>(serverId);
    if (!nullToAbsent || liveCursor != null) {
      map['live_cursor'] = Variable<String>(liveCursor);
    }
    if (!nullToAbsent || pendingSince != null) {
      map['pending_since'] = Variable<String>(pendingSince);
    }
    return map;
  }

  LinkStatesCompanion toCompanion(bool nullToAbsent) {
    return LinkStatesCompanion(
      serverId: Value(serverId),
      liveCursor: liveCursor == null && nullToAbsent
          ? const Value.absent()
          : Value(liveCursor),
      pendingSince: pendingSince == null && nullToAbsent
          ? const Value.absent()
          : Value(pendingSince),
    );
  }

  factory LinkStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinkStateRow(
      serverId: serializer.fromJson<String>(json['serverId']),
      liveCursor: serializer.fromJson<String?>(json['liveCursor']),
      pendingSince: serializer.fromJson<String?>(json['pendingSince']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'serverId': serializer.toJson<String>(serverId),
      'liveCursor': serializer.toJson<String?>(liveCursor),
      'pendingSince': serializer.toJson<String?>(pendingSince),
    };
  }

  LinkStateRow copyWith({
    String? serverId,
    Value<String?> liveCursor = const Value.absent(),
    Value<String?> pendingSince = const Value.absent(),
  }) => LinkStateRow(
    serverId: serverId ?? this.serverId,
    liveCursor: liveCursor.present ? liveCursor.value : this.liveCursor,
    pendingSince: pendingSince.present ? pendingSince.value : this.pendingSince,
  );
  LinkStateRow copyWithCompanion(LinkStatesCompanion data) {
    return LinkStateRow(
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      liveCursor: data.liveCursor.present
          ? data.liveCursor.value
          : this.liveCursor,
      pendingSince: data.pendingSince.present
          ? data.pendingSince.value
          : this.pendingSince,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinkStateRow(')
          ..write('serverId: $serverId, ')
          ..write('liveCursor: $liveCursor, ')
          ..write('pendingSince: $pendingSince')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(serverId, liveCursor, pendingSince);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinkStateRow &&
          other.serverId == this.serverId &&
          other.liveCursor == this.liveCursor &&
          other.pendingSince == this.pendingSince);
}

class LinkStatesCompanion extends UpdateCompanion<LinkStateRow> {
  final Value<String> serverId;
  final Value<String?> liveCursor;
  final Value<String?> pendingSince;
  final Value<int> rowid;
  const LinkStatesCompanion({
    this.serverId = const Value.absent(),
    this.liveCursor = const Value.absent(),
    this.pendingSince = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LinkStatesCompanion.insert({
    required String serverId,
    this.liveCursor = const Value.absent(),
    this.pendingSince = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : serverId = Value(serverId);
  static Insertable<LinkStateRow> custom({
    Expression<String>? serverId,
    Expression<String>? liveCursor,
    Expression<String>? pendingSince,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (serverId != null) 'server_id': serverId,
      if (liveCursor != null) 'live_cursor': liveCursor,
      if (pendingSince != null) 'pending_since': pendingSince,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LinkStatesCompanion copyWith({
    Value<String>? serverId,
    Value<String?>? liveCursor,
    Value<String?>? pendingSince,
    Value<int>? rowid,
  }) {
    return LinkStatesCompanion(
      serverId: serverId ?? this.serverId,
      liveCursor: liveCursor ?? this.liveCursor,
      pendingSince: pendingSince ?? this.pendingSince,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (liveCursor.present) {
      map['live_cursor'] = Variable<String>(liveCursor.value);
    }
    if (pendingSince.present) {
      map['pending_since'] = Variable<String>(pendingSince.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LinkStatesCompanion(')
          ..write('serverId: $serverId, ')
          ..write('liveCursor: $liveCursor, ')
          ..write('pendingSince: $pendingSince, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentAlertsTable extends RecentAlerts
    with TableInfo<$RecentAlertsTable, RecentAlertRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentAlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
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
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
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
  List<GeneratedColumn> get $columns => [
    serverId,
    conversation,
    messageId,
    sender,
    body,
    ts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentAlertRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    } else if (isInserting) {
      context.missing(_serverIdMeta);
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
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {serverId, messageId};
  @override
  RecentAlertRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentAlertRow(
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      )!,
      conversation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      ts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ts'],
      )!,
    );
  }

  @override
  $RecentAlertsTable createAlias(String alias) {
    return $RecentAlertsTable(attachedDatabase, alias);
  }
}

class RecentAlertRow extends DataClass implements Insertable<RecentAlertRow> {
  final String serverId;
  final String conversation;
  final String messageId;
  final String sender;
  final String body;

  /// Unix milliseconds.
  final int ts;
  const RecentAlertRow({
    required this.serverId,
    required this.conversation,
    required this.messageId,
    required this.sender,
    required this.body,
    required this.ts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['server_id'] = Variable<String>(serverId);
    map['conversation'] = Variable<String>(conversation);
    map['message_id'] = Variable<String>(messageId);
    map['sender'] = Variable<String>(sender);
    map['body'] = Variable<String>(body);
    map['ts'] = Variable<int>(ts);
    return map;
  }

  RecentAlertsCompanion toCompanion(bool nullToAbsent) {
    return RecentAlertsCompanion(
      serverId: Value(serverId),
      conversation: Value(conversation),
      messageId: Value(messageId),
      sender: Value(sender),
      body: Value(body),
      ts: Value(ts),
    );
  }

  factory RecentAlertRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentAlertRow(
      serverId: serializer.fromJson<String>(json['serverId']),
      conversation: serializer.fromJson<String>(json['conversation']),
      messageId: serializer.fromJson<String>(json['messageId']),
      sender: serializer.fromJson<String>(json['sender']),
      body: serializer.fromJson<String>(json['body']),
      ts: serializer.fromJson<int>(json['ts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'serverId': serializer.toJson<String>(serverId),
      'conversation': serializer.toJson<String>(conversation),
      'messageId': serializer.toJson<String>(messageId),
      'sender': serializer.toJson<String>(sender),
      'body': serializer.toJson<String>(body),
      'ts': serializer.toJson<int>(ts),
    };
  }

  RecentAlertRow copyWith({
    String? serverId,
    String? conversation,
    String? messageId,
    String? sender,
    String? body,
    int? ts,
  }) => RecentAlertRow(
    serverId: serverId ?? this.serverId,
    conversation: conversation ?? this.conversation,
    messageId: messageId ?? this.messageId,
    sender: sender ?? this.sender,
    body: body ?? this.body,
    ts: ts ?? this.ts,
  );
  RecentAlertRow copyWithCompanion(RecentAlertsCompanion data) {
    return RecentAlertRow(
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      conversation: data.conversation.present
          ? data.conversation.value
          : this.conversation,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      sender: data.sender.present ? data.sender.value : this.sender,
      body: data.body.present ? data.body.value : this.body,
      ts: data.ts.present ? data.ts.value : this.ts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentAlertRow(')
          ..write('serverId: $serverId, ')
          ..write('conversation: $conversation, ')
          ..write('messageId: $messageId, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('ts: $ts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(serverId, conversation, messageId, sender, body, ts);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentAlertRow &&
          other.serverId == this.serverId &&
          other.conversation == this.conversation &&
          other.messageId == this.messageId &&
          other.sender == this.sender &&
          other.body == this.body &&
          other.ts == this.ts);
}

class RecentAlertsCompanion extends UpdateCompanion<RecentAlertRow> {
  final Value<String> serverId;
  final Value<String> conversation;
  final Value<String> messageId;
  final Value<String> sender;
  final Value<String> body;
  final Value<int> ts;
  final Value<int> rowid;
  const RecentAlertsCompanion({
    this.serverId = const Value.absent(),
    this.conversation = const Value.absent(),
    this.messageId = const Value.absent(),
    this.sender = const Value.absent(),
    this.body = const Value.absent(),
    this.ts = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecentAlertsCompanion.insert({
    required String serverId,
    required String conversation,
    required String messageId,
    required String sender,
    required String body,
    required int ts,
    this.rowid = const Value.absent(),
  }) : serverId = Value(serverId),
       conversation = Value(conversation),
       messageId = Value(messageId),
       sender = Value(sender),
       body = Value(body),
       ts = Value(ts);
  static Insertable<RecentAlertRow> custom({
    Expression<String>? serverId,
    Expression<String>? conversation,
    Expression<String>? messageId,
    Expression<String>? sender,
    Expression<String>? body,
    Expression<int>? ts,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (serverId != null) 'server_id': serverId,
      if (conversation != null) 'conversation': conversation,
      if (messageId != null) 'message_id': messageId,
      if (sender != null) 'sender': sender,
      if (body != null) 'body': body,
      if (ts != null) 'ts': ts,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecentAlertsCompanion copyWith({
    Value<String>? serverId,
    Value<String>? conversation,
    Value<String>? messageId,
    Value<String>? sender,
    Value<String>? body,
    Value<int>? ts,
    Value<int>? rowid,
  }) {
    return RecentAlertsCompanion(
      serverId: serverId ?? this.serverId,
      conversation: conversation ?? this.conversation,
      messageId: messageId ?? this.messageId,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      ts: ts ?? this.ts,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (conversation.present) {
      map['conversation'] = Variable<String>(conversation.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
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
    return (StringBuffer('RecentAlertsCompanion(')
          ..write('serverId: $serverId, ')
          ..write('conversation: $conversation, ')
          ..write('messageId: $messageId, ')
          ..write('sender: $sender, ')
          ..write('body: $body, ')
          ..write('ts: $ts, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$NotifyDb extends GeneratedDatabase {
  _$NotifyDb(QueryExecutor e) : super(e);
  $NotifyDbManager get managers => $NotifyDbManager(this);
  late final $SeenNotificationsTable seenNotifications =
      $SeenNotificationsTable(this);
  late final $LinkStatesTable linkStates = $LinkStatesTable(this);
  late final $RecentAlertsTable recentAlerts = $RecentAlertsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    seenNotifications,
    linkStates,
    recentAlerts,
  ];
}

typedef $$SeenNotificationsTableCreateCompanionBuilder =
    SeenNotificationsCompanion Function({
      required String serverId,
      required String messageId,
      required int seenAt,
      Value<int> rowid,
    });
typedef $$SeenNotificationsTableUpdateCompanionBuilder =
    SeenNotificationsCompanion Function({
      Value<String> serverId,
      Value<String> messageId,
      Value<int> seenAt,
      Value<int> rowid,
    });

class $$SeenNotificationsTableFilterComposer
    extends Composer<_$NotifyDb, $SeenNotificationsTable> {
  $$SeenNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeenNotificationsTableOrderingComposer
    extends Composer<_$NotifyDb, $SeenNotificationsTable> {
  $$SeenNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeenNotificationsTableAnnotationComposer
    extends Composer<_$NotifyDb, $SeenNotificationsTable> {
  $$SeenNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<int> get seenAt =>
      $composableBuilder(column: $table.seenAt, builder: (column) => column);
}

class $$SeenNotificationsTableTableManager
    extends
        RootTableManager<
          _$NotifyDb,
          $SeenNotificationsTable,
          SeenRow,
          $$SeenNotificationsTableFilterComposer,
          $$SeenNotificationsTableOrderingComposer,
          $$SeenNotificationsTableAnnotationComposer,
          $$SeenNotificationsTableCreateCompanionBuilder,
          $$SeenNotificationsTableUpdateCompanionBuilder,
          (
            SeenRow,
            BaseReferences<_$NotifyDb, $SeenNotificationsTable, SeenRow>,
          ),
          SeenRow,
          PrefetchHooks Function()
        > {
  $$SeenNotificationsTableTableManager(
    _$NotifyDb db,
    $SeenNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeenNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeenNotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeenNotificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> serverId = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<int> seenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeenNotificationsCompanion(
                serverId: serverId,
                messageId: messageId,
                seenAt: seenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String serverId,
                required String messageId,
                required int seenAt,
                Value<int> rowid = const Value.absent(),
              }) => SeenNotificationsCompanion.insert(
                serverId: serverId,
                messageId: messageId,
                seenAt: seenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeenNotificationsTable, SeenRow>(table),
                  BaseReferences<_$NotifyDb, $SeenNotificationsTable, SeenRow>(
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

typedef $$SeenNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$NotifyDb,
      $SeenNotificationsTable,
      SeenRow,
      $$SeenNotificationsTableFilterComposer,
      $$SeenNotificationsTableOrderingComposer,
      $$SeenNotificationsTableAnnotationComposer,
      $$SeenNotificationsTableCreateCompanionBuilder,
      $$SeenNotificationsTableUpdateCompanionBuilder,
      (SeenRow, BaseReferences<_$NotifyDb, $SeenNotificationsTable, SeenRow>),
      SeenRow,
      PrefetchHooks Function()
    >;
typedef $$LinkStatesTableCreateCompanionBuilder = LinkStatesCompanion Function({
  required String serverId,
  Value<String?> liveCursor,
  Value<String?> pendingSince,
  Value<int> rowid,
});
typedef $$LinkStatesTableUpdateCompanionBuilder = LinkStatesCompanion Function({
  Value<String> serverId,
  Value<String?> liveCursor,
  Value<String?> pendingSince,
  Value<int> rowid,
});

class $$LinkStatesTableFilterComposer
    extends Composer<_$NotifyDb, $LinkStatesTable> {
  $$LinkStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get liveCursor => $composableBuilder(
    column: $table.liveCursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendingSince => $composableBuilder(
    column: $table.pendingSince,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LinkStatesTableOrderingComposer
    extends Composer<_$NotifyDb, $LinkStatesTable> {
  $$LinkStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get liveCursor => $composableBuilder(
    column: $table.liveCursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendingSince => $composableBuilder(
    column: $table.pendingSince,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LinkStatesTableAnnotationComposer
    extends Composer<_$NotifyDb, $LinkStatesTable> {
  $$LinkStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get liveCursor => $composableBuilder(
    column: $table.liveCursor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pendingSince => $composableBuilder(
    column: $table.pendingSince,
    builder: (column) => column,
  );
}

class $$LinkStatesTableTableManager
    extends
        RootTableManager<
          _$NotifyDb,
          $LinkStatesTable,
          LinkStateRow,
          $$LinkStatesTableFilterComposer,
          $$LinkStatesTableOrderingComposer,
          $$LinkStatesTableAnnotationComposer,
          $$LinkStatesTableCreateCompanionBuilder,
          $$LinkStatesTableUpdateCompanionBuilder,
          (
            LinkStateRow,
            BaseReferences<_$NotifyDb, $LinkStatesTable, LinkStateRow>,
          ),
          LinkStateRow,
          PrefetchHooks Function()
        > {
  $$LinkStatesTableTableManager(_$NotifyDb db, $LinkStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LinkStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LinkStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LinkStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> serverId = const Value.absent(),
                Value<String?> liveCursor = const Value.absent(),
                Value<String?> pendingSince = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LinkStatesCompanion(
                serverId: serverId,
                liveCursor: liveCursor,
                pendingSince: pendingSince,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String serverId,
                Value<String?> liveCursor = const Value.absent(),
                Value<String?> pendingSince = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LinkStatesCompanion.insert(
                serverId: serverId,
                liveCursor: liveCursor,
                pendingSince: pendingSince,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LinkStatesTable, LinkStateRow>(table),
                  BaseReferences<_$NotifyDb, $LinkStatesTable, LinkStateRow>(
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

typedef $$LinkStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$NotifyDb,
      $LinkStatesTable,
      LinkStateRow,
      $$LinkStatesTableFilterComposer,
      $$LinkStatesTableOrderingComposer,
      $$LinkStatesTableAnnotationComposer,
      $$LinkStatesTableCreateCompanionBuilder,
      $$LinkStatesTableUpdateCompanionBuilder,
      (
        LinkStateRow,
        BaseReferences<_$NotifyDb, $LinkStatesTable, LinkStateRow>,
      ),
      LinkStateRow,
      PrefetchHooks Function()
    >;
typedef $$RecentAlertsTableCreateCompanionBuilder =
    RecentAlertsCompanion Function({
      required String serverId,
      required String conversation,
      required String messageId,
      required String sender,
      required String body,
      required int ts,
      Value<int> rowid,
    });
typedef $$RecentAlertsTableUpdateCompanionBuilder =
    RecentAlertsCompanion Function({
      Value<String> serverId,
      Value<String> conversation,
      Value<String> messageId,
      Value<String> sender,
      Value<String> body,
      Value<int> ts,
      Value<int> rowid,
    });

class $$RecentAlertsTableFilterComposer
    extends Composer<_$NotifyDb, $RecentAlertsTable> {
  $$RecentAlertsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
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
}

class $$RecentAlertsTableOrderingComposer
    extends Composer<_$NotifyDb, $RecentAlertsTable> {
  $$RecentAlertsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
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
}

class $$RecentAlertsTableAnnotationComposer
    extends Composer<_$NotifyDb, $RecentAlertsTable> {
  $$RecentAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get ts =>
      $composableBuilder(column: $table.ts, builder: (column) => column);
}

class $$RecentAlertsTableTableManager
    extends
        RootTableManager<
          _$NotifyDb,
          $RecentAlertsTable,
          RecentAlertRow,
          $$RecentAlertsTableFilterComposer,
          $$RecentAlertsTableOrderingComposer,
          $$RecentAlertsTableAnnotationComposer,
          $$RecentAlertsTableCreateCompanionBuilder,
          $$RecentAlertsTableUpdateCompanionBuilder,
          (
            RecentAlertRow,
            BaseReferences<_$NotifyDb, $RecentAlertsTable, RecentAlertRow>,
          ),
          RecentAlertRow,
          PrefetchHooks Function()
        > {
  $$RecentAlertsTableTableManager(_$NotifyDb db, $RecentAlertsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentAlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecentAlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> serverId = const Value.absent(),
                Value<String> conversation = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> ts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecentAlertsCompanion(
                serverId: serverId,
                conversation: conversation,
                messageId: messageId,
                sender: sender,
                body: body,
                ts: ts,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String serverId,
                required String conversation,
                required String messageId,
                required String sender,
                required String body,
                required int ts,
                Value<int> rowid = const Value.absent(),
              }) => RecentAlertsCompanion.insert(
                serverId: serverId,
                conversation: conversation,
                messageId: messageId,
                sender: sender,
                body: body,
                ts: ts,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentAlertsTable, RecentAlertRow>(table),
                  BaseReferences<
                    _$NotifyDb,
                    $RecentAlertsTable,
                    RecentAlertRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$NotifyDb,
      $RecentAlertsTable,
      RecentAlertRow,
      $$RecentAlertsTableFilterComposer,
      $$RecentAlertsTableOrderingComposer,
      $$RecentAlertsTableAnnotationComposer,
      $$RecentAlertsTableCreateCompanionBuilder,
      $$RecentAlertsTableUpdateCompanionBuilder,
      (
        RecentAlertRow,
        BaseReferences<_$NotifyDb, $RecentAlertsTable, RecentAlertRow>,
      ),
      RecentAlertRow,
      PrefetchHooks Function()
    >;

class $NotifyDbManager {
  final _$NotifyDb _db;
  $NotifyDbManager(this._db);
  $$SeenNotificationsTableTableManager get seenNotifications =>
      $$SeenNotificationsTableTableManager(_db, _db.seenNotifications);
  $$LinkStatesTableTableManager get linkStates =>
      $$LinkStatesTableTableManager(_db, _db.linkStates);
  $$RecentAlertsTableTableManager get recentAlerts =>
      $$RecentAlertsTableTableManager(_db, _db.recentAlerts);
}
