// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts
    with TableInfo<$AccountsTable, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tokenRefMeta = const VerificationMeta(
    'tokenRef',
  );
  @override
  late final GeneratedColumn<String> tokenRef = GeneratedColumn<String>(
    'token_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _lastNotificationFetchedAtMeta =
      const VerificationMeta('lastNotificationFetchedAt');
  @override
  late final GeneratedColumn<int> lastNotificationFetchedAt =
      GeneratedColumn<int>(
        'last_notification_fetched_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastPostedAtMeta = const VerificationMeta(
    'lastPostedAt',
  );
  @override
  late final GeneratedColumn<int> lastPostedAt = GeneratedColumn<int>(
    'last_posted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cooldownUntilMeta = const VerificationMeta(
    'cooldownUntil',
  );
  @override
  late final GeneratedColumn<int> cooldownUntil = GeneratedColumn<int>(
    'cooldown_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    host,
    userId,
    username,
    displayName,
    avatarUrl,
    tokenRef,
    addedAt,
    isPrimary,
    lastNotificationFetchedAt,
    lastPostedAt,
    cooldownUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('token_ref')) {
      context.handle(
        _tokenRefMeta,
        tokenRef.isAcceptableOrUnknown(data['token_ref']!, _tokenRefMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenRefMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('last_notification_fetched_at')) {
      context.handle(
        _lastNotificationFetchedAtMeta,
        lastNotificationFetchedAt.isAcceptableOrUnknown(
          data['last_notification_fetched_at']!,
          _lastNotificationFetchedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_posted_at')) {
      context.handle(
        _lastPostedAtMeta,
        lastPostedAt.isAcceptableOrUnknown(
          data['last_posted_at']!,
          _lastPostedAtMeta,
        ),
      );
    }
    if (data.containsKey('cooldown_until')) {
      context.handle(
        _cooldownUntilMeta,
        cooldownUntil.isAcceptableOrUnknown(
          data['cooldown_until']!,
          _cooldownUntilMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      host: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      tokenRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_ref'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      lastNotificationFetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_notification_fetched_at'],
      ),
      lastPostedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_posted_at'],
      ),
      cooldownUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cooldown_until'],
      ),
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final String id;
  final String host;
  final String userId;
  final String username;
  final String? displayName;
  final String? avatarUrl;
  final String tokenRef;
  final int addedAt;
  final bool isPrimary;

  /// 通知の取得カーソル（design §2.1）。ms。
  ///
  /// 追加時に `now` を入れ、以降は取得が終わるたびに進める。null は
  /// 「まだ 1 度も取っていない」で、初回は `now` を入れて過去を遡らない。
  final int? lastNotificationFetchedAt;

  /// 最後に投稿が成功した時刻（ms）。リアクションのクールタイムの起点
  /// （design §6.2 / §9.3）。返信・引用など `notes/create` の成功でだけ進む。
  final int? lastPostedAt;

  /// `lastPostedAt + cooldown` のキャッシュ（design §9.3）。無くてもよい。
  /// 値が入っていれば [lastPostedAt] より優先する。
  final int? cooldownUntil;
  const AccountRow({
    required this.id,
    required this.host,
    required this.userId,
    required this.username,
    this.displayName,
    this.avatarUrl,
    required this.tokenRef,
    required this.addedAt,
    required this.isPrimary,
    this.lastNotificationFetchedAt,
    this.lastPostedAt,
    this.cooldownUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['host'] = Variable<String>(host);
    map['user_id'] = Variable<String>(userId);
    map['username'] = Variable<String>(username);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    map['token_ref'] = Variable<String>(tokenRef);
    map['added_at'] = Variable<int>(addedAt);
    map['is_primary'] = Variable<bool>(isPrimary);
    if (!nullToAbsent || lastNotificationFetchedAt != null) {
      map['last_notification_fetched_at'] = Variable<int>(
        lastNotificationFetchedAt,
      );
    }
    if (!nullToAbsent || lastPostedAt != null) {
      map['last_posted_at'] = Variable<int>(lastPostedAt);
    }
    if (!nullToAbsent || cooldownUntil != null) {
      map['cooldown_until'] = Variable<int>(cooldownUntil);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      host: Value(host),
      userId: Value(userId),
      username: Value(username),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      tokenRef: Value(tokenRef),
      addedAt: Value(addedAt),
      isPrimary: Value(isPrimary),
      lastNotificationFetchedAt:
          lastNotificationFetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastNotificationFetchedAt),
      lastPostedAt: lastPostedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPostedAt),
      cooldownUntil: cooldownUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(cooldownUntil),
    );
  }

  factory AccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<String>(json['id']),
      host: serializer.fromJson<String>(json['host']),
      userId: serializer.fromJson<String>(json['userId']),
      username: serializer.fromJson<String>(json['username']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      tokenRef: serializer.fromJson<String>(json['tokenRef']),
      addedAt: serializer.fromJson<int>(json['addedAt']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      lastNotificationFetchedAt: serializer.fromJson<int?>(
        json['lastNotificationFetchedAt'],
      ),
      lastPostedAt: serializer.fromJson<int?>(json['lastPostedAt']),
      cooldownUntil: serializer.fromJson<int?>(json['cooldownUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'host': serializer.toJson<String>(host),
      'userId': serializer.toJson<String>(userId),
      'username': serializer.toJson<String>(username),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'tokenRef': serializer.toJson<String>(tokenRef),
      'addedAt': serializer.toJson<int>(addedAt),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'lastNotificationFetchedAt': serializer.toJson<int?>(
        lastNotificationFetchedAt,
      ),
      'lastPostedAt': serializer.toJson<int?>(lastPostedAt),
      'cooldownUntil': serializer.toJson<int?>(cooldownUntil),
    };
  }

  AccountRow copyWith({
    String? id,
    String? host,
    String? userId,
    String? username,
    Value<String?> displayName = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    String? tokenRef,
    int? addedAt,
    bool? isPrimary,
    Value<int?> lastNotificationFetchedAt = const Value.absent(),
    Value<int?> lastPostedAt = const Value.absent(),
    Value<int?> cooldownUntil = const Value.absent(),
  }) => AccountRow(
    id: id ?? this.id,
    host: host ?? this.host,
    userId: userId ?? this.userId,
    username: username ?? this.username,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    tokenRef: tokenRef ?? this.tokenRef,
    addedAt: addedAt ?? this.addedAt,
    isPrimary: isPrimary ?? this.isPrimary,
    lastNotificationFetchedAt: lastNotificationFetchedAt.present
        ? lastNotificationFetchedAt.value
        : this.lastNotificationFetchedAt,
    lastPostedAt: lastPostedAt.present ? lastPostedAt.value : this.lastPostedAt,
    cooldownUntil: cooldownUntil.present
        ? cooldownUntil.value
        : this.cooldownUntil,
  );
  AccountRow copyWithCompanion(AccountsCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      host: data.host.present ? data.host.value : this.host,
      userId: data.userId.present ? data.userId.value : this.userId,
      username: data.username.present ? data.username.value : this.username,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      tokenRef: data.tokenRef.present ? data.tokenRef.value : this.tokenRef,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      lastNotificationFetchedAt: data.lastNotificationFetchedAt.present
          ? data.lastNotificationFetchedAt.value
          : this.lastNotificationFetchedAt,
      lastPostedAt: data.lastPostedAt.present
          ? data.lastPostedAt.value
          : this.lastPostedAt,
      cooldownUntil: data.cooldownUntil.present
          ? data.cooldownUntil.value
          : this.cooldownUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('host: $host, ')
          ..write('userId: $userId, ')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('tokenRef: $tokenRef, ')
          ..write('addedAt: $addedAt, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('lastNotificationFetchedAt: $lastNotificationFetchedAt, ')
          ..write('lastPostedAt: $lastPostedAt, ')
          ..write('cooldownUntil: $cooldownUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    host,
    userId,
    username,
    displayName,
    avatarUrl,
    tokenRef,
    addedAt,
    isPrimary,
    lastNotificationFetchedAt,
    lastPostedAt,
    cooldownUntil,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.host == this.host &&
          other.userId == this.userId &&
          other.username == this.username &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.tokenRef == this.tokenRef &&
          other.addedAt == this.addedAt &&
          other.isPrimary == this.isPrimary &&
          other.lastNotificationFetchedAt == this.lastNotificationFetchedAt &&
          other.lastPostedAt == this.lastPostedAt &&
          other.cooldownUntil == this.cooldownUntil);
}

class AccountsCompanion extends UpdateCompanion<AccountRow> {
  final Value<String> id;
  final Value<String> host;
  final Value<String> userId;
  final Value<String> username;
  final Value<String?> displayName;
  final Value<String?> avatarUrl;
  final Value<String> tokenRef;
  final Value<int> addedAt;
  final Value<bool> isPrimary;
  final Value<int?> lastNotificationFetchedAt;
  final Value<int?> lastPostedAt;
  final Value<int?> cooldownUntil;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.host = const Value.absent(),
    this.userId = const Value.absent(),
    this.username = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.tokenRef = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.lastNotificationFetchedAt = const Value.absent(),
    this.lastPostedAt = const Value.absent(),
    this.cooldownUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String host,
    required String userId,
    required String username,
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    required String tokenRef,
    required int addedAt,
    this.isPrimary = const Value.absent(),
    this.lastNotificationFetchedAt = const Value.absent(),
    this.lastPostedAt = const Value.absent(),
    this.cooldownUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       host = Value(host),
       userId = Value(userId),
       username = Value(username),
       tokenRef = Value(tokenRef),
       addedAt = Value(addedAt);
  static Insertable<AccountRow> custom({
    Expression<String>? id,
    Expression<String>? host,
    Expression<String>? userId,
    Expression<String>? username,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<String>? tokenRef,
    Expression<int>? addedAt,
    Expression<bool>? isPrimary,
    Expression<int>? lastNotificationFetchedAt,
    Expression<int>? lastPostedAt,
    Expression<int>? cooldownUntil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (host != null) 'host': host,
      if (userId != null) 'user_id': userId,
      if (username != null) 'username': username,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (tokenRef != null) 'token_ref': tokenRef,
      if (addedAt != null) 'added_at': addedAt,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (lastNotificationFetchedAt != null)
        'last_notification_fetched_at': lastNotificationFetchedAt,
      if (lastPostedAt != null) 'last_posted_at': lastPostedAt,
      if (cooldownUntil != null) 'cooldown_until': cooldownUntil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? host,
    Value<String>? userId,
    Value<String>? username,
    Value<String?>? displayName,
    Value<String?>? avatarUrl,
    Value<String>? tokenRef,
    Value<int>? addedAt,
    Value<bool>? isPrimary,
    Value<int?>? lastNotificationFetchedAt,
    Value<int?>? lastPostedAt,
    Value<int?>? cooldownUntil,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      host: host ?? this.host,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      tokenRef: tokenRef ?? this.tokenRef,
      addedAt: addedAt ?? this.addedAt,
      isPrimary: isPrimary ?? this.isPrimary,
      lastNotificationFetchedAt:
          lastNotificationFetchedAt ?? this.lastNotificationFetchedAt,
      lastPostedAt: lastPostedAt ?? this.lastPostedAt,
      cooldownUntil: cooldownUntil ?? this.cooldownUntil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (tokenRef.present) {
      map['token_ref'] = Variable<String>(tokenRef.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (lastNotificationFetchedAt.present) {
      map['last_notification_fetched_at'] = Variable<int>(
        lastNotificationFetchedAt.value,
      );
    }
    if (lastPostedAt.present) {
      map['last_posted_at'] = Variable<int>(lastPostedAt.value);
    }
    if (cooldownUntil.present) {
      map['cooldown_until'] = Variable<int>(cooldownUntil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('host: $host, ')
          ..write('userId: $userId, ')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('tokenRef: $tokenRef, ')
          ..write('addedAt: $addedAt, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('lastNotificationFetchedAt: $lastNotificationFetchedAt, ')
          ..write('lastPostedAt: $lastPostedAt, ')
          ..write('cooldownUntil: $cooldownUntil, ')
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
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _cwMeta = const VerificationMeta('cw');
  @override
  late final GeneratedColumn<String> cw = GeneratedColumn<String>(
    'cw',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('public'),
  );
  static const VerificationMeta _localOnlyMeta = const VerificationMeta(
    'localOnly',
  );
  @override
  late final GeneratedColumn<bool> localOnly = GeneratedColumn<bool>(
    'local_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("local_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _replyIdMeta = const VerificationMeta(
    'replyId',
  );
  @override
  late final GeneratedColumn<String> replyId = GeneratedColumn<String>(
    'reply_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _renoteIdMeta = const VerificationMeta(
    'renoteId',
  );
  @override
  late final GeneratedColumn<String> renoteId = GeneratedColumn<String>(
    'renote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localTagMeta = const VerificationMeta(
    'localTag',
  );
  @override
  late final GeneratedColumn<String> localTag = GeneratedColumn<String>(
    'local_tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaJsonMeta = const VerificationMeta(
    'mediaJson',
  );
  @override
  late final GeneratedColumn<String> mediaJson = GeneratedColumn<String>(
    'media_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMessageMeta = const VerificationMeta(
    'lastErrorMessage',
  );
  @override
  late final GeneratedColumn<String> lastErrorMessage = GeneratedColumn<String>(
    'last_error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<int> nextAttemptAt = GeneratedColumn<int>(
    'next_attempt_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentNoteIdMeta = const VerificationMeta(
    'sentNoteId',
  );
  @override
  late final GeneratedColumn<String> sentNoteId = GeneratedColumn<String>(
    'sent_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _queuedAtMeta = const VerificationMeta(
    'queuedAt',
  );
  @override
  late final GeneratedColumn<int> queuedAt = GeneratedColumn<int>(
    'queued_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sendingStartedAtMeta = const VerificationMeta(
    'sendingStartedAt',
  );
  @override
  late final GeneratedColumn<int> sendingStartedAt = GeneratedColumn<int>(
    'sending_started_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<int> sentAt = GeneratedColumn<int>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    body,
    cw,
    visibility,
    localOnly,
    replyId,
    renoteId,
    localTag,
    mediaJson,
    state,
    lastErrorCode,
    lastErrorMessage,
    attemptCount,
    nextAttemptAt,
    sentNoteId,
    createdAt,
    updatedAt,
    queuedAt,
    sendingStartedAt,
    sentAt,
  ];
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
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['text']!, _bodyMeta),
      );
    }
    if (data.containsKey('cw')) {
      context.handle(_cwMeta, cw.isAcceptableOrUnknown(data['cw']!, _cwMeta));
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    }
    if (data.containsKey('local_only')) {
      context.handle(
        _localOnlyMeta,
        localOnly.isAcceptableOrUnknown(data['local_only']!, _localOnlyMeta),
      );
    }
    if (data.containsKey('reply_id')) {
      context.handle(
        _replyIdMeta,
        replyId.isAcceptableOrUnknown(data['reply_id']!, _replyIdMeta),
      );
    }
    if (data.containsKey('renote_id')) {
      context.handle(
        _renoteIdMeta,
        renoteId.isAcceptableOrUnknown(data['renote_id']!, _renoteIdMeta),
      );
    }
    if (data.containsKey('local_tag')) {
      context.handle(
        _localTagMeta,
        localTag.isAcceptableOrUnknown(data['local_tag']!, _localTagMeta),
      );
    }
    if (data.containsKey('media_json')) {
      context.handle(
        _mediaJsonMeta,
        mediaJson.isAcceptableOrUnknown(data['media_json']!, _mediaJsonMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('last_error_message')) {
      context.handle(
        _lastErrorMessageMeta,
        lastErrorMessage.isAcceptableOrUnknown(
          data['last_error_message']!,
          _lastErrorMessageMeta,
        ),
      );
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('sent_note_id')) {
      context.handle(
        _sentNoteIdMeta,
        sentNoteId.isAcceptableOrUnknown(
          data['sent_note_id']!,
          _sentNoteIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('queued_at')) {
      context.handle(
        _queuedAtMeta,
        queuedAt.isAcceptableOrUnknown(data['queued_at']!, _queuedAtMeta),
      );
    }
    if (data.containsKey('sending_started_at')) {
      context.handle(
        _sendingStartedAtMeta,
        sendingStartedAt.isAcceptableOrUnknown(
          data['sending_started_at']!,
          _sendingStartedAtMeta,
        ),
      );
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      cw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cw'],
      ),
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      localOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}local_only'],
      )!,
      replyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reply_id'],
      ),
      renoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}renote_id'],
      ),
      localTag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_tag'],
      ),
      mediaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_json'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      lastErrorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_message'],
      ),
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_attempt_at'],
      ),
      sentNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sent_note_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      queuedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queued_at'],
      ),
      sendingStartedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sending_started_at'],
      ),
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sent_at'],
      ),
    );
  }

  @override
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final String id;
  final String accountId;
  final String body;
  final String? cw;
  final String visibility;
  final bool localOnly;
  final String? replyId;
  final String? renoteId;
  final String? localTag;

  /// `[{ localPath, mime, driveFileId?, isSensitive?, alt? }]`
  final String mediaJson;
  final String state;
  final String? lastErrorCode;
  final String? lastErrorMessage;
  final int attemptCount;
  final int? nextAttemptAt;
  final String? sentNoteId;
  final int createdAt;
  final int updatedAt;
  final int? queuedAt;
  final int? sendingStartedAt;
  final int? sentAt;
  const DraftRow({
    required this.id,
    required this.accountId,
    required this.body,
    this.cw,
    required this.visibility,
    required this.localOnly,
    this.replyId,
    this.renoteId,
    this.localTag,
    required this.mediaJson,
    required this.state,
    this.lastErrorCode,
    this.lastErrorMessage,
    required this.attemptCount,
    this.nextAttemptAt,
    this.sentNoteId,
    required this.createdAt,
    required this.updatedAt,
    this.queuedAt,
    this.sendingStartedAt,
    this.sentAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['text'] = Variable<String>(body);
    if (!nullToAbsent || cw != null) {
      map['cw'] = Variable<String>(cw);
    }
    map['visibility'] = Variable<String>(visibility);
    map['local_only'] = Variable<bool>(localOnly);
    if (!nullToAbsent || replyId != null) {
      map['reply_id'] = Variable<String>(replyId);
    }
    if (!nullToAbsent || renoteId != null) {
      map['renote_id'] = Variable<String>(renoteId);
    }
    if (!nullToAbsent || localTag != null) {
      map['local_tag'] = Variable<String>(localTag);
    }
    map['media_json'] = Variable<String>(mediaJson);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    if (!nullToAbsent || lastErrorMessage != null) {
      map['last_error_message'] = Variable<String>(lastErrorMessage);
    }
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt);
    }
    if (!nullToAbsent || sentNoteId != null) {
      map['sent_note_id'] = Variable<String>(sentNoteId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || queuedAt != null) {
      map['queued_at'] = Variable<int>(queuedAt);
    }
    if (!nullToAbsent || sendingStartedAt != null) {
      map['sending_started_at'] = Variable<int>(sendingStartedAt);
    }
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<int>(sentAt);
    }
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      body: Value(body),
      cw: cw == null && nullToAbsent ? const Value.absent() : Value(cw),
      visibility: Value(visibility),
      localOnly: Value(localOnly),
      replyId: replyId == null && nullToAbsent
          ? const Value.absent()
          : Value(replyId),
      renoteId: renoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(renoteId),
      localTag: localTag == null && nullToAbsent
          ? const Value.absent()
          : Value(localTag),
      mediaJson: Value(mediaJson),
      state: Value(state),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      lastErrorMessage: lastErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorMessage),
      attemptCount: Value(attemptCount),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      sentNoteId: sentNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(sentNoteId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      queuedAt: queuedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(queuedAt),
      sendingStartedAt: sendingStartedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sendingStartedAt),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
    );
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      body: serializer.fromJson<String>(json['body']),
      cw: serializer.fromJson<String?>(json['cw']),
      visibility: serializer.fromJson<String>(json['visibility']),
      localOnly: serializer.fromJson<bool>(json['localOnly']),
      replyId: serializer.fromJson<String?>(json['replyId']),
      renoteId: serializer.fromJson<String?>(json['renoteId']),
      localTag: serializer.fromJson<String?>(json['localTag']),
      mediaJson: serializer.fromJson<String>(json['mediaJson']),
      state: serializer.fromJson<String>(json['state']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      lastErrorMessage: serializer.fromJson<String?>(json['lastErrorMessage']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      nextAttemptAt: serializer.fromJson<int?>(json['nextAttemptAt']),
      sentNoteId: serializer.fromJson<String?>(json['sentNoteId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      queuedAt: serializer.fromJson<int?>(json['queuedAt']),
      sendingStartedAt: serializer.fromJson<int?>(json['sendingStartedAt']),
      sentAt: serializer.fromJson<int?>(json['sentAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'body': serializer.toJson<String>(body),
      'cw': serializer.toJson<String?>(cw),
      'visibility': serializer.toJson<String>(visibility),
      'localOnly': serializer.toJson<bool>(localOnly),
      'replyId': serializer.toJson<String?>(replyId),
      'renoteId': serializer.toJson<String?>(renoteId),
      'localTag': serializer.toJson<String?>(localTag),
      'mediaJson': serializer.toJson<String>(mediaJson),
      'state': serializer.toJson<String>(state),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'lastErrorMessage': serializer.toJson<String?>(lastErrorMessage),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'nextAttemptAt': serializer.toJson<int?>(nextAttemptAt),
      'sentNoteId': serializer.toJson<String?>(sentNoteId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'queuedAt': serializer.toJson<int?>(queuedAt),
      'sendingStartedAt': serializer.toJson<int?>(sendingStartedAt),
      'sentAt': serializer.toJson<int?>(sentAt),
    };
  }

  DraftRow copyWith({
    String? id,
    String? accountId,
    String? body,
    Value<String?> cw = const Value.absent(),
    String? visibility,
    bool? localOnly,
    Value<String?> replyId = const Value.absent(),
    Value<String?> renoteId = const Value.absent(),
    Value<String?> localTag = const Value.absent(),
    String? mediaJson,
    String? state,
    Value<String?> lastErrorCode = const Value.absent(),
    Value<String?> lastErrorMessage = const Value.absent(),
    int? attemptCount,
    Value<int?> nextAttemptAt = const Value.absent(),
    Value<String?> sentNoteId = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> queuedAt = const Value.absent(),
    Value<int?> sendingStartedAt = const Value.absent(),
    Value<int?> sentAt = const Value.absent(),
  }) => DraftRow(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    body: body ?? this.body,
    cw: cw.present ? cw.value : this.cw,
    visibility: visibility ?? this.visibility,
    localOnly: localOnly ?? this.localOnly,
    replyId: replyId.present ? replyId.value : this.replyId,
    renoteId: renoteId.present ? renoteId.value : this.renoteId,
    localTag: localTag.present ? localTag.value : this.localTag,
    mediaJson: mediaJson ?? this.mediaJson,
    state: state ?? this.state,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    lastErrorMessage: lastErrorMessage.present
        ? lastErrorMessage.value
        : this.lastErrorMessage,
    attemptCount: attemptCount ?? this.attemptCount,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    sentNoteId: sentNoteId.present ? sentNoteId.value : this.sentNoteId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    queuedAt: queuedAt.present ? queuedAt.value : this.queuedAt,
    sendingStartedAt: sendingStartedAt.present
        ? sendingStartedAt.value
        : this.sendingStartedAt,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
  );
  DraftRow copyWithCompanion(DraftsCompanion data) {
    return DraftRow(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      body: data.body.present ? data.body.value : this.body,
      cw: data.cw.present ? data.cw.value : this.cw,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      localOnly: data.localOnly.present ? data.localOnly.value : this.localOnly,
      replyId: data.replyId.present ? data.replyId.value : this.replyId,
      renoteId: data.renoteId.present ? data.renoteId.value : this.renoteId,
      localTag: data.localTag.present ? data.localTag.value : this.localTag,
      mediaJson: data.mediaJson.present ? data.mediaJson.value : this.mediaJson,
      state: data.state.present ? data.state.value : this.state,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      lastErrorMessage: data.lastErrorMessage.present
          ? data.lastErrorMessage.value
          : this.lastErrorMessage,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      sentNoteId: data.sentNoteId.present
          ? data.sentNoteId.value
          : this.sentNoteId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      queuedAt: data.queuedAt.present ? data.queuedAt.value : this.queuedAt,
      sendingStartedAt: data.sendingStartedAt.present
          ? data.sendingStartedAt.value
          : this.sendingStartedAt,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('body: $body, ')
          ..write('cw: $cw, ')
          ..write('visibility: $visibility, ')
          ..write('localOnly: $localOnly, ')
          ..write('replyId: $replyId, ')
          ..write('renoteId: $renoteId, ')
          ..write('localTag: $localTag, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('state: $state, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('sentNoteId: $sentNoteId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('sendingStartedAt: $sendingStartedAt, ')
          ..write('sentAt: $sentAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    accountId,
    body,
    cw,
    visibility,
    localOnly,
    replyId,
    renoteId,
    localTag,
    mediaJson,
    state,
    lastErrorCode,
    lastErrorMessage,
    attemptCount,
    nextAttemptAt,
    sentNoteId,
    createdAt,
    updatedAt,
    queuedAt,
    sendingStartedAt,
    sentAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.body == this.body &&
          other.cw == this.cw &&
          other.visibility == this.visibility &&
          other.localOnly == this.localOnly &&
          other.replyId == this.replyId &&
          other.renoteId == this.renoteId &&
          other.localTag == this.localTag &&
          other.mediaJson == this.mediaJson &&
          other.state == this.state &&
          other.lastErrorCode == this.lastErrorCode &&
          other.lastErrorMessage == this.lastErrorMessage &&
          other.attemptCount == this.attemptCount &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.sentNoteId == this.sentNoteId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.queuedAt == this.queuedAt &&
          other.sendingStartedAt == this.sendingStartedAt &&
          other.sentAt == this.sentAt);
}

class DraftsCompanion extends UpdateCompanion<DraftRow> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> body;
  final Value<String?> cw;
  final Value<String> visibility;
  final Value<bool> localOnly;
  final Value<String?> replyId;
  final Value<String?> renoteId;
  final Value<String?> localTag;
  final Value<String> mediaJson;
  final Value<String> state;
  final Value<String?> lastErrorCode;
  final Value<String?> lastErrorMessage;
  final Value<int> attemptCount;
  final Value<int?> nextAttemptAt;
  final Value<String?> sentNoteId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> queuedAt;
  final Value<int?> sendingStartedAt;
  final Value<int?> sentAt;
  final Value<int> rowid;
  const DraftsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.body = const Value.absent(),
    this.cw = const Value.absent(),
    this.visibility = const Value.absent(),
    this.localOnly = const Value.absent(),
    this.replyId = const Value.absent(),
    this.renoteId = const Value.absent(),
    this.localTag = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.state = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.sentNoteId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.queuedAt = const Value.absent(),
    this.sendingStartedAt = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required String id,
    required String accountId,
    this.body = const Value.absent(),
    this.cw = const Value.absent(),
    this.visibility = const Value.absent(),
    this.localOnly = const Value.absent(),
    this.replyId = const Value.absent(),
    this.renoteId = const Value.absent(),
    this.localTag = const Value.absent(),
    this.mediaJson = const Value.absent(),
    this.state = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.sentNoteId = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.queuedAt = const Value.absent(),
    this.sendingStartedAt = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DraftRow> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? body,
    Expression<String>? cw,
    Expression<String>? visibility,
    Expression<bool>? localOnly,
    Expression<String>? replyId,
    Expression<String>? renoteId,
    Expression<String>? localTag,
    Expression<String>? mediaJson,
    Expression<String>? state,
    Expression<String>? lastErrorCode,
    Expression<String>? lastErrorMessage,
    Expression<int>? attemptCount,
    Expression<int>? nextAttemptAt,
    Expression<String>? sentNoteId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? queuedAt,
    Expression<int>? sendingStartedAt,
    Expression<int>? sentAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (body != null) 'text': body,
      if (cw != null) 'cw': cw,
      if (visibility != null) 'visibility': visibility,
      if (localOnly != null) 'local_only': localOnly,
      if (replyId != null) 'reply_id': replyId,
      if (renoteId != null) 'renote_id': renoteId,
      if (localTag != null) 'local_tag': localTag,
      if (mediaJson != null) 'media_json': mediaJson,
      if (state != null) 'state': state,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (lastErrorMessage != null) 'last_error_message': lastErrorMessage,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (sentNoteId != null) 'sent_note_id': sentNoteId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (queuedAt != null) 'queued_at': queuedAt,
      if (sendingStartedAt != null) 'sending_started_at': sendingStartedAt,
      if (sentAt != null) 'sent_at': sentAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? body,
    Value<String?>? cw,
    Value<String>? visibility,
    Value<bool>? localOnly,
    Value<String?>? replyId,
    Value<String?>? renoteId,
    Value<String?>? localTag,
    Value<String>? mediaJson,
    Value<String>? state,
    Value<String?>? lastErrorCode,
    Value<String?>? lastErrorMessage,
    Value<int>? attemptCount,
    Value<int?>? nextAttemptAt,
    Value<String?>? sentNoteId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? queuedAt,
    Value<int?>? sendingStartedAt,
    Value<int?>? sentAt,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      body: body ?? this.body,
      cw: cw ?? this.cw,
      visibility: visibility ?? this.visibility,
      localOnly: localOnly ?? this.localOnly,
      replyId: replyId ?? this.replyId,
      renoteId: renoteId ?? this.renoteId,
      localTag: localTag ?? this.localTag,
      mediaJson: mediaJson ?? this.mediaJson,
      state: state ?? this.state,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      attemptCount: attemptCount ?? this.attemptCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      sentNoteId: sentNoteId ?? this.sentNoteId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      queuedAt: queuedAt ?? this.queuedAt,
      sendingStartedAt: sendingStartedAt ?? this.sendingStartedAt,
      sentAt: sentAt ?? this.sentAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (cw.present) {
      map['cw'] = Variable<String>(cw.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (localOnly.present) {
      map['local_only'] = Variable<bool>(localOnly.value);
    }
    if (replyId.present) {
      map['reply_id'] = Variable<String>(replyId.value);
    }
    if (renoteId.present) {
      map['renote_id'] = Variable<String>(renoteId.value);
    }
    if (localTag.present) {
      map['local_tag'] = Variable<String>(localTag.value);
    }
    if (mediaJson.present) {
      map['media_json'] = Variable<String>(mediaJson.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (lastErrorMessage.present) {
      map['last_error_message'] = Variable<String>(lastErrorMessage.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt.value);
    }
    if (sentNoteId.present) {
      map['sent_note_id'] = Variable<String>(sentNoteId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (queuedAt.present) {
      map['queued_at'] = Variable<int>(queuedAt.value);
    }
    if (sendingStartedAt.present) {
      map['sending_started_at'] = Variable<int>(sendingStartedAt.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<int>(sentAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('body: $body, ')
          ..write('cw: $cw, ')
          ..write('visibility: $visibility, ')
          ..write('localOnly: $localOnly, ')
          ..write('replyId: $replyId, ')
          ..write('renoteId: $renoteId, ')
          ..write('localTag: $localTag, ')
          ..write('mediaJson: $mediaJson, ')
          ..write('state: $state, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('sentNoteId: $sentNoteId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('queuedAt: $queuedAt, ')
          ..write('sendingStartedAt: $sendingStartedAt, ')
          ..write('sentAt: $sentAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, SettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _defaultVisibilityMeta = const VerificationMeta(
    'defaultVisibility',
  );
  @override
  late final GeneratedColumn<String> defaultVisibility =
      GeneratedColumn<String>(
        'default_visibility',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('public'),
      );
  static const VerificationMeta _defaultLocalOnlyMeta = const VerificationMeta(
    'defaultLocalOnly',
  );
  @override
  late final GeneratedColumn<bool> defaultLocalOnly = GeneratedColumn<bool>(
    'default_local_only',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("default_local_only" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reactionsEnabledMeta = const VerificationMeta(
    'reactionsEnabled',
  );
  @override
  late final GeneratedColumn<bool> reactionsEnabled = GeneratedColumn<bool>(
    'reactions_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reactions_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reactionDisplayPolicyMeta =
      const VerificationMeta('reactionDisplayPolicy');
  @override
  late final GeneratedColumn<String> reactionDisplayPolicy =
      GeneratedColumn<String>(
        'reaction_display_policy',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('mutual'),
      );
  static const VerificationMeta _draftStackEnabledMeta = const VerificationMeta(
    'draftStackEnabled',
  );
  @override
  late final GeneratedColumn<bool> draftStackEnabled = GeneratedColumn<bool>(
    'draft_stack_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("draft_stack_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    defaultVisibility,
    defaultLocalOnly,
    reactionsEnabled,
    reactionDisplayPolicy,
    draftStackEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('default_visibility')) {
      context.handle(
        _defaultVisibilityMeta,
        defaultVisibility.isAcceptableOrUnknown(
          data['default_visibility']!,
          _defaultVisibilityMeta,
        ),
      );
    }
    if (data.containsKey('default_local_only')) {
      context.handle(
        _defaultLocalOnlyMeta,
        defaultLocalOnly.isAcceptableOrUnknown(
          data['default_local_only']!,
          _defaultLocalOnlyMeta,
        ),
      );
    }
    if (data.containsKey('reactions_enabled')) {
      context.handle(
        _reactionsEnabledMeta,
        reactionsEnabled.isAcceptableOrUnknown(
          data['reactions_enabled']!,
          _reactionsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reaction_display_policy')) {
      context.handle(
        _reactionDisplayPolicyMeta,
        reactionDisplayPolicy.isAcceptableOrUnknown(
          data['reaction_display_policy']!,
          _reactionDisplayPolicyMeta,
        ),
      );
    }
    if (data.containsKey('draft_stack_enabled')) {
      context.handle(
        _draftStackEnabledMeta,
        draftStackEnabled.isAcceptableOrUnknown(
          data['draft_stack_enabled']!,
          _draftStackEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      defaultVisibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_visibility'],
      )!,
      defaultLocalOnly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}default_local_only'],
      )!,
      reactionsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reactions_enabled'],
      )!,
      reactionDisplayPolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reaction_display_policy'],
      )!,
      draftStackEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}draft_stack_enabled'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class SettingsRow extends DataClass implements Insertable<SettingsRow> {
  final int id;
  final String defaultVisibility;
  final bool defaultLocalOnly;

  /// 「リアクションと返信」の通知（design §6.1）。既定はオン。
  final bool reactionsEnabled;

  /// リアクションの表示ポリシー。`ReactionDisplayPolicy.wire`（design §6.3）。
  final String reactionDisplayPolicy;

  /// 下書きスタックの通知（design §6.1）。既定はオン。
  final bool draftStackEnabled;
  const SettingsRow({
    required this.id,
    required this.defaultVisibility,
    required this.defaultLocalOnly,
    required this.reactionsEnabled,
    required this.reactionDisplayPolicy,
    required this.draftStackEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['default_visibility'] = Variable<String>(defaultVisibility);
    map['default_local_only'] = Variable<bool>(defaultLocalOnly);
    map['reactions_enabled'] = Variable<bool>(reactionsEnabled);
    map['reaction_display_policy'] = Variable<String>(reactionDisplayPolicy);
    map['draft_stack_enabled'] = Variable<bool>(draftStackEnabled);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      defaultVisibility: Value(defaultVisibility),
      defaultLocalOnly: Value(defaultLocalOnly),
      reactionsEnabled: Value(reactionsEnabled),
      reactionDisplayPolicy: Value(reactionDisplayPolicy),
      draftStackEnabled: Value(draftStackEnabled),
    );
  }

  factory SettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRow(
      id: serializer.fromJson<int>(json['id']),
      defaultVisibility: serializer.fromJson<String>(json['defaultVisibility']),
      defaultLocalOnly: serializer.fromJson<bool>(json['defaultLocalOnly']),
      reactionsEnabled: serializer.fromJson<bool>(json['reactionsEnabled']),
      reactionDisplayPolicy: serializer.fromJson<String>(
        json['reactionDisplayPolicy'],
      ),
      draftStackEnabled: serializer.fromJson<bool>(json['draftStackEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'defaultVisibility': serializer.toJson<String>(defaultVisibility),
      'defaultLocalOnly': serializer.toJson<bool>(defaultLocalOnly),
      'reactionsEnabled': serializer.toJson<bool>(reactionsEnabled),
      'reactionDisplayPolicy': serializer.toJson<String>(reactionDisplayPolicy),
      'draftStackEnabled': serializer.toJson<bool>(draftStackEnabled),
    };
  }

  SettingsRow copyWith({
    int? id,
    String? defaultVisibility,
    bool? defaultLocalOnly,
    bool? reactionsEnabled,
    String? reactionDisplayPolicy,
    bool? draftStackEnabled,
  }) => SettingsRow(
    id: id ?? this.id,
    defaultVisibility: defaultVisibility ?? this.defaultVisibility,
    defaultLocalOnly: defaultLocalOnly ?? this.defaultLocalOnly,
    reactionsEnabled: reactionsEnabled ?? this.reactionsEnabled,
    reactionDisplayPolicy: reactionDisplayPolicy ?? this.reactionDisplayPolicy,
    draftStackEnabled: draftStackEnabled ?? this.draftStackEnabled,
  );
  SettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return SettingsRow(
      id: data.id.present ? data.id.value : this.id,
      defaultVisibility: data.defaultVisibility.present
          ? data.defaultVisibility.value
          : this.defaultVisibility,
      defaultLocalOnly: data.defaultLocalOnly.present
          ? data.defaultLocalOnly.value
          : this.defaultLocalOnly,
      reactionsEnabled: data.reactionsEnabled.present
          ? data.reactionsEnabled.value
          : this.reactionsEnabled,
      reactionDisplayPolicy: data.reactionDisplayPolicy.present
          ? data.reactionDisplayPolicy.value
          : this.reactionDisplayPolicy,
      draftStackEnabled: data.draftStackEnabled.present
          ? data.draftStackEnabled.value
          : this.draftStackEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRow(')
          ..write('id: $id, ')
          ..write('defaultVisibility: $defaultVisibility, ')
          ..write('defaultLocalOnly: $defaultLocalOnly, ')
          ..write('reactionsEnabled: $reactionsEnabled, ')
          ..write('reactionDisplayPolicy: $reactionDisplayPolicy, ')
          ..write('draftStackEnabled: $draftStackEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    defaultVisibility,
    defaultLocalOnly,
    reactionsEnabled,
    reactionDisplayPolicy,
    draftStackEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRow &&
          other.id == this.id &&
          other.defaultVisibility == this.defaultVisibility &&
          other.defaultLocalOnly == this.defaultLocalOnly &&
          other.reactionsEnabled == this.reactionsEnabled &&
          other.reactionDisplayPolicy == this.reactionDisplayPolicy &&
          other.draftStackEnabled == this.draftStackEnabled);
}

class AppSettingsCompanion extends UpdateCompanion<SettingsRow> {
  final Value<int> id;
  final Value<String> defaultVisibility;
  final Value<bool> defaultLocalOnly;
  final Value<bool> reactionsEnabled;
  final Value<String> reactionDisplayPolicy;
  final Value<bool> draftStackEnabled;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.defaultVisibility = const Value.absent(),
    this.defaultLocalOnly = const Value.absent(),
    this.reactionsEnabled = const Value.absent(),
    this.reactionDisplayPolicy = const Value.absent(),
    this.draftStackEnabled = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.defaultVisibility = const Value.absent(),
    this.defaultLocalOnly = const Value.absent(),
    this.reactionsEnabled = const Value.absent(),
    this.reactionDisplayPolicy = const Value.absent(),
    this.draftStackEnabled = const Value.absent(),
  });
  static Insertable<SettingsRow> custom({
    Expression<int>? id,
    Expression<String>? defaultVisibility,
    Expression<bool>? defaultLocalOnly,
    Expression<bool>? reactionsEnabled,
    Expression<String>? reactionDisplayPolicy,
    Expression<bool>? draftStackEnabled,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (defaultVisibility != null) 'default_visibility': defaultVisibility,
      if (defaultLocalOnly != null) 'default_local_only': defaultLocalOnly,
      if (reactionsEnabled != null) 'reactions_enabled': reactionsEnabled,
      if (reactionDisplayPolicy != null)
        'reaction_display_policy': reactionDisplayPolicy,
      if (draftStackEnabled != null) 'draft_stack_enabled': draftStackEnabled,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? defaultVisibility,
    Value<bool>? defaultLocalOnly,
    Value<bool>? reactionsEnabled,
    Value<String>? reactionDisplayPolicy,
    Value<bool>? draftStackEnabled,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      defaultVisibility: defaultVisibility ?? this.defaultVisibility,
      defaultLocalOnly: defaultLocalOnly ?? this.defaultLocalOnly,
      reactionsEnabled: reactionsEnabled ?? this.reactionsEnabled,
      reactionDisplayPolicy:
          reactionDisplayPolicy ?? this.reactionDisplayPolicy,
      draftStackEnabled: draftStackEnabled ?? this.draftStackEnabled,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (defaultVisibility.present) {
      map['default_visibility'] = Variable<String>(defaultVisibility.value);
    }
    if (defaultLocalOnly.present) {
      map['default_local_only'] = Variable<bool>(defaultLocalOnly.value);
    }
    if (reactionsEnabled.present) {
      map['reactions_enabled'] = Variable<bool>(reactionsEnabled.value);
    }
    if (reactionDisplayPolicy.present) {
      map['reaction_display_policy'] = Variable<String>(
        reactionDisplayPolicy.value,
      );
    }
    if (draftStackEnabled.present) {
      map['draft_stack_enabled'] = Variable<bool>(draftStackEnabled.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('defaultVisibility: $defaultVisibility, ')
          ..write('defaultLocalOnly: $defaultLocalOnly, ')
          ..write('reactionsEnabled: $reactionsEnabled, ')
          ..write('reactionDisplayPolicy: $reactionDisplayPolicy, ')
          ..write('draftStackEnabled: $draftStackEnabled')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTable extends Notifications
    with TableInfo<$NotificationsTable, NotificationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<String> notificationId = GeneratedColumn<String>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _myNoteIdMeta = const VerificationMeta(
    'myNoteId',
  );
  @override
  late final GeneratedColumn<String> myNoteId = GeneratedColumn<String>(
    'my_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reactionMeta = const VerificationMeta(
    'reaction',
  );
  @override
  late final GeneratedColumn<String> reaction = GeneratedColumn<String>(
    'reaction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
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
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notifiedAtMeta = const VerificationMeta(
    'notifiedAt',
  );
  @override
  late final GeneratedColumn<int> notifiedAt = GeneratedColumn<int>(
    'notified_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    notificationId,
    type,
    userId,
    noteId,
    myNoteId,
    reaction,
    payloadJson,
    createdAt,
    fetchedAt,
    notifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    }
    if (data.containsKey('my_note_id')) {
      context.handle(
        _myNoteIdMeta,
        myNoteId.isAcceptableOrUnknown(data['my_note_id']!, _myNoteIdMeta),
      );
    }
    if (data.containsKey('reaction')) {
      context.handle(
        _reactionMeta,
        reaction.isAcceptableOrUnknown(data['reaction']!, _reactionMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('notified_at')) {
      context.handle(
        _notifiedAtMeta,
        notifiedAt.isAcceptableOrUnknown(data['notified_at']!, _notifiedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      ),
      myNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_note_id'],
      ),
      reaction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reaction'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fetched_at'],
      )!,
      notifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notified_at'],
      ),
    );
  }

  @override
  $NotificationsTable createAlias(String alias) {
    return $NotificationsTable(attachedDatabase, alias);
  }
}

class NotificationRow extends DataClass implements Insertable<NotificationRow> {
  final String id;
  final String accountId;
  final String notificationId;
  final String type;
  final String? userId;
  final String? noteId;
  final String? myNoteId;
  final String? reaction;

  /// `i/notifications` の 1 件をそのまま。返信・引用の本文や CW を読む。
  final String payloadJson;

  /// 通知の時刻（ms）。サーバーの `createdAt`。
  final int createdAt;

  /// 端末に取り込んだ時刻（ms）。
  final int fetchedAt;

  /// 通知として出した時刻（ms）。null はまだ出していない（design §6.2）。
  /// 同じノートの追加分は、これが null の行だけを見て次のポーリングで更新する。
  final int? notifiedAt;
  const NotificationRow({
    required this.id,
    required this.accountId,
    required this.notificationId,
    required this.type,
    this.userId,
    this.noteId,
    this.myNoteId,
    this.reaction,
    required this.payloadJson,
    required this.createdAt,
    required this.fetchedAt,
    this.notifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['notification_id'] = Variable<String>(notificationId);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    if (!nullToAbsent || noteId != null) {
      map['note_id'] = Variable<String>(noteId);
    }
    if (!nullToAbsent || myNoteId != null) {
      map['my_note_id'] = Variable<String>(myNoteId);
    }
    if (!nullToAbsent || reaction != null) {
      map['reaction'] = Variable<String>(reaction);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<int>(createdAt);
    map['fetched_at'] = Variable<int>(fetchedAt);
    if (!nullToAbsent || notifiedAt != null) {
      map['notified_at'] = Variable<int>(notifiedAt);
    }
    return map;
  }

  NotificationsCompanion toCompanion(bool nullToAbsent) {
    return NotificationsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      notificationId: Value(notificationId),
      type: Value(type),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      noteId: noteId == null && nullToAbsent
          ? const Value.absent()
          : Value(noteId),
      myNoteId: myNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(myNoteId),
      reaction: reaction == null && nullToAbsent
          ? const Value.absent()
          : Value(reaction),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      fetchedAt: Value(fetchedAt),
      notifiedAt: notifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(notifiedAt),
    );
  }

  factory NotificationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationRow(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      notificationId: serializer.fromJson<String>(json['notificationId']),
      type: serializer.fromJson<String>(json['type']),
      userId: serializer.fromJson<String?>(json['userId']),
      noteId: serializer.fromJson<String?>(json['noteId']),
      myNoteId: serializer.fromJson<String?>(json['myNoteId']),
      reaction: serializer.fromJson<String?>(json['reaction']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
      notifiedAt: serializer.fromJson<int?>(json['notifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'notificationId': serializer.toJson<String>(notificationId),
      'type': serializer.toJson<String>(type),
      'userId': serializer.toJson<String?>(userId),
      'noteId': serializer.toJson<String?>(noteId),
      'myNoteId': serializer.toJson<String?>(myNoteId),
      'reaction': serializer.toJson<String?>(reaction),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
      'notifiedAt': serializer.toJson<int?>(notifiedAt),
    };
  }

  NotificationRow copyWith({
    String? id,
    String? accountId,
    String? notificationId,
    String? type,
    Value<String?> userId = const Value.absent(),
    Value<String?> noteId = const Value.absent(),
    Value<String?> myNoteId = const Value.absent(),
    Value<String?> reaction = const Value.absent(),
    String? payloadJson,
    int? createdAt,
    int? fetchedAt,
    Value<int?> notifiedAt = const Value.absent(),
  }) => NotificationRow(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    notificationId: notificationId ?? this.notificationId,
    type: type ?? this.type,
    userId: userId.present ? userId.value : this.userId,
    noteId: noteId.present ? noteId.value : this.noteId,
    myNoteId: myNoteId.present ? myNoteId.value : this.myNoteId,
    reaction: reaction.present ? reaction.value : this.reaction,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    notifiedAt: notifiedAt.present ? notifiedAt.value : this.notifiedAt,
  );
  NotificationRow copyWithCompanion(NotificationsCompanion data) {
    return NotificationRow(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      type: data.type.present ? data.type.value : this.type,
      userId: data.userId.present ? data.userId.value : this.userId,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      myNoteId: data.myNoteId.present ? data.myNoteId.value : this.myNoteId,
      reaction: data.reaction.present ? data.reaction.value : this.reaction,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      notifiedAt: data.notifiedAt.present
          ? data.notifiedAt.value
          : this.notifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationRow(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('notificationId: $notificationId, ')
          ..write('type: $type, ')
          ..write('userId: $userId, ')
          ..write('noteId: $noteId, ')
          ..write('myNoteId: $myNoteId, ')
          ..write('reaction: $reaction, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('notifiedAt: $notifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    notificationId,
    type,
    userId,
    noteId,
    myNoteId,
    reaction,
    payloadJson,
    createdAt,
    fetchedAt,
    notifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationRow &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.notificationId == this.notificationId &&
          other.type == this.type &&
          other.userId == this.userId &&
          other.noteId == this.noteId &&
          other.myNoteId == this.myNoteId &&
          other.reaction == this.reaction &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.fetchedAt == this.fetchedAt &&
          other.notifiedAt == this.notifiedAt);
}

class NotificationsCompanion extends UpdateCompanion<NotificationRow> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> notificationId;
  final Value<String> type;
  final Value<String?> userId;
  final Value<String?> noteId;
  final Value<String?> myNoteId;
  final Value<String?> reaction;
  final Value<String> payloadJson;
  final Value<int> createdAt;
  final Value<int> fetchedAt;
  final Value<int?> notifiedAt;
  final Value<int> rowid;
  const NotificationsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.type = const Value.absent(),
    this.userId = const Value.absent(),
    this.noteId = const Value.absent(),
    this.myNoteId = const Value.absent(),
    this.reaction = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationsCompanion.insert({
    required String id,
    required String accountId,
    required String notificationId,
    required String type,
    this.userId = const Value.absent(),
    this.noteId = const Value.absent(),
    this.myNoteId = const Value.absent(),
    this.reaction = const Value.absent(),
    required String payloadJson,
    required int createdAt,
    required int fetchedAt,
    this.notifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       notificationId = Value(notificationId),
       type = Value(type),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt),
       fetchedAt = Value(fetchedAt);
  static Insertable<NotificationRow> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? notificationId,
    Expression<String>? type,
    Expression<String>? userId,
    Expression<String>? noteId,
    Expression<String>? myNoteId,
    Expression<String>? reaction,
    Expression<String>? payloadJson,
    Expression<int>? createdAt,
    Expression<int>? fetchedAt,
    Expression<int>? notifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (notificationId != null) 'notification_id': notificationId,
      if (type != null) 'type': type,
      if (userId != null) 'user_id': userId,
      if (noteId != null) 'note_id': noteId,
      if (myNoteId != null) 'my_note_id': myNoteId,
      if (reaction != null) 'reaction': reaction,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (notifiedAt != null) 'notified_at': notifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? notificationId,
    Value<String>? type,
    Value<String?>? userId,
    Value<String?>? noteId,
    Value<String?>? myNoteId,
    Value<String?>? reaction,
    Value<String>? payloadJson,
    Value<int>? createdAt,
    Value<int>? fetchedAt,
    Value<int?>? notifiedAt,
    Value<int>? rowid,
  }) {
    return NotificationsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      notificationId: notificationId ?? this.notificationId,
      type: type ?? this.type,
      userId: userId ?? this.userId,
      noteId: noteId ?? this.noteId,
      myNoteId: myNoteId ?? this.myNoteId,
      reaction: reaction ?? this.reaction,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      notifiedAt: notifiedAt ?? this.notifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<String>(notificationId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (myNoteId.present) {
      map['my_note_id'] = Variable<String>(myNoteId.value);
    }
    if (reaction.present) {
      map['reaction'] = Variable<String>(reaction.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (notifiedAt.present) {
      map['notified_at'] = Variable<int>(notifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('notificationId: $notificationId, ')
          ..write('type: $type, ')
          ..write('userId: $userId, ')
          ..write('noteId: $noteId, ')
          ..write('myNoteId: $myNoteId, ')
          ..write('reaction: $reaction, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RelationsTable extends Relations
    with TableInfo<$RelationsTable, RelationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RelationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFollowingMeta = const VerificationMeta(
    'isFollowing',
  );
  @override
  late final GeneratedColumn<bool> isFollowing = GeneratedColumn<bool>(
    'is_following',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_following" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFollowedMeta = const VerificationMeta(
    'isFollowed',
  );
  @override
  late final GeneratedColumn<bool> isFollowed = GeneratedColumn<bool>(
    'is_followed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_followed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isBlockingMeta = const VerificationMeta(
    'isBlocking',
  );
  @override
  late final GeneratedColumn<bool> isBlocking = GeneratedColumn<bool>(
    'is_blocking',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_blocking" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isBlockedMeta = const VerificationMeta(
    'isBlocked',
  );
  @override
  late final GeneratedColumn<bool> isBlocked = GeneratedColumn<bool>(
    'is_blocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_blocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<int> cachedAt = GeneratedColumn<int>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    userId,
    isFollowing,
    isFollowed,
    isBlocking,
    isBlocked,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'relations';
  @override
  VerificationContext validateIntegrity(
    Insertable<RelationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('is_following')) {
      context.handle(
        _isFollowingMeta,
        isFollowing.isAcceptableOrUnknown(
          data['is_following']!,
          _isFollowingMeta,
        ),
      );
    }
    if (data.containsKey('is_followed')) {
      context.handle(
        _isFollowedMeta,
        isFollowed.isAcceptableOrUnknown(data['is_followed']!, _isFollowedMeta),
      );
    }
    if (data.containsKey('is_blocking')) {
      context.handle(
        _isBlockingMeta,
        isBlocking.isAcceptableOrUnknown(data['is_blocking']!, _isBlockingMeta),
      );
    }
    if (data.containsKey('is_blocked')) {
      context.handle(
        _isBlockedMeta,
        isBlocked.isAcceptableOrUnknown(data['is_blocked']!, _isBlockedMeta),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, userId};
  @override
  RelationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RelationRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      isFollowing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_following'],
      )!,
      isFollowed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_followed'],
      )!,
      isBlocking: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_blocking'],
      )!,
      isBlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_blocked'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $RelationsTable createAlias(String alias) {
    return $RelationsTable(attachedDatabase, alias);
  }
}

class RelationRow extends DataClass implements Insertable<RelationRow> {
  final String accountId;
  final String userId;
  final bool isFollowing;
  final bool isFollowed;
  final bool isBlocking;
  final bool isBlocked;

  /// 取得した時刻（ms）。24 時間を過ぎたら取り直す。
  final int cachedAt;
  const RelationRow({
    required this.accountId,
    required this.userId,
    required this.isFollowing,
    required this.isFollowed,
    required this.isBlocking,
    required this.isBlocked,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['user_id'] = Variable<String>(userId);
    map['is_following'] = Variable<bool>(isFollowing);
    map['is_followed'] = Variable<bool>(isFollowed);
    map['is_blocking'] = Variable<bool>(isBlocking);
    map['is_blocked'] = Variable<bool>(isBlocked);
    map['cached_at'] = Variable<int>(cachedAt);
    return map;
  }

  RelationsCompanion toCompanion(bool nullToAbsent) {
    return RelationsCompanion(
      accountId: Value(accountId),
      userId: Value(userId),
      isFollowing: Value(isFollowing),
      isFollowed: Value(isFollowed),
      isBlocking: Value(isBlocking),
      isBlocked: Value(isBlocked),
      cachedAt: Value(cachedAt),
    );
  }

  factory RelationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RelationRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      userId: serializer.fromJson<String>(json['userId']),
      isFollowing: serializer.fromJson<bool>(json['isFollowing']),
      isFollowed: serializer.fromJson<bool>(json['isFollowed']),
      isBlocking: serializer.fromJson<bool>(json['isBlocking']),
      isBlocked: serializer.fromJson<bool>(json['isBlocked']),
      cachedAt: serializer.fromJson<int>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'userId': serializer.toJson<String>(userId),
      'isFollowing': serializer.toJson<bool>(isFollowing),
      'isFollowed': serializer.toJson<bool>(isFollowed),
      'isBlocking': serializer.toJson<bool>(isBlocking),
      'isBlocked': serializer.toJson<bool>(isBlocked),
      'cachedAt': serializer.toJson<int>(cachedAt),
    };
  }

  RelationRow copyWith({
    String? accountId,
    String? userId,
    bool? isFollowing,
    bool? isFollowed,
    bool? isBlocking,
    bool? isBlocked,
    int? cachedAt,
  }) => RelationRow(
    accountId: accountId ?? this.accountId,
    userId: userId ?? this.userId,
    isFollowing: isFollowing ?? this.isFollowing,
    isFollowed: isFollowed ?? this.isFollowed,
    isBlocking: isBlocking ?? this.isBlocking,
    isBlocked: isBlocked ?? this.isBlocked,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  RelationRow copyWithCompanion(RelationsCompanion data) {
    return RelationRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      userId: data.userId.present ? data.userId.value : this.userId,
      isFollowing: data.isFollowing.present
          ? data.isFollowing.value
          : this.isFollowing,
      isFollowed: data.isFollowed.present
          ? data.isFollowed.value
          : this.isFollowed,
      isBlocking: data.isBlocking.present
          ? data.isBlocking.value
          : this.isBlocking,
      isBlocked: data.isBlocked.present ? data.isBlocked.value : this.isBlocked,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RelationRow(')
          ..write('accountId: $accountId, ')
          ..write('userId: $userId, ')
          ..write('isFollowing: $isFollowing, ')
          ..write('isFollowed: $isFollowed, ')
          ..write('isBlocking: $isBlocking, ')
          ..write('isBlocked: $isBlocked, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    accountId,
    userId,
    isFollowing,
    isFollowed,
    isBlocking,
    isBlocked,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RelationRow &&
          other.accountId == this.accountId &&
          other.userId == this.userId &&
          other.isFollowing == this.isFollowing &&
          other.isFollowed == this.isFollowed &&
          other.isBlocking == this.isBlocking &&
          other.isBlocked == this.isBlocked &&
          other.cachedAt == this.cachedAt);
}

class RelationsCompanion extends UpdateCompanion<RelationRow> {
  final Value<String> accountId;
  final Value<String> userId;
  final Value<bool> isFollowing;
  final Value<bool> isFollowed;
  final Value<bool> isBlocking;
  final Value<bool> isBlocked;
  final Value<int> cachedAt;
  final Value<int> rowid;
  const RelationsCompanion({
    this.accountId = const Value.absent(),
    this.userId = const Value.absent(),
    this.isFollowing = const Value.absent(),
    this.isFollowed = const Value.absent(),
    this.isBlocking = const Value.absent(),
    this.isBlocked = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RelationsCompanion.insert({
    required String accountId,
    required String userId,
    this.isFollowing = const Value.absent(),
    this.isFollowed = const Value.absent(),
    this.isBlocking = const Value.absent(),
    this.isBlocked = const Value.absent(),
    required int cachedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       userId = Value(userId),
       cachedAt = Value(cachedAt);
  static Insertable<RelationRow> custom({
    Expression<String>? accountId,
    Expression<String>? userId,
    Expression<bool>? isFollowing,
    Expression<bool>? isFollowed,
    Expression<bool>? isBlocking,
    Expression<bool>? isBlocked,
    Expression<int>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (userId != null) 'user_id': userId,
      if (isFollowing != null) 'is_following': isFollowing,
      if (isFollowed != null) 'is_followed': isFollowed,
      if (isBlocking != null) 'is_blocking': isBlocking,
      if (isBlocked != null) 'is_blocked': isBlocked,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RelationsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? userId,
    Value<bool>? isFollowing,
    Value<bool>? isFollowed,
    Value<bool>? isBlocking,
    Value<bool>? isBlocked,
    Value<int>? cachedAt,
    Value<int>? rowid,
  }) {
    return RelationsCompanion(
      accountId: accountId ?? this.accountId,
      userId: userId ?? this.userId,
      isFollowing: isFollowing ?? this.isFollowing,
      isFollowed: isFollowed ?? this.isFollowed,
      isBlocking: isBlocking ?? this.isBlocking,
      isBlocked: isBlocked ?? this.isBlocked,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (isFollowing.present) {
      map['is_following'] = Variable<bool>(isFollowing.value);
    }
    if (isFollowed.present) {
      map['is_followed'] = Variable<bool>(isFollowed.value);
    }
    if (isBlocking.present) {
      map['is_blocking'] = Variable<bool>(isBlocking.value);
    }
    if (isBlocked.present) {
      map['is_blocked'] = Variable<bool>(isBlocked.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<int>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RelationsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('userId: $userId, ')
          ..write('isFollowing: $isFollowing, ')
          ..write('isFollowed: $isFollowed, ')
          ..write('isBlocking: $isBlocking, ')
          ..write('isBlocked: $isBlocked, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteNotificationsTable extends NoteNotifications
    with TableInfo<$NoteNotificationsTable, NoteNotificationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteNotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _myNoteIdMeta = const VerificationMeta(
    'myNoteId',
  );
  @override
  late final GeneratedColumn<String> myNoteId = GeneratedColumn<String>(
    'my_note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _androidIdMeta = const VerificationMeta(
    'androidId',
  );
  @override
  late final GeneratedColumn<int> androidId = GeneratedColumn<int>(
    'android_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNotifiedAtMeta = const VerificationMeta(
    'lastNotifiedAt',
  );
  @override
  late final GeneratedColumn<int> lastNotifiedAt = GeneratedColumn<int>(
    'last_notified_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hiddenReactionCountMeta =
      const VerificationMeta('hiddenReactionCount');
  @override
  late final GeneratedColumn<int> hiddenReactionCount = GeneratedColumn<int>(
    'hidden_reaction_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    myNoteId,
    androidId,
    lastNotifiedAt,
    hiddenReactionCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteNotificationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('my_note_id')) {
      context.handle(
        _myNoteIdMeta,
        myNoteId.isAcceptableOrUnknown(data['my_note_id']!, _myNoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_myNoteIdMeta);
    }
    if (data.containsKey('android_id')) {
      context.handle(
        _androidIdMeta,
        androidId.isAcceptableOrUnknown(data['android_id']!, _androidIdMeta),
      );
    } else if (isInserting) {
      context.missing(_androidIdMeta);
    }
    if (data.containsKey('last_notified_at')) {
      context.handle(
        _lastNotifiedAtMeta,
        lastNotifiedAt.isAcceptableOrUnknown(
          data['last_notified_at']!,
          _lastNotifiedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastNotifiedAtMeta);
    }
    if (data.containsKey('hidden_reaction_count')) {
      context.handle(
        _hiddenReactionCountMeta,
        hiddenReactionCount.isAcceptableOrUnknown(
          data['hidden_reaction_count']!,
          _hiddenReactionCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, myNoteId};
  @override
  NoteNotificationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteNotificationRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      myNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_note_id'],
      )!,
      androidId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}android_id'],
      )!,
      lastNotifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_notified_at'],
      )!,
      hiddenReactionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hidden_reaction_count'],
      )!,
    );
  }

  @override
  $NoteNotificationsTable createAlias(String alias) {
    return $NoteNotificationsTable(attachedDatabase, alias);
  }
}

class NoteNotificationRow extends DataClass
    implements Insertable<NoteNotificationRow> {
  final String accountId;
  final String myNoteId;
  final int androidId;

  /// 最後に通知を出した（更新した）時刻（ms）。
  final int lastNotifiedAt;

  /// 直近の通知で「非表示」と数えたリアクションの件数（design §6.3）。
  final int hiddenReactionCount;
  const NoteNotificationRow({
    required this.accountId,
    required this.myNoteId,
    required this.androidId,
    required this.lastNotifiedAt,
    required this.hiddenReactionCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['my_note_id'] = Variable<String>(myNoteId);
    map['android_id'] = Variable<int>(androidId);
    map['last_notified_at'] = Variable<int>(lastNotifiedAt);
    map['hidden_reaction_count'] = Variable<int>(hiddenReactionCount);
    return map;
  }

  NoteNotificationsCompanion toCompanion(bool nullToAbsent) {
    return NoteNotificationsCompanion(
      accountId: Value(accountId),
      myNoteId: Value(myNoteId),
      androidId: Value(androidId),
      lastNotifiedAt: Value(lastNotifiedAt),
      hiddenReactionCount: Value(hiddenReactionCount),
    );
  }

  factory NoteNotificationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteNotificationRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      myNoteId: serializer.fromJson<String>(json['myNoteId']),
      androidId: serializer.fromJson<int>(json['androidId']),
      lastNotifiedAt: serializer.fromJson<int>(json['lastNotifiedAt']),
      hiddenReactionCount: serializer.fromJson<int>(
        json['hiddenReactionCount'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'myNoteId': serializer.toJson<String>(myNoteId),
      'androidId': serializer.toJson<int>(androidId),
      'lastNotifiedAt': serializer.toJson<int>(lastNotifiedAt),
      'hiddenReactionCount': serializer.toJson<int>(hiddenReactionCount),
    };
  }

  NoteNotificationRow copyWith({
    String? accountId,
    String? myNoteId,
    int? androidId,
    int? lastNotifiedAt,
    int? hiddenReactionCount,
  }) => NoteNotificationRow(
    accountId: accountId ?? this.accountId,
    myNoteId: myNoteId ?? this.myNoteId,
    androidId: androidId ?? this.androidId,
    lastNotifiedAt: lastNotifiedAt ?? this.lastNotifiedAt,
    hiddenReactionCount: hiddenReactionCount ?? this.hiddenReactionCount,
  );
  NoteNotificationRow copyWithCompanion(NoteNotificationsCompanion data) {
    return NoteNotificationRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      myNoteId: data.myNoteId.present ? data.myNoteId.value : this.myNoteId,
      androidId: data.androidId.present ? data.androidId.value : this.androidId,
      lastNotifiedAt: data.lastNotifiedAt.present
          ? data.lastNotifiedAt.value
          : this.lastNotifiedAt,
      hiddenReactionCount: data.hiddenReactionCount.present
          ? data.hiddenReactionCount.value
          : this.hiddenReactionCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteNotificationRow(')
          ..write('accountId: $accountId, ')
          ..write('myNoteId: $myNoteId, ')
          ..write('androidId: $androidId, ')
          ..write('lastNotifiedAt: $lastNotifiedAt, ')
          ..write('hiddenReactionCount: $hiddenReactionCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    accountId,
    myNoteId,
    androidId,
    lastNotifiedAt,
    hiddenReactionCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteNotificationRow &&
          other.accountId == this.accountId &&
          other.myNoteId == this.myNoteId &&
          other.androidId == this.androidId &&
          other.lastNotifiedAt == this.lastNotifiedAt &&
          other.hiddenReactionCount == this.hiddenReactionCount);
}

class NoteNotificationsCompanion extends UpdateCompanion<NoteNotificationRow> {
  final Value<String> accountId;
  final Value<String> myNoteId;
  final Value<int> androidId;
  final Value<int> lastNotifiedAt;
  final Value<int> hiddenReactionCount;
  final Value<int> rowid;
  const NoteNotificationsCompanion({
    this.accountId = const Value.absent(),
    this.myNoteId = const Value.absent(),
    this.androidId = const Value.absent(),
    this.lastNotifiedAt = const Value.absent(),
    this.hiddenReactionCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteNotificationsCompanion.insert({
    required String accountId,
    required String myNoteId,
    required int androidId,
    required int lastNotifiedAt,
    this.hiddenReactionCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       myNoteId = Value(myNoteId),
       androidId = Value(androidId),
       lastNotifiedAt = Value(lastNotifiedAt);
  static Insertable<NoteNotificationRow> custom({
    Expression<String>? accountId,
    Expression<String>? myNoteId,
    Expression<int>? androidId,
    Expression<int>? lastNotifiedAt,
    Expression<int>? hiddenReactionCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (myNoteId != null) 'my_note_id': myNoteId,
      if (androidId != null) 'android_id': androidId,
      if (lastNotifiedAt != null) 'last_notified_at': lastNotifiedAt,
      if (hiddenReactionCount != null)
        'hidden_reaction_count': hiddenReactionCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteNotificationsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? myNoteId,
    Value<int>? androidId,
    Value<int>? lastNotifiedAt,
    Value<int>? hiddenReactionCount,
    Value<int>? rowid,
  }) {
    return NoteNotificationsCompanion(
      accountId: accountId ?? this.accountId,
      myNoteId: myNoteId ?? this.myNoteId,
      androidId: androidId ?? this.androidId,
      lastNotifiedAt: lastNotifiedAt ?? this.lastNotifiedAt,
      hiddenReactionCount: hiddenReactionCount ?? this.hiddenReactionCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (myNoteId.present) {
      map['my_note_id'] = Variable<String>(myNoteId.value);
    }
    if (androidId.present) {
      map['android_id'] = Variable<int>(androidId.value);
    }
    if (lastNotifiedAt.present) {
      map['last_notified_at'] = Variable<int>(lastNotifiedAt.value);
    }
    if (hiddenReactionCount.present) {
      map['hidden_reaction_count'] = Variable<int>(hiddenReactionCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteNotificationsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('myNoteId: $myNoteId, ')
          ..write('androidId: $androidId, ')
          ..write('lastNotifiedAt: $lastNotifiedAt, ')
          ..write('hiddenReactionCount: $hiddenReactionCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteProbeStatesTable extends NoteProbeStates
    with TableInfo<$NoteProbeStatesTable, NoteProbeStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteProbeStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _myNoteIdMeta = const VerificationMeta(
    'myNoteId',
  );
  @override
  late final GeneratedColumn<String> myNoteId = GeneratedColumn<String>(
    'my_note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _probedAtMeta = const VerificationMeta(
    'probedAt',
  );
  @override
  late final GeneratedColumn<int> probedAt = GeneratedColumn<int>(
    'probed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [accountId, myNoteId, probedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_probe_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteProbeStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('my_note_id')) {
      context.handle(
        _myNoteIdMeta,
        myNoteId.isAcceptableOrUnknown(data['my_note_id']!, _myNoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_myNoteIdMeta);
    }
    if (data.containsKey('probed_at')) {
      context.handle(
        _probedAtMeta,
        probedAt.isAcceptableOrUnknown(data['probed_at']!, _probedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_probedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, myNoteId};
  @override
  NoteProbeStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteProbeStateRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      myNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_note_id'],
      )!,
      probedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}probed_at'],
      )!,
    );
  }

  @override
  $NoteProbeStatesTable createAlias(String alias) {
    return $NoteProbeStatesTable(attachedDatabase, alias);
  }
}

class NoteProbeStateRow extends DataClass
    implements Insertable<NoteProbeStateRow> {
  final String accountId;
  final String myNoteId;

  /// プローブが成功した時刻（ms）。立っていれば再実行しない。
  final int probedAt;
  const NoteProbeStateRow({
    required this.accountId,
    required this.myNoteId,
    required this.probedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['my_note_id'] = Variable<String>(myNoteId);
    map['probed_at'] = Variable<int>(probedAt);
    return map;
  }

  NoteProbeStatesCompanion toCompanion(bool nullToAbsent) {
    return NoteProbeStatesCompanion(
      accountId: Value(accountId),
      myNoteId: Value(myNoteId),
      probedAt: Value(probedAt),
    );
  }

  factory NoteProbeStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteProbeStateRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      myNoteId: serializer.fromJson<String>(json['myNoteId']),
      probedAt: serializer.fromJson<int>(json['probedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'myNoteId': serializer.toJson<String>(myNoteId),
      'probedAt': serializer.toJson<int>(probedAt),
    };
  }

  NoteProbeStateRow copyWith({
    String? accountId,
    String? myNoteId,
    int? probedAt,
  }) => NoteProbeStateRow(
    accountId: accountId ?? this.accountId,
    myNoteId: myNoteId ?? this.myNoteId,
    probedAt: probedAt ?? this.probedAt,
  );
  NoteProbeStateRow copyWithCompanion(NoteProbeStatesCompanion data) {
    return NoteProbeStateRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      myNoteId: data.myNoteId.present ? data.myNoteId.value : this.myNoteId,
      probedAt: data.probedAt.present ? data.probedAt.value : this.probedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteProbeStateRow(')
          ..write('accountId: $accountId, ')
          ..write('myNoteId: $myNoteId, ')
          ..write('probedAt: $probedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountId, myNoteId, probedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteProbeStateRow &&
          other.accountId == this.accountId &&
          other.myNoteId == this.myNoteId &&
          other.probedAt == this.probedAt);
}

class NoteProbeStatesCompanion extends UpdateCompanion<NoteProbeStateRow> {
  final Value<String> accountId;
  final Value<String> myNoteId;
  final Value<int> probedAt;
  final Value<int> rowid;
  const NoteProbeStatesCompanion({
    this.accountId = const Value.absent(),
    this.myNoteId = const Value.absent(),
    this.probedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteProbeStatesCompanion.insert({
    required String accountId,
    required String myNoteId,
    required int probedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       myNoteId = Value(myNoteId),
       probedAt = Value(probedAt);
  static Insertable<NoteProbeStateRow> custom({
    Expression<String>? accountId,
    Expression<String>? myNoteId,
    Expression<int>? probedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (myNoteId != null) 'my_note_id': myNoteId,
      if (probedAt != null) 'probed_at': probedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteProbeStatesCompanion copyWith({
    Value<String>? accountId,
    Value<String>? myNoteId,
    Value<int>? probedAt,
    Value<int>? rowid,
  }) {
    return NoteProbeStatesCompanion(
      accountId: accountId ?? this.accountId,
      myNoteId: myNoteId ?? this.myNoteId,
      probedAt: probedAt ?? this.probedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (myNoteId.present) {
      map['my_note_id'] = Variable<String>(myNoteId.value);
    }
    if (probedAt.present) {
      map['probed_at'] = Variable<int>(probedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteProbeStatesCompanion(')
          ..write('accountId: $accountId, ')
          ..write('myNoteId: $myNoteId, ')
          ..write('probedAt: $probedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeenNotesTable extends SeenNotes
    with TableInfo<$SeenNotesTable, SeenNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeenNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstSeenAtMeta = const VerificationMeta(
    'firstSeenAt',
  );
  @override
  late final GeneratedColumn<int> firstSeenAt = GeneratedColumn<int>(
    'first_seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [accountId, noteId, firstSeenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seen_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeenNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('first_seen_at')) {
      context.handle(
        _firstSeenAtMeta,
        firstSeenAt.isAcceptableOrUnknown(
          data['first_seen_at']!,
          _firstSeenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstSeenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, noteId};
  @override
  SeenNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeenNoteRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      firstSeenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_seen_at'],
      )!,
    );
  }

  @override
  $SeenNotesTable createAlias(String alias) {
    return $SeenNotesTable(attachedDatabase, alias);
  }
}

class SeenNoteRow extends DataClass implements Insertable<SeenNoteRow> {
  final String accountId;
  final String noteId;
  final int firstSeenAt;
  const SeenNoteRow({
    required this.accountId,
    required this.noteId,
    required this.firstSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['note_id'] = Variable<String>(noteId);
    map['first_seen_at'] = Variable<int>(firstSeenAt);
    return map;
  }

  SeenNotesCompanion toCompanion(bool nullToAbsent) {
    return SeenNotesCompanion(
      accountId: Value(accountId),
      noteId: Value(noteId),
      firstSeenAt: Value(firstSeenAt),
    );
  }

  factory SeenNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeenNoteRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      noteId: serializer.fromJson<String>(json['noteId']),
      firstSeenAt: serializer.fromJson<int>(json['firstSeenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'noteId': serializer.toJson<String>(noteId),
      'firstSeenAt': serializer.toJson<int>(firstSeenAt),
    };
  }

  SeenNoteRow copyWith({String? accountId, String? noteId, int? firstSeenAt}) =>
      SeenNoteRow(
        accountId: accountId ?? this.accountId,
        noteId: noteId ?? this.noteId,
        firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      );
  SeenNoteRow copyWithCompanion(SeenNotesCompanion data) {
    return SeenNoteRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      firstSeenAt: data.firstSeenAt.present
          ? data.firstSeenAt.value
          : this.firstSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeenNoteRow(')
          ..write('accountId: $accountId, ')
          ..write('noteId: $noteId, ')
          ..write('firstSeenAt: $firstSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountId, noteId, firstSeenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeenNoteRow &&
          other.accountId == this.accountId &&
          other.noteId == this.noteId &&
          other.firstSeenAt == this.firstSeenAt);
}

class SeenNotesCompanion extends UpdateCompanion<SeenNoteRow> {
  final Value<String> accountId;
  final Value<String> noteId;
  final Value<int> firstSeenAt;
  final Value<int> rowid;
  const SeenNotesCompanion({
    this.accountId = const Value.absent(),
    this.noteId = const Value.absent(),
    this.firstSeenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeenNotesCompanion.insert({
    required String accountId,
    required String noteId,
    required int firstSeenAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       noteId = Value(noteId),
       firstSeenAt = Value(firstSeenAt);
  static Insertable<SeenNoteRow> custom({
    Expression<String>? accountId,
    Expression<String>? noteId,
    Expression<int>? firstSeenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (noteId != null) 'note_id': noteId,
      if (firstSeenAt != null) 'first_seen_at': firstSeenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeenNotesCompanion copyWith({
    Value<String>? accountId,
    Value<String>? noteId,
    Value<int>? firstSeenAt,
    Value<int>? rowid,
  }) {
    return SeenNotesCompanion(
      accountId: accountId ?? this.accountId,
      noteId: noteId ?? this.noteId,
      firstSeenAt: firstSeenAt ?? this.firstSeenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (firstSeenAt.present) {
      map['first_seen_at'] = Variable<int>(firstSeenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeenNotesCompanion(')
          ..write('accountId: $accountId, ')
          ..write('noteId: $noteId, ')
          ..write('firstSeenAt: $firstSeenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomEmojisTable extends CustomEmojis
    with TableInfo<$CustomEmojisTable, CustomEmojiRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomEmojisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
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
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<int> cachedAt = GeneratedColumn<int>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [host, name, url, cachedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_emojis';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomEmojiRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {host, name};
  @override
  CustomEmojiRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomEmojiRow(
      host: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CustomEmojisTable createAlias(String alias) {
    return $CustomEmojisTable(attachedDatabase, alias);
  }
}

class CustomEmojiRow extends DataClass implements Insertable<CustomEmojiRow> {
  final String host;
  final String name;
  final String url;
  final int cachedAt;
  const CustomEmojiRow({
    required this.host,
    required this.name,
    required this.url,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['host'] = Variable<String>(host);
    map['name'] = Variable<String>(name);
    map['url'] = Variable<String>(url);
    map['cached_at'] = Variable<int>(cachedAt);
    return map;
  }

  CustomEmojisCompanion toCompanion(bool nullToAbsent) {
    return CustomEmojisCompanion(
      host: Value(host),
      name: Value(name),
      url: Value(url),
      cachedAt: Value(cachedAt),
    );
  }

  factory CustomEmojiRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomEmojiRow(
      host: serializer.fromJson<String>(json['host']),
      name: serializer.fromJson<String>(json['name']),
      url: serializer.fromJson<String>(json['url']),
      cachedAt: serializer.fromJson<int>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'host': serializer.toJson<String>(host),
      'name': serializer.toJson<String>(name),
      'url': serializer.toJson<String>(url),
      'cachedAt': serializer.toJson<int>(cachedAt),
    };
  }

  CustomEmojiRow copyWith({
    String? host,
    String? name,
    String? url,
    int? cachedAt,
  }) => CustomEmojiRow(
    host: host ?? this.host,
    name: name ?? this.name,
    url: url ?? this.url,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CustomEmojiRow copyWithCompanion(CustomEmojisCompanion data) {
    return CustomEmojiRow(
      host: data.host.present ? data.host.value : this.host,
      name: data.name.present ? data.name.value : this.name,
      url: data.url.present ? data.url.value : this.url,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomEmojiRow(')
          ..write('host: $host, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(host, name, url, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomEmojiRow &&
          other.host == this.host &&
          other.name == this.name &&
          other.url == this.url &&
          other.cachedAt == this.cachedAt);
}

class CustomEmojisCompanion extends UpdateCompanion<CustomEmojiRow> {
  final Value<String> host;
  final Value<String> name;
  final Value<String> url;
  final Value<int> cachedAt;
  final Value<int> rowid;
  const CustomEmojisCompanion({
    this.host = const Value.absent(),
    this.name = const Value.absent(),
    this.url = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomEmojisCompanion.insert({
    required String host,
    required String name,
    required String url,
    required int cachedAt,
    this.rowid = const Value.absent(),
  }) : host = Value(host),
       name = Value(name),
       url = Value(url),
       cachedAt = Value(cachedAt);
  static Insertable<CustomEmojiRow> custom({
    Expression<String>? host,
    Expression<String>? name,
    Expression<String>? url,
    Expression<int>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (host != null) 'host': host,
      if (name != null) 'name': name,
      if (url != null) 'url': url,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomEmojisCompanion copyWith({
    Value<String>? host,
    Value<String>? name,
    Value<String>? url,
    Value<int>? cachedAt,
    Value<int>? rowid,
  }) {
    return CustomEmojisCompanion(
      host: host ?? this.host,
      name: name ?? this.name,
      url: url ?? this.url,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<int>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomEmojisCompanion(')
          ..write('host: $host, ')
          ..write('name: $name, ')
          ..write('url: $url, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingReactionsTable extends PendingReactions
    with TableInfo<$PendingReactionsTable, PendingReactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingReactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reactionMeta = const VerificationMeta(
    'reaction',
  );
  @override
  late final GeneratedColumn<String> reaction = GeneratedColumn<String>(
    'reaction',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('add'),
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
  static const VerificationMeta _attemptCountMeta = const VerificationMeta(
    'attemptCount',
  );
  @override
  late final GeneratedColumn<int> attemptCount = GeneratedColumn<int>(
    'attempt_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<int> nextAttemptAt = GeneratedColumn<int>(
    'next_attempt_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMessageMeta = const VerificationMeta(
    'lastErrorMessage',
  );
  @override
  late final GeneratedColumn<String> lastErrorMessage = GeneratedColumn<String>(
    'last_error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentAtMeta = const VerificationMeta('sentAt');
  @override
  late final GeneratedColumn<int> sentAt = GeneratedColumn<int>(
    'sent_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    noteId,
    reaction,
    operation,
    state,
    createdAt,
    updatedAt,
    attemptCount,
    nextAttemptAt,
    lastErrorCode,
    lastErrorMessage,
    sentAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_reactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingReactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('reaction')) {
      context.handle(
        _reactionMeta,
        reaction.isAcceptableOrUnknown(data['reaction']!, _reactionMeta),
      );
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('attempt_count')) {
      context.handle(
        _attemptCountMeta,
        attemptCount.isAcceptableOrUnknown(
          data['attempt_count']!,
          _attemptCountMeta,
        ),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('last_error_message')) {
      context.handle(
        _lastErrorMessageMeta,
        lastErrorMessage.isAcceptableOrUnknown(
          data['last_error_message']!,
          _lastErrorMessageMeta,
        ),
      );
    }
    if (data.containsKey('sent_at')) {
      context.handle(
        _sentAtMeta,
        sentAt.isAcceptableOrUnknown(data['sent_at']!, _sentAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingReactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingReactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      reaction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reaction'],
      ),
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      attemptCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_count'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      lastErrorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_message'],
      ),
      sentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sent_at'],
      ),
    );
  }

  @override
  $PendingReactionsTable createAlias(String alias) {
    return $PendingReactionsTable(attachedDatabase, alias);
  }
}

class PendingReactionRow extends DataClass
    implements Insertable<PendingReactionRow> {
  final String id;
  final String accountId;
  final String noteId;

  /// `:name:` を含むリアクション。`remove` のときは null。
  final String? reaction;

  /// `add` | `replace` | `remove`（`ReactionOperation`）。
  final String operation;

  /// `queued` | `sending` | `sent` | `failed` | `blocked` | `canceled`。
  final String state;
  final int createdAt;
  final int updatedAt;
  final int attemptCount;
  final int? nextAttemptAt;
  final String? lastErrorCode;
  final String? lastErrorMessage;
  final int? sentAt;
  const PendingReactionRow({
    required this.id,
    required this.accountId,
    required this.noteId,
    this.reaction,
    required this.operation,
    required this.state,
    required this.createdAt,
    required this.updatedAt,
    required this.attemptCount,
    this.nextAttemptAt,
    this.lastErrorCode,
    this.lastErrorMessage,
    this.sentAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['note_id'] = Variable<String>(noteId);
    if (!nullToAbsent || reaction != null) {
      map['reaction'] = Variable<String>(reaction);
    }
    map['operation'] = Variable<String>(operation);
    map['state'] = Variable<String>(state);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    map['attempt_count'] = Variable<int>(attemptCount);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    if (!nullToAbsent || lastErrorMessage != null) {
      map['last_error_message'] = Variable<String>(lastErrorMessage);
    }
    if (!nullToAbsent || sentAt != null) {
      map['sent_at'] = Variable<int>(sentAt);
    }
    return map;
  }

  PendingReactionsCompanion toCompanion(bool nullToAbsent) {
    return PendingReactionsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      noteId: Value(noteId),
      reaction: reaction == null && nullToAbsent
          ? const Value.absent()
          : Value(reaction),
      operation: Value(operation),
      state: Value(state),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      attemptCount: Value(attemptCount),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      lastErrorMessage: lastErrorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorMessage),
      sentAt: sentAt == null && nullToAbsent
          ? const Value.absent()
          : Value(sentAt),
    );
  }

  factory PendingReactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingReactionRow(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      noteId: serializer.fromJson<String>(json['noteId']),
      reaction: serializer.fromJson<String?>(json['reaction']),
      operation: serializer.fromJson<String>(json['operation']),
      state: serializer.fromJson<String>(json['state']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      attemptCount: serializer.fromJson<int>(json['attemptCount']),
      nextAttemptAt: serializer.fromJson<int?>(json['nextAttemptAt']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      lastErrorMessage: serializer.fromJson<String?>(json['lastErrorMessage']),
      sentAt: serializer.fromJson<int?>(json['sentAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'noteId': serializer.toJson<String>(noteId),
      'reaction': serializer.toJson<String?>(reaction),
      'operation': serializer.toJson<String>(operation),
      'state': serializer.toJson<String>(state),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'attemptCount': serializer.toJson<int>(attemptCount),
      'nextAttemptAt': serializer.toJson<int?>(nextAttemptAt),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'lastErrorMessage': serializer.toJson<String?>(lastErrorMessage),
      'sentAt': serializer.toJson<int?>(sentAt),
    };
  }

  PendingReactionRow copyWith({
    String? id,
    String? accountId,
    String? noteId,
    Value<String?> reaction = const Value.absent(),
    String? operation,
    String? state,
    int? createdAt,
    int? updatedAt,
    int? attemptCount,
    Value<int?> nextAttemptAt = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    Value<String?> lastErrorMessage = const Value.absent(),
    Value<int?> sentAt = const Value.absent(),
  }) => PendingReactionRow(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    noteId: noteId ?? this.noteId,
    reaction: reaction.present ? reaction.value : this.reaction,
    operation: operation ?? this.operation,
    state: state ?? this.state,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    attemptCount: attemptCount ?? this.attemptCount,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    lastErrorMessage: lastErrorMessage.present
        ? lastErrorMessage.value
        : this.lastErrorMessage,
    sentAt: sentAt.present ? sentAt.value : this.sentAt,
  );
  PendingReactionRow copyWithCompanion(PendingReactionsCompanion data) {
    return PendingReactionRow(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      reaction: data.reaction.present ? data.reaction.value : this.reaction,
      operation: data.operation.present ? data.operation.value : this.operation,
      state: data.state.present ? data.state.value : this.state,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      attemptCount: data.attemptCount.present
          ? data.attemptCount.value
          : this.attemptCount,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      lastErrorMessage: data.lastErrorMessage.present
          ? data.lastErrorMessage.value
          : this.lastErrorMessage,
      sentAt: data.sentAt.present ? data.sentAt.value : this.sentAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingReactionRow(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('noteId: $noteId, ')
          ..write('reaction: $reaction, ')
          ..write('operation: $operation, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('sentAt: $sentAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    noteId,
    reaction,
    operation,
    state,
    createdAt,
    updatedAt,
    attemptCount,
    nextAttemptAt,
    lastErrorCode,
    lastErrorMessage,
    sentAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingReactionRow &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.noteId == this.noteId &&
          other.reaction == this.reaction &&
          other.operation == this.operation &&
          other.state == this.state &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.attemptCount == this.attemptCount &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastErrorCode == this.lastErrorCode &&
          other.lastErrorMessage == this.lastErrorMessage &&
          other.sentAt == this.sentAt);
}

class PendingReactionsCompanion extends UpdateCompanion<PendingReactionRow> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<String> noteId;
  final Value<String?> reaction;
  final Value<String> operation;
  final Value<String> state;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> attemptCount;
  final Value<int?> nextAttemptAt;
  final Value<String?> lastErrorCode;
  final Value<String?> lastErrorMessage;
  final Value<int?> sentAt;
  final Value<int> rowid;
  const PendingReactionsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.noteId = const Value.absent(),
    this.reaction = const Value.absent(),
    this.operation = const Value.absent(),
    this.state = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingReactionsCompanion.insert({
    required String id,
    required String accountId,
    required String noteId,
    this.reaction = const Value.absent(),
    this.operation = const Value.absent(),
    required String state,
    required int createdAt,
    required int updatedAt,
    this.attemptCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.lastErrorMessage = const Value.absent(),
    this.sentAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       noteId = Value(noteId),
       state = Value(state),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PendingReactionRow> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? noteId,
    Expression<String>? reaction,
    Expression<String>? operation,
    Expression<String>? state,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? attemptCount,
    Expression<int>? nextAttemptAt,
    Expression<String>? lastErrorCode,
    Expression<String>? lastErrorMessage,
    Expression<int>? sentAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (noteId != null) 'note_id': noteId,
      if (reaction != null) 'reaction': reaction,
      if (operation != null) 'operation': operation,
      if (state != null) 'state': state,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (attemptCount != null) 'attempt_count': attemptCount,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (lastErrorMessage != null) 'last_error_message': lastErrorMessage,
      if (sentAt != null) 'sent_at': sentAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingReactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<String>? noteId,
    Value<String?>? reaction,
    Value<String>? operation,
    Value<String>? state,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? attemptCount,
    Value<int?>? nextAttemptAt,
    Value<String?>? lastErrorCode,
    Value<String?>? lastErrorMessage,
    Value<int?>? sentAt,
    Value<int>? rowid,
  }) {
    return PendingReactionsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      noteId: noteId ?? this.noteId,
      reaction: reaction ?? this.reaction,
      operation: operation ?? this.operation,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      attemptCount: attemptCount ?? this.attemptCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      sentAt: sentAt ?? this.sentAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (reaction.present) {
      map['reaction'] = Variable<String>(reaction.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (attemptCount.present) {
      map['attempt_count'] = Variable<int>(attemptCount.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(nextAttemptAt.value);
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (lastErrorMessage.present) {
      map['last_error_message'] = Variable<String>(lastErrorMessage.value);
    }
    if (sentAt.present) {
      map['sent_at'] = Variable<int>(sentAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingReactionsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('noteId: $noteId, ')
          ..write('reaction: $reaction, ')
          ..write('operation: $operation, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('attemptCount: $attemptCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('lastErrorMessage: $lastErrorMessage, ')
          ..write('sentAt: $sentAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $NotificationsTable notifications = $NotificationsTable(this);
  late final $RelationsTable relations = $RelationsTable(this);
  late final $NoteNotificationsTable noteNotifications =
      $NoteNotificationsTable(this);
  late final $NoteProbeStatesTable noteProbeStates = $NoteProbeStatesTable(
    this,
  );
  late final $SeenNotesTable seenNotes = $SeenNotesTable(this);
  late final $CustomEmojisTable customEmojis = $CustomEmojisTable(this);
  late final $PendingReactionsTable pendingReactions = $PendingReactionsTable(
    this,
  );
  late final Index draftsByAccount = Index(
    'drafts_by_account',
    'CREATE INDEX drafts_by_account ON drafts (account_id, updated_at)',
  );
  late final Index notificationsUnique = Index(
    'notifications_unique',
    'CREATE UNIQUE INDEX notifications_unique ON notifications (account_id, notification_id)',
  );
  late final Index notificationsByNote = Index(
    'notifications_by_note',
    'CREATE INDEX notifications_by_note ON notifications (account_id, my_note_id, created_at)',
  );
  late final Index noteNotificationsAndroid = Index(
    'note_notifications_android',
    'CREATE UNIQUE INDEX note_notifications_android ON note_notifications (android_id)',
  );
  late final Index pendingReactionsByAccount = Index(
    'pending_reactions_by_account',
    'CREATE INDEX pending_reactions_by_account ON pending_reactions (account_id, state, updated_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    drafts,
    appSettings,
    notifications,
    relations,
    noteNotifications,
    noteProbeStates,
    seenNotes,
    customEmojis,
    pendingReactions,
    draftsByAccount,
    notificationsUnique,
    notificationsByNote,
    noteNotificationsAndroid,
    pendingReactionsByAccount,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('drafts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notifications', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('relations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_notifications', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('note_probe_state', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('seen_notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pending_reactions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required String host,
  required String userId,
  required String username,
  Value<String?> displayName,
  Value<String?> avatarUrl,
  required String tokenRef,
  required int addedAt,
  Value<bool> isPrimary,
  Value<int?> lastNotificationFetchedAt,
  Value<int?> lastPostedAt,
  Value<int?> cooldownUntil,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<String> host,
  Value<String> userId,
  Value<String> username,
  Value<String?> displayName,
  Value<String?> avatarUrl,
  Value<String> tokenRef,
  Value<int> addedAt,
  Value<bool> isPrimary,
  Value<int?> lastNotificationFetchedAt,
  Value<int?> lastPostedAt,
  Value<int?> cooldownUntil,
  Value<int> rowid,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTable, AccountRow> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DraftsTable, List<DraftRow>> _draftsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.drafts,
    aliasName: 'accounts__id__drafts__account_id',
  );

  $$DraftsTableProcessedTableManager get draftsRefs {
    final manager = $$DraftsTableTableManager(
      $_db,
      $_db.drafts,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_draftsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NotificationsTable, List<NotificationRow>>
  _notificationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.notifications,
    aliasName: 'accounts__id__notifications__account_id',
  );

  $$NotificationsTableProcessedTableManager get notificationsRefs {
    final manager = $$NotificationsTableTableManager(
      $_db,
      $_db.notifications,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_notificationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RelationsTable, List<RelationRow>>
  _relationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.relations,
    aliasName: 'accounts__id__relations__account_id',
  );

  $$RelationsTableProcessedTableManager get relationsRefs {
    final manager = $$RelationsTableTableManager(
      $_db,
      $_db.relations,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_relationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoteNotificationsTable, List<NoteNotificationRow>>
  _noteNotificationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.noteNotifications,
        aliasName: 'accounts__id__note_notifications__account_id',
      );

  $$NoteNotificationsTableProcessedTableManager get noteNotificationsRefs {
    final manager = $$NoteNotificationsTableTableManager(
      $_db,
      $_db.noteNotifications,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _noteNotificationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$NoteProbeStatesTable, List<NoteProbeStateRow>>
  _noteProbeStatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.noteProbeStates,
    aliasName: 'accounts__id__note_probe_state__account_id',
  );

  $$NoteProbeStatesTableProcessedTableManager get noteProbeStatesRefs {
    final manager = $$NoteProbeStatesTableTableManager(
      $_db,
      $_db.noteProbeStates,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _noteProbeStatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SeenNotesTable, List<SeenNoteRow>>
  _seenNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.seenNotes,
    aliasName: 'accounts__id__seen_notes__account_id',
  );

  $$SeenNotesTableProcessedTableManager get seenNotesRefs {
    final manager = $$SeenNotesTableTableManager(
      $_db,
      $_db.seenNotes,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_seenNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PendingReactionsTable, List<PendingReactionRow>>
  _pendingReactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pendingReactions,
    aliasName: 'accounts__id__pending_reactions__account_id',
  );

  $$PendingReactionsTableProcessedTableManager get pendingReactionsRefs {
    final manager = $$PendingReactionsTableTableManager(
      $_db,
      $_db.pendingReactions,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pendingReactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokenRef => $composableBuilder(
    column: $table.tokenRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastNotificationFetchedAt => $composableBuilder(
    column: $table.lastNotificationFetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPostedAt => $composableBuilder(
    column: $table.lastPostedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cooldownUntil => $composableBuilder(
    column: $table.cooldownUntil,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> draftsRefs(
    Expression<bool> Function($$DraftsTableFilterComposer f) f,
  ) {
    final $$DraftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.drafts,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftsTableFilterComposer(
            $db: $db,
            $table: $db.drafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notificationsRefs(
    Expression<bool> Function($$NotificationsTableFilterComposer f) f,
  ) {
    final $$NotificationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notifications,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotificationsTableFilterComposer(
            $db: $db,
            $table: $db.notifications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> relationsRefs(
    Expression<bool> Function($$RelationsTableFilterComposer f) f,
  ) {
    final $$RelationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.relations,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelationsTableFilterComposer(
            $db: $db,
            $table: $db.relations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noteNotificationsRefs(
    Expression<bool> Function($$NoteNotificationsTableFilterComposer f) f,
  ) {
    final $$NoteNotificationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteNotifications,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteNotificationsTableFilterComposer(
            $db: $db,
            $table: $db.noteNotifications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> noteProbeStatesRefs(
    Expression<bool> Function($$NoteProbeStatesTableFilterComposer f) f,
  ) {
    final $$NoteProbeStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteProbeStates,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteProbeStatesTableFilterComposer(
            $db: $db,
            $table: $db.noteProbeStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> seenNotesRefs(
    Expression<bool> Function($$SeenNotesTableFilterComposer f) f,
  ) {
    final $$SeenNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seenNotes,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeenNotesTableFilterComposer(
            $db: $db,
            $table: $db.seenNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pendingReactionsRefs(
    Expression<bool> Function($$PendingReactionsTableFilterComposer f) f,
  ) {
    final $$PendingReactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingReactions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PendingReactionsTableFilterComposer(
            $db: $db,
            $table: $db.pendingReactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokenRef => $composableBuilder(
    column: $table.tokenRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastNotificationFetchedAt => $composableBuilder(
    column: $table.lastNotificationFetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPostedAt => $composableBuilder(
    column: $table.lastPostedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cooldownUntil => $composableBuilder(
    column: $table.cooldownUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get tokenRef =>
      $composableBuilder(column: $table.tokenRef, builder: (column) => column);

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get lastNotificationFetchedAt => $composableBuilder(
    column: $table.lastNotificationFetchedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPostedAt => $composableBuilder(
    column: $table.lastPostedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cooldownUntil => $composableBuilder(
    column: $table.cooldownUntil,
    builder: (column) => column,
  );

  Expression<T> draftsRefs<T extends Object>(
    Expression<T> Function($$DraftsTableAnnotationComposer a) f,
  ) {
    final $$DraftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.drafts,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftsTableAnnotationComposer(
            $db: $db,
            $table: $db.drafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notificationsRefs<T extends Object>(
    Expression<T> Function($$NotificationsTableAnnotationComposer a) f,
  ) {
    final $$NotificationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notifications,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotificationsTableAnnotationComposer(
            $db: $db,
            $table: $db.notifications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> relationsRefs<T extends Object>(
    Expression<T> Function($$RelationsTableAnnotationComposer a) f,
  ) {
    final $$RelationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.relations,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RelationsTableAnnotationComposer(
            $db: $db,
            $table: $db.relations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> noteNotificationsRefs<T extends Object>(
    Expression<T> Function($$NoteNotificationsTableAnnotationComposer a) f,
  ) {
    final $$NoteNotificationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.noteNotifications,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NoteNotificationsTableAnnotationComposer(
                $db: $db,
                $table: $db.noteNotifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> noteProbeStatesRefs<T extends Object>(
    Expression<T> Function($$NoteProbeStatesTableAnnotationComposer a) f,
  ) {
    final $$NoteProbeStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.noteProbeStates,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NoteProbeStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.noteProbeStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> seenNotesRefs<T extends Object>(
    Expression<T> Function($$SeenNotesTableAnnotationComposer a) f,
  ) {
    final $$SeenNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seenNotes,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeenNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.seenNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pendingReactionsRefs<T extends Object>(
    Expression<T> Function($$PendingReactionsTableAnnotationComposer a) f,
  ) {
    final $$PendingReactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pendingReactions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PendingReactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.pendingReactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          AccountRow,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (AccountRow, $$AccountsTableReferences),
          AccountRow,
          PrefetchHooks Function({
            bool draftsRefs,
            bool notificationsRefs,
            bool relationsRefs,
            bool noteNotificationsRefs,
            bool noteProbeStatesRefs,
            bool seenNotesRefs,
            bool pendingReactionsRefs,
          })
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> host = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String> tokenRef = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int?> lastNotificationFetchedAt = const Value.absent(),
                Value<int?> lastPostedAt = const Value.absent(),
                Value<int?> cooldownUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                host: host,
                userId: userId,
                username: username,
                displayName: displayName,
                avatarUrl: avatarUrl,
                tokenRef: tokenRef,
                addedAt: addedAt,
                isPrimary: isPrimary,
                lastNotificationFetchedAt: lastNotificationFetchedAt,
                lastPostedAt: lastPostedAt,
                cooldownUntil: cooldownUntil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String host,
                required String userId,
                required String username,
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                required String tokenRef,
                required int addedAt,
                Value<bool> isPrimary = const Value.absent(),
                Value<int?> lastNotificationFetchedAt = const Value.absent(),
                Value<int?> lastPostedAt = const Value.absent(),
                Value<int?> cooldownUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                host: host,
                userId: userId,
                username: username,
                displayName: displayName,
                avatarUrl: avatarUrl,
                tokenRef: tokenRef,
                addedAt: addedAt,
                isPrimary: isPrimary,
                lastNotificationFetchedAt: lastNotificationFetchedAt,
                lastPostedAt: lastPostedAt,
                cooldownUntil: cooldownUntil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, AccountRow>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                draftsRefs = false,
                notificationsRefs = false,
                relationsRefs = false,
                noteNotificationsRefs = false,
                noteProbeStatesRefs = false,
                seenNotesRefs = false,
                pendingReactionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (draftsRefs) db.drafts,
                    if (notificationsRefs) db.notifications,
                    if (relationsRefs) db.relations,
                    if (noteNotificationsRefs) db.noteNotifications,
                    if (noteProbeStatesRefs) db.noteProbeStates,
                    if (seenNotesRefs) db.seenNotes,
                    if (pendingReactionsRefs) db.pendingReactions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (draftsRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTable,
                          DraftRow,
                          $DraftsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._draftsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).draftsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (notificationsRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTable,
                          NotificationRow,
                          $NotificationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._notificationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (relationsRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTable,
                          RelationRow,
                          $RelationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._relationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).relationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (noteNotificationsRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTable,
                          NoteNotificationRow,
                          $NoteNotificationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._noteNotificationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).noteNotificationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (noteProbeStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTable,
                          NoteProbeStateRow,
                          $NoteProbeStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._noteProbeStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).noteProbeStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (seenNotesRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTable,
                          SeenNoteRow,
                          $SeenNotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._seenNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).seenNotesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (pendingReactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTable,
                          PendingReactionRow,
                          $PendingReactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._pendingReactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).pendingReactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      AccountRow,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (AccountRow, $$AccountsTableReferences),
      AccountRow,
      PrefetchHooks Function({
        bool draftsRefs,
        bool notificationsRefs,
        bool relationsRefs,
        bool noteNotificationsRefs,
        bool noteProbeStatesRefs,
        bool seenNotesRefs,
        bool pendingReactionsRefs,
      })
    >;
typedef $$DraftsTableCreateCompanionBuilder = DraftsCompanion Function({
  required String id,
  required String accountId,
  Value<String> body,
  Value<String?> cw,
  Value<String> visibility,
  Value<bool> localOnly,
  Value<String?> replyId,
  Value<String?> renoteId,
  Value<String?> localTag,
  Value<String> mediaJson,
  Value<String> state,
  Value<String?> lastErrorCode,
  Value<String?> lastErrorMessage,
  Value<int> attemptCount,
  Value<int?> nextAttemptAt,
  Value<String?> sentNoteId,
  required int createdAt,
  required int updatedAt,
  Value<int?> queuedAt,
  Value<int?> sendingStartedAt,
  Value<int?> sentAt,
  Value<int> rowid,
});
typedef $$DraftsTableUpdateCompanionBuilder = DraftsCompanion Function({
  Value<String> id,
  Value<String> accountId,
  Value<String> body,
  Value<String?> cw,
  Value<String> visibility,
  Value<bool> localOnly,
  Value<String?> replyId,
  Value<String?> renoteId,
  Value<String?> localTag,
  Value<String> mediaJson,
  Value<String> state,
  Value<String?> lastErrorCode,
  Value<String?> lastErrorMessage,
  Value<int> attemptCount,
  Value<int?> nextAttemptAt,
  Value<String?> sentNoteId,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> queuedAt,
  Value<int?> sendingStartedAt,
  Value<int?> sentAt,
  Value<int> rowid,
});

final class $$DraftsTableReferences
    extends BaseReferences<_$AppDatabase, $DraftsTable, DraftRow> {
  $$DraftsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('drafts__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DraftsTableFilterComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableFilterComposer({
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

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cw => $composableBuilder(
    column: $table.cw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get localOnly => $composableBuilder(
    column: $table.localOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get replyId => $composableBuilder(
    column: $table.replyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get renoteId => $composableBuilder(
    column: $table.renoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localTag => $composableBuilder(
    column: $table.localTag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentNoteId => $composableBuilder(
    column: $table.sentNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sendingStartedAt => $composableBuilder(
    column: $table.sendingStartedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableOrderingComposer({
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

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cw => $composableBuilder(
    column: $table.cw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get localOnly => $composableBuilder(
    column: $table.localOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get replyId => $composableBuilder(
    column: $table.replyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get renoteId => $composableBuilder(
    column: $table.renoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localTag => $composableBuilder(
    column: $table.localTag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaJson => $composableBuilder(
    column: $table.mediaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentNoteId => $composableBuilder(
    column: $table.sentNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queuedAt => $composableBuilder(
    column: $table.queuedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sendingStartedAt => $composableBuilder(
    column: $table.sendingStartedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftsTable> {
  $$DraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get cw =>
      $composableBuilder(column: $table.cw, builder: (column) => column);

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get localOnly =>
      $composableBuilder(column: $table.localOnly, builder: (column) => column);

  GeneratedColumn<String> get replyId =>
      $composableBuilder(column: $table.replyId, builder: (column) => column);

  GeneratedColumn<String> get renoteId =>
      $composableBuilder(column: $table.renoteId, builder: (column) => column);

  GeneratedColumn<String> get localTag =>
      $composableBuilder(column: $table.localTag, builder: (column) => column);

  GeneratedColumn<String> get mediaJson =>
      $composableBuilder(column: $table.mediaJson, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sentNoteId => $composableBuilder(
    column: $table.sentNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get queuedAt =>
      $composableBuilder(column: $table.queuedAt, builder: (column) => column);

  GeneratedColumn<int> get sendingStartedAt => $composableBuilder(
    column: $table.sendingStartedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftsTable,
          DraftRow,
          $$DraftsTableFilterComposer,
          $$DraftsTableOrderingComposer,
          $$DraftsTableAnnotationComposer,
          $$DraftsTableCreateCompanionBuilder,
          $$DraftsTableUpdateCompanionBuilder,
          (DraftRow, $$DraftsTableReferences),
          DraftRow,
          PrefetchHooks Function({bool accountId})
        > {
  $$DraftsTableTableManager(_$AppDatabase db, $DraftsTable table)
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
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> cw = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<bool> localOnly = const Value.absent(),
                Value<String?> replyId = const Value.absent(),
                Value<String?> renoteId = const Value.absent(),
                Value<String?> localTag = const Value.absent(),
                Value<String> mediaJson = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<int?> nextAttemptAt = const Value.absent(),
                Value<String?> sentNoteId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> queuedAt = const Value.absent(),
                Value<int?> sendingStartedAt = const Value.absent(),
                Value<int?> sentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion(
                id: id,
                accountId: accountId,
                body: body,
                cw: cw,
                visibility: visibility,
                localOnly: localOnly,
                replyId: replyId,
                renoteId: renoteId,
                localTag: localTag,
                mediaJson: mediaJson,
                state: state,
                lastErrorCode: lastErrorCode,
                lastErrorMessage: lastErrorMessage,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                sentNoteId: sentNoteId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                queuedAt: queuedAt,
                sendingStartedAt: sendingStartedAt,
                sentAt: sentAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                Value<String> body = const Value.absent(),
                Value<String?> cw = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<bool> localOnly = const Value.absent(),
                Value<String?> replyId = const Value.absent(),
                Value<String?> renoteId = const Value.absent(),
                Value<String?> localTag = const Value.absent(),
                Value<String> mediaJson = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<int?> nextAttemptAt = const Value.absent(),
                Value<String?> sentNoteId = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> queuedAt = const Value.absent(),
                Value<int?> sendingStartedAt = const Value.absent(),
                Value<int?> sentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion.insert(
                id: id,
                accountId: accountId,
                body: body,
                cw: cw,
                visibility: visibility,
                localOnly: localOnly,
                replyId: replyId,
                renoteId: renoteId,
                localTag: localTag,
                mediaJson: mediaJson,
                state: state,
                lastErrorCode: lastErrorCode,
                lastErrorMessage: lastErrorMessage,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                sentNoteId: sentNoteId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                queuedAt: queuedAt,
                sendingStartedAt: sendingStartedAt,
                sentAt: sentAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftsTable, DraftRow>(table),
                  $$DraftsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$DraftsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$DraftsTableReferences
                            ._accountIdTable(db)
                            .id,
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

typedef $$DraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftsTable,
      DraftRow,
      $$DraftsTableFilterComposer,
      $$DraftsTableOrderingComposer,
      $$DraftsTableAnnotationComposer,
      $$DraftsTableCreateCompanionBuilder,
      $$DraftsTableUpdateCompanionBuilder,
      (DraftRow, $$DraftsTableReferences),
      DraftRow,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> defaultVisibility,
      Value<bool> defaultLocalOnly,
      Value<bool> reactionsEnabled,
      Value<String> reactionDisplayPolicy,
      Value<bool> draftStackEnabled,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> defaultVisibility,
      Value<bool> defaultLocalOnly,
      Value<bool> reactionsEnabled,
      Value<String> reactionDisplayPolicy,
      Value<bool> draftStackEnabled,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<String> get defaultVisibility => $composableBuilder(
    column: $table.defaultVisibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get defaultLocalOnly => $composableBuilder(
    column: $table.defaultLocalOnly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reactionsEnabled => $composableBuilder(
    column: $table.reactionsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reactionDisplayPolicy => $composableBuilder(
    column: $table.reactionDisplayPolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get draftStackEnabled => $composableBuilder(
    column: $table.draftStackEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get defaultVisibility => $composableBuilder(
    column: $table.defaultVisibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get defaultLocalOnly => $composableBuilder(
    column: $table.defaultLocalOnly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reactionsEnabled => $composableBuilder(
    column: $table.reactionsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reactionDisplayPolicy => $composableBuilder(
    column: $table.reactionDisplayPolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get draftStackEnabled => $composableBuilder(
    column: $table.draftStackEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get defaultVisibility => $composableBuilder(
    column: $table.defaultVisibility,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get defaultLocalOnly => $composableBuilder(
    column: $table.defaultLocalOnly,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reactionsEnabled => $composableBuilder(
    column: $table.reactionsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reactionDisplayPolicy => $composableBuilder(
    column: $table.reactionDisplayPolicy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get draftStackEnabled => $composableBuilder(
    column: $table.draftStackEnabled,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          SettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            SettingsRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, SettingsRow>,
          ),
          SettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> defaultVisibility = const Value.absent(),
                Value<bool> defaultLocalOnly = const Value.absent(),
                Value<bool> reactionsEnabled = const Value.absent(),
                Value<String> reactionDisplayPolicy = const Value.absent(),
                Value<bool> draftStackEnabled = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                defaultVisibility: defaultVisibility,
                defaultLocalOnly: defaultLocalOnly,
                reactionsEnabled: reactionsEnabled,
                reactionDisplayPolicy: reactionDisplayPolicy,
                draftStackEnabled: draftStackEnabled,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> defaultVisibility = const Value.absent(),
                Value<bool> defaultLocalOnly = const Value.absent(),
                Value<bool> reactionsEnabled = const Value.absent(),
                Value<String> reactionDisplayPolicy = const Value.absent(),
                Value<bool> draftStackEnabled = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                defaultVisibility: defaultVisibility,
                defaultLocalOnly: defaultLocalOnly,
                reactionsEnabled: reactionsEnabled,
                reactionDisplayPolicy: reactionDisplayPolicy,
                draftStackEnabled: draftStackEnabled,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, SettingsRow>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, SettingsRow>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      SettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        SettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, SettingsRow>,
      ),
      SettingsRow,
      PrefetchHooks Function()
    >;
typedef $$NotificationsTableCreateCompanionBuilder =
    NotificationsCompanion Function({
      required String id,
      required String accountId,
      required String notificationId,
      required String type,
      Value<String?> userId,
      Value<String?> noteId,
      Value<String?> myNoteId,
      Value<String?> reaction,
      required String payloadJson,
      required int createdAt,
      required int fetchedAt,
      Value<int?> notifiedAt,
      Value<int> rowid,
    });
typedef $$NotificationsTableUpdateCompanionBuilder =
    NotificationsCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String> notificationId,
      Value<String> type,
      Value<String?> userId,
      Value<String?> noteId,
      Value<String?> myNoteId,
      Value<String?> reaction,
      Value<String> payloadJson,
      Value<int> createdAt,
      Value<int> fetchedAt,
      Value<int?> notifiedAt,
      Value<int> rowid,
    });

final class $$NotificationsTableReferences
    extends
        BaseReferences<_$AppDatabase, $NotificationsTable, NotificationRow> {
  $$NotificationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('notifications__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableFilterComposer({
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

  ColumnFilters<String> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myNoteId => $composableBuilder(
    column: $table.myNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reaction => $composableBuilder(
    column: $table.reaction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableOrderingComposer({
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

  ColumnOrderings<String> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myNoteId => $composableBuilder(
    column: $table.myNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reaction => $composableBuilder(
    column: $table.reaction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get myNoteId =>
      $composableBuilder(column: $table.myNoteId, builder: (column) => column);

  GeneratedColumn<String> get reaction =>
      $composableBuilder(column: $table.reaction, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<int> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => column,
  );

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationsTable,
          NotificationRow,
          $$NotificationsTableFilterComposer,
          $$NotificationsTableOrderingComposer,
          $$NotificationsTableAnnotationComposer,
          $$NotificationsTableCreateCompanionBuilder,
          $$NotificationsTableUpdateCompanionBuilder,
          (NotificationRow, $$NotificationsTableReferences),
          NotificationRow,
          PrefetchHooks Function({bool accountId})
        > {
  $$NotificationsTableTableManager(_$AppDatabase db, $NotificationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> notificationId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String?> noteId = const Value.absent(),
                Value<String?> myNoteId = const Value.absent(),
                Value<String?> reaction = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<int?> notifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationsCompanion(
                id: id,
                accountId: accountId,
                notificationId: notificationId,
                type: type,
                userId: userId,
                noteId: noteId,
                myNoteId: myNoteId,
                reaction: reaction,
                payloadJson: payloadJson,
                createdAt: createdAt,
                fetchedAt: fetchedAt,
                notifiedAt: notifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String notificationId,
                required String type,
                Value<String?> userId = const Value.absent(),
                Value<String?> noteId = const Value.absent(),
                Value<String?> myNoteId = const Value.absent(),
                Value<String?> reaction = const Value.absent(),
                required String payloadJson,
                required int createdAt,
                required int fetchedAt,
                Value<int?> notifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationsCompanion.insert(
                id: id,
                accountId: accountId,
                notificationId: notificationId,
                type: type,
                userId: userId,
                noteId: noteId,
                myNoteId: myNoteId,
                reaction: reaction,
                payloadJson: payloadJson,
                createdAt: createdAt,
                fetchedAt: fetchedAt,
                notifiedAt: notifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotificationsTable, NotificationRow>(table),
                  $$NotificationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$NotificationsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$NotificationsTableReferences
                            ._accountIdTable(db)
                            .id,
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

typedef $$NotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationsTable,
      NotificationRow,
      $$NotificationsTableFilterComposer,
      $$NotificationsTableOrderingComposer,
      $$NotificationsTableAnnotationComposer,
      $$NotificationsTableCreateCompanionBuilder,
      $$NotificationsTableUpdateCompanionBuilder,
      (NotificationRow, $$NotificationsTableReferences),
      NotificationRow,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$RelationsTableCreateCompanionBuilder = RelationsCompanion Function({
  required String accountId,
  required String userId,
  Value<bool> isFollowing,
  Value<bool> isFollowed,
  Value<bool> isBlocking,
  Value<bool> isBlocked,
  required int cachedAt,
  Value<int> rowid,
});
typedef $$RelationsTableUpdateCompanionBuilder = RelationsCompanion Function({
  Value<String> accountId,
  Value<String> userId,
  Value<bool> isFollowing,
  Value<bool> isFollowed,
  Value<bool> isBlocking,
  Value<bool> isBlocked,
  Value<int> cachedAt,
  Value<int> rowid,
});

final class $$RelationsTableReferences
    extends BaseReferences<_$AppDatabase, $RelationsTable, RelationRow> {
  $$RelationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('relations__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RelationsTableFilterComposer
    extends Composer<_$AppDatabase, $RelationsTable> {
  $$RelationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFollowing => $composableBuilder(
    column: $table.isFollowing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFollowed => $composableBuilder(
    column: $table.isFollowed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBlocking => $composableBuilder(
    column: $table.isBlocking,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBlocked => $composableBuilder(
    column: $table.isBlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelationsTableOrderingComposer
    extends Composer<_$AppDatabase, $RelationsTable> {
  $$RelationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFollowing => $composableBuilder(
    column: $table.isFollowing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFollowed => $composableBuilder(
    column: $table.isFollowed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBlocking => $composableBuilder(
    column: $table.isBlocking,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBlocked => $composableBuilder(
    column: $table.isBlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RelationsTable> {
  $$RelationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<bool> get isFollowing => $composableBuilder(
    column: $table.isFollowing,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFollowed => $composableBuilder(
    column: $table.isFollowed,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBlocking => $composableBuilder(
    column: $table.isBlocking,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBlocked =>
      $composableBuilder(column: $table.isBlocked, builder: (column) => column);

  GeneratedColumn<int> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RelationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RelationsTable,
          RelationRow,
          $$RelationsTableFilterComposer,
          $$RelationsTableOrderingComposer,
          $$RelationsTableAnnotationComposer,
          $$RelationsTableCreateCompanionBuilder,
          $$RelationsTableUpdateCompanionBuilder,
          (RelationRow, $$RelationsTableReferences),
          RelationRow,
          PrefetchHooks Function({bool accountId})
        > {
  $$RelationsTableTableManager(_$AppDatabase db, $RelationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RelationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RelationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RelationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<bool> isFollowing = const Value.absent(),
                Value<bool> isFollowed = const Value.absent(),
                Value<bool> isBlocking = const Value.absent(),
                Value<bool> isBlocked = const Value.absent(),
                Value<int> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RelationsCompanion(
                accountId: accountId,
                userId: userId,
                isFollowing: isFollowing,
                isFollowed: isFollowed,
                isBlocking: isBlocking,
                isBlocked: isBlocked,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String userId,
                Value<bool> isFollowing = const Value.absent(),
                Value<bool> isFollowed = const Value.absent(),
                Value<bool> isBlocking = const Value.absent(),
                Value<bool> isBlocked = const Value.absent(),
                required int cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => RelationsCompanion.insert(
                accountId: accountId,
                userId: userId,
                isFollowing: isFollowing,
                isFollowed: isFollowed,
                isBlocking: isBlocking,
                isBlocked: isBlocked,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RelationsTable, RelationRow>(table),
                  $$RelationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$RelationsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$RelationsTableReferences
                            ._accountIdTable(db)
                            .id,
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

typedef $$RelationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RelationsTable,
      RelationRow,
      $$RelationsTableFilterComposer,
      $$RelationsTableOrderingComposer,
      $$RelationsTableAnnotationComposer,
      $$RelationsTableCreateCompanionBuilder,
      $$RelationsTableUpdateCompanionBuilder,
      (RelationRow, $$RelationsTableReferences),
      RelationRow,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$NoteNotificationsTableCreateCompanionBuilder =
    NoteNotificationsCompanion Function({
      required String accountId,
      required String myNoteId,
      required int androidId,
      required int lastNotifiedAt,
      Value<int> hiddenReactionCount,
      Value<int> rowid,
    });
typedef $$NoteNotificationsTableUpdateCompanionBuilder =
    NoteNotificationsCompanion Function({
      Value<String> accountId,
      Value<String> myNoteId,
      Value<int> androidId,
      Value<int> lastNotifiedAt,
      Value<int> hiddenReactionCount,
      Value<int> rowid,
    });

final class $$NoteNotificationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $NoteNotificationsTable,
          NoteNotificationRow
        > {
  $$NoteNotificationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('note_notifications__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteNotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteNotificationsTable> {
  $$NoteNotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get myNoteId => $composableBuilder(
    column: $table.myNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get androidId => $composableBuilder(
    column: $table.androidId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hiddenReactionCount => $composableBuilder(
    column: $table.hiddenReactionCount,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteNotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteNotificationsTable> {
  $$NoteNotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get myNoteId => $composableBuilder(
    column: $table.myNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get androidId => $composableBuilder(
    column: $table.androidId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hiddenReactionCount => $composableBuilder(
    column: $table.hiddenReactionCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteNotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteNotificationsTable> {
  $$NoteNotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get myNoteId =>
      $composableBuilder(column: $table.myNoteId, builder: (column) => column);

  GeneratedColumn<int> get androidId =>
      $composableBuilder(column: $table.androidId, builder: (column) => column);

  GeneratedColumn<int> get lastNotifiedAt => $composableBuilder(
    column: $table.lastNotifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hiddenReactionCount => $composableBuilder(
    column: $table.hiddenReactionCount,
    builder: (column) => column,
  );

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteNotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteNotificationsTable,
          NoteNotificationRow,
          $$NoteNotificationsTableFilterComposer,
          $$NoteNotificationsTableOrderingComposer,
          $$NoteNotificationsTableAnnotationComposer,
          $$NoteNotificationsTableCreateCompanionBuilder,
          $$NoteNotificationsTableUpdateCompanionBuilder,
          (NoteNotificationRow, $$NoteNotificationsTableReferences),
          NoteNotificationRow,
          PrefetchHooks Function({bool accountId})
        > {
  $$NoteNotificationsTableTableManager(
    _$AppDatabase db,
    $NoteNotificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteNotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteNotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteNotificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> myNoteId = const Value.absent(),
                Value<int> androidId = const Value.absent(),
                Value<int> lastNotifiedAt = const Value.absent(),
                Value<int> hiddenReactionCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteNotificationsCompanion(
                accountId: accountId,
                myNoteId: myNoteId,
                androidId: androidId,
                lastNotifiedAt: lastNotifiedAt,
                hiddenReactionCount: hiddenReactionCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String myNoteId,
                required int androidId,
                required int lastNotifiedAt,
                Value<int> hiddenReactionCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteNotificationsCompanion.insert(
                accountId: accountId,
                myNoteId: myNoteId,
                androidId: androidId,
                lastNotifiedAt: lastNotifiedAt,
                hiddenReactionCount: hiddenReactionCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteNotificationsTable, NoteNotificationRow>(
                    table,
                  ),
                  $$NoteNotificationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$NoteNotificationsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$NoteNotificationsTableReferences
                            ._accountIdTable(db)
                            .id,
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

typedef $$NoteNotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteNotificationsTable,
      NoteNotificationRow,
      $$NoteNotificationsTableFilterComposer,
      $$NoteNotificationsTableOrderingComposer,
      $$NoteNotificationsTableAnnotationComposer,
      $$NoteNotificationsTableCreateCompanionBuilder,
      $$NoteNotificationsTableUpdateCompanionBuilder,
      (NoteNotificationRow, $$NoteNotificationsTableReferences),
      NoteNotificationRow,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$NoteProbeStatesTableCreateCompanionBuilder =
    NoteProbeStatesCompanion Function({
      required String accountId,
      required String myNoteId,
      required int probedAt,
      Value<int> rowid,
    });
typedef $$NoteProbeStatesTableUpdateCompanionBuilder =
    NoteProbeStatesCompanion Function({
      Value<String> accountId,
      Value<String> myNoteId,
      Value<int> probedAt,
      Value<int> rowid,
    });

final class $$NoteProbeStatesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $NoteProbeStatesTable,
          NoteProbeStateRow
        > {
  $$NoteProbeStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('note_probe_state__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NoteProbeStatesTableFilterComposer
    extends Composer<_$AppDatabase, $NoteProbeStatesTable> {
  $$NoteProbeStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get myNoteId => $composableBuilder(
    column: $table.myNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get probedAt => $composableBuilder(
    column: $table.probedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteProbeStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteProbeStatesTable> {
  $$NoteProbeStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get myNoteId => $composableBuilder(
    column: $table.myNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get probedAt => $composableBuilder(
    column: $table.probedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteProbeStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteProbeStatesTable> {
  $$NoteProbeStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get myNoteId =>
      $composableBuilder(column: $table.myNoteId, builder: (column) => column);

  GeneratedColumn<int> get probedAt =>
      $composableBuilder(column: $table.probedAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NoteProbeStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteProbeStatesTable,
          NoteProbeStateRow,
          $$NoteProbeStatesTableFilterComposer,
          $$NoteProbeStatesTableOrderingComposer,
          $$NoteProbeStatesTableAnnotationComposer,
          $$NoteProbeStatesTableCreateCompanionBuilder,
          $$NoteProbeStatesTableUpdateCompanionBuilder,
          (NoteProbeStateRow, $$NoteProbeStatesTableReferences),
          NoteProbeStateRow,
          PrefetchHooks Function({bool accountId})
        > {
  $$NoteProbeStatesTableTableManager(
    _$AppDatabase db,
    $NoteProbeStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteProbeStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteProbeStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteProbeStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> myNoteId = const Value.absent(),
                Value<int> probedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteProbeStatesCompanion(
                accountId: accountId,
                myNoteId: myNoteId,
                probedAt: probedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String myNoteId,
                required int probedAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteProbeStatesCompanion.insert(
                accountId: accountId,
                myNoteId: myNoteId,
                probedAt: probedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteProbeStatesTable, NoteProbeStateRow>(table),
                  $$NoteProbeStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$NoteProbeStatesTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$NoteProbeStatesTableReferences
                            ._accountIdTable(db)
                            .id,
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

typedef $$NoteProbeStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteProbeStatesTable,
      NoteProbeStateRow,
      $$NoteProbeStatesTableFilterComposer,
      $$NoteProbeStatesTableOrderingComposer,
      $$NoteProbeStatesTableAnnotationComposer,
      $$NoteProbeStatesTableCreateCompanionBuilder,
      $$NoteProbeStatesTableUpdateCompanionBuilder,
      (NoteProbeStateRow, $$NoteProbeStatesTableReferences),
      NoteProbeStateRow,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$SeenNotesTableCreateCompanionBuilder = SeenNotesCompanion Function({
  required String accountId,
  required String noteId,
  required int firstSeenAt,
  Value<int> rowid,
});
typedef $$SeenNotesTableUpdateCompanionBuilder = SeenNotesCompanion Function({
  Value<String> accountId,
  Value<String> noteId,
  Value<int> firstSeenAt,
  Value<int> rowid,
});

final class $$SeenNotesTableReferences
    extends BaseReferences<_$AppDatabase, $SeenNotesTable, SeenNoteRow> {
  $$SeenNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('seen_notes__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SeenNotesTableFilterComposer
    extends Composer<_$AppDatabase, $SeenNotesTable> {
  $$SeenNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeenNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $SeenNotesTable> {
  $$SeenNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeenNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeenNotesTable> {
  $$SeenNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<int> get firstSeenAt => $composableBuilder(
    column: $table.firstSeenAt,
    builder: (column) => column,
  );

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeenNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeenNotesTable,
          SeenNoteRow,
          $$SeenNotesTableFilterComposer,
          $$SeenNotesTableOrderingComposer,
          $$SeenNotesTableAnnotationComposer,
          $$SeenNotesTableCreateCompanionBuilder,
          $$SeenNotesTableUpdateCompanionBuilder,
          (SeenNoteRow, $$SeenNotesTableReferences),
          SeenNoteRow,
          PrefetchHooks Function({bool accountId})
        > {
  $$SeenNotesTableTableManager(_$AppDatabase db, $SeenNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeenNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeenNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeenNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<int> firstSeenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeenNotesCompanion(
                accountId: accountId,
                noteId: noteId,
                firstSeenAt: firstSeenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String noteId,
                required int firstSeenAt,
                Value<int> rowid = const Value.absent(),
              }) => SeenNotesCompanion.insert(
                accountId: accountId,
                noteId: noteId,
                firstSeenAt: firstSeenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeenNotesTable, SeenNoteRow>(table),
                  $$SeenNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$SeenNotesTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$SeenNotesTableReferences
                            ._accountIdTable(db)
                            .id,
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

typedef $$SeenNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeenNotesTable,
      SeenNoteRow,
      $$SeenNotesTableFilterComposer,
      $$SeenNotesTableOrderingComposer,
      $$SeenNotesTableAnnotationComposer,
      $$SeenNotesTableCreateCompanionBuilder,
      $$SeenNotesTableUpdateCompanionBuilder,
      (SeenNoteRow, $$SeenNotesTableReferences),
      SeenNoteRow,
      PrefetchHooks Function({bool accountId})
    >;
typedef $$CustomEmojisTableCreateCompanionBuilder =
    CustomEmojisCompanion Function({
      required String host,
      required String name,
      required String url,
      required int cachedAt,
      Value<int> rowid,
    });
typedef $$CustomEmojisTableUpdateCompanionBuilder =
    CustomEmojisCompanion Function({
      Value<String> host,
      Value<String> name,
      Value<String> url,
      Value<int> cachedAt,
      Value<int> rowid,
    });

class $$CustomEmojisTableFilterComposer
    extends Composer<_$AppDatabase, $CustomEmojisTable> {
  $$CustomEmojisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomEmojisTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomEmojisTable> {
  $$CustomEmojisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomEmojisTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomEmojisTable> {
  $$CustomEmojisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CustomEmojisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomEmojisTable,
          CustomEmojiRow,
          $$CustomEmojisTableFilterComposer,
          $$CustomEmojisTableOrderingComposer,
          $$CustomEmojisTableAnnotationComposer,
          $$CustomEmojisTableCreateCompanionBuilder,
          $$CustomEmojisTableUpdateCompanionBuilder,
          (
            CustomEmojiRow,
            BaseReferences<_$AppDatabase, $CustomEmojisTable, CustomEmojiRow>,
          ),
          CustomEmojiRow,
          PrefetchHooks Function()
        > {
  $$CustomEmojisTableTableManager(_$AppDatabase db, $CustomEmojisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomEmojisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomEmojisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomEmojisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> host = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<int> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomEmojisCompanion(
                host: host,
                name: name,
                url: url,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String host,
                required String name,
                required String url,
                required int cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomEmojisCompanion.insert(
                host: host,
                name: name,
                url: url,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomEmojisTable, CustomEmojiRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomEmojisTable,
                    CustomEmojiRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomEmojisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomEmojisTable,
      CustomEmojiRow,
      $$CustomEmojisTableFilterComposer,
      $$CustomEmojisTableOrderingComposer,
      $$CustomEmojisTableAnnotationComposer,
      $$CustomEmojisTableCreateCompanionBuilder,
      $$CustomEmojisTableUpdateCompanionBuilder,
      (
        CustomEmojiRow,
        BaseReferences<_$AppDatabase, $CustomEmojisTable, CustomEmojiRow>,
      ),
      CustomEmojiRow,
      PrefetchHooks Function()
    >;
typedef $$PendingReactionsTableCreateCompanionBuilder =
    PendingReactionsCompanion Function({
      required String id,
      required String accountId,
      required String noteId,
      Value<String?> reaction,
      Value<String> operation,
      required String state,
      required int createdAt,
      required int updatedAt,
      Value<int> attemptCount,
      Value<int?> nextAttemptAt,
      Value<String?> lastErrorCode,
      Value<String?> lastErrorMessage,
      Value<int?> sentAt,
      Value<int> rowid,
    });
typedef $$PendingReactionsTableUpdateCompanionBuilder =
    PendingReactionsCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<String> noteId,
      Value<String?> reaction,
      Value<String> operation,
      Value<String> state,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> attemptCount,
      Value<int?> nextAttemptAt,
      Value<String?> lastErrorCode,
      Value<String?> lastErrorMessage,
      Value<int?> sentAt,
      Value<int> rowid,
    });

final class $$PendingReactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PendingReactionsTable,
          PendingReactionRow
        > {
  $$PendingReactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('pending_reactions__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PendingReactionsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingReactionsTable> {
  $$PendingReactionsTableFilterComposer({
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

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reaction => $composableBuilder(
    column: $table.reaction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingReactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingReactionsTable> {
  $$PendingReactionsTableOrderingComposer({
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

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reaction => $composableBuilder(
    column: $table.reaction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sentAt => $composableBuilder(
    column: $table.sentAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingReactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingReactionsTable> {
  $$PendingReactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get reaction =>
      $composableBuilder(column: $table.reaction, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get attemptCount => $composableBuilder(
    column: $table.attemptCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorMessage => $composableBuilder(
    column: $table.lastErrorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sentAt =>
      $composableBuilder(column: $table.sentAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PendingReactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingReactionsTable,
          PendingReactionRow,
          $$PendingReactionsTableFilterComposer,
          $$PendingReactionsTableOrderingComposer,
          $$PendingReactionsTableAnnotationComposer,
          $$PendingReactionsTableCreateCompanionBuilder,
          $$PendingReactionsTableUpdateCompanionBuilder,
          (PendingReactionRow, $$PendingReactionsTableReferences),
          PendingReactionRow,
          PrefetchHooks Function({bool accountId})
        > {
  $$PendingReactionsTableTableManager(
    _$AppDatabase db,
    $PendingReactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingReactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingReactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingReactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String?> reaction = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> attemptCount = const Value.absent(),
                Value<int?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<int?> sentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingReactionsCompanion(
                id: id,
                accountId: accountId,
                noteId: noteId,
                reaction: reaction,
                operation: operation,
                state: state,
                createdAt: createdAt,
                updatedAt: updatedAt,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                lastErrorMessage: lastErrorMessage,
                sentAt: sentAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required String noteId,
                Value<String?> reaction = const Value.absent(),
                Value<String> operation = const Value.absent(),
                required String state,
                required int createdAt,
                required int updatedAt,
                Value<int> attemptCount = const Value.absent(),
                Value<int?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> lastErrorMessage = const Value.absent(),
                Value<int?> sentAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingReactionsCompanion.insert(
                id: id,
                accountId: accountId,
                noteId: noteId,
                reaction: reaction,
                operation: operation,
                state: state,
                createdAt: createdAt,
                updatedAt: updatedAt,
                attemptCount: attemptCount,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                lastErrorMessage: lastErrorMessage,
                sentAt: sentAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingReactionsTable, PendingReactionRow>(
                    table,
                  ),
                  $$PendingReactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false}) {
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
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$PendingReactionsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$PendingReactionsTableReferences
                            ._accountIdTable(db)
                            .id,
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

typedef $$PendingReactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingReactionsTable,
      PendingReactionRow,
      $$PendingReactionsTableFilterComposer,
      $$PendingReactionsTableOrderingComposer,
      $$PendingReactionsTableAnnotationComposer,
      $$PendingReactionsTableCreateCompanionBuilder,
      $$PendingReactionsTableUpdateCompanionBuilder,
      (PendingReactionRow, $$PendingReactionsTableReferences),
      PendingReactionRow,
      PrefetchHooks Function({bool accountId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$DraftsTableTableManager get drafts =>
      $$DraftsTableTableManager(_db, _db.drafts);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$NotificationsTableTableManager get notifications =>
      $$NotificationsTableTableManager(_db, _db.notifications);
  $$RelationsTableTableManager get relations =>
      $$RelationsTableTableManager(_db, _db.relations);
  $$NoteNotificationsTableTableManager get noteNotifications =>
      $$NoteNotificationsTableTableManager(_db, _db.noteNotifications);
  $$NoteProbeStatesTableTableManager get noteProbeStates =>
      $$NoteProbeStatesTableTableManager(_db, _db.noteProbeStates);
  $$SeenNotesTableTableManager get seenNotes =>
      $$SeenNotesTableTableManager(_db, _db.seenNotes);
  $$CustomEmojisTableTableManager get customEmojis =>
      $$CustomEmojisTableTableManager(_db, _db.customEmojis);
  $$PendingReactionsTableTableManager get pendingReactions =>
      $$PendingReactionsTableTableManager(_db, _db.pendingReactions);
}
