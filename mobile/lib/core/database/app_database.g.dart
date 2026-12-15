// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class Users extends Table with TableInfo<Users, UserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Users(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  Users createAlias(String alias) {
    return Users(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class UserRow extends DataClass implements Insertable<UserRow> {
  final String id;
  final int createdAt;
  const UserRow({required this.id, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(id: Value(id), createdAt: Value(createdAt));
  }

  factory UserRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  UserRow copyWith({String? id, int? createdAt}) =>
      UserRow(id: id ?? this.id, createdAt: createdAt ?? this.createdAt);
  UserRow copyWithCompanion(UsersCompanion data) {
    return UserRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<UserRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt);
  static Insertable<UserRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TransactionKinds extends Table
    with TableInfo<TransactionKinds, TransactionKindRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TransactionKinds(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _requiresEntryMeta = const VerificationMeta(
    'requiresEntry',
  );
  late final GeneratedColumn<int> requiresEntry = GeneratedColumn<int>(
    'requires_entry',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (requires_entry IN (0, 1))',
  );
  @override
  List<GeneratedColumn> get $columns => [code, requiresEntry];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_kinds';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionKindRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('requires_entry')) {
      context.handle(
        _requiresEntryMeta,
        requiresEntry.isAcceptableOrUnknown(
          data['requires_entry']!,
          _requiresEntryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requiresEntryMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  TransactionKindRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionKindRow(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      requiresEntry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}requires_entry'],
      )!,
    );
  }

  @override
  TransactionKinds createAlias(String alias) {
    return TransactionKinds(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class TransactionKindRow extends DataClass
    implements Insertable<TransactionKindRow> {
  final String code;

  /// 1 : une transaction POSTED de ce type porte exactement une écriture.
  final int requiresEntry;
  const TransactionKindRow({required this.code, required this.requiresEntry});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['requires_entry'] = Variable<int>(requiresEntry);
    return map;
  }

  TransactionKindsCompanion toCompanion(bool nullToAbsent) {
    return TransactionKindsCompanion(
      code: Value(code),
      requiresEntry: Value(requiresEntry),
    );
  }

  factory TransactionKindRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionKindRow(
      code: serializer.fromJson<String>(json['code']),
      requiresEntry: serializer.fromJson<int>(json['requires_entry']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'requires_entry': serializer.toJson<int>(requiresEntry),
    };
  }

  TransactionKindRow copyWith({String? code, int? requiresEntry}) =>
      TransactionKindRow(
        code: code ?? this.code,
        requiresEntry: requiresEntry ?? this.requiresEntry,
      );
  TransactionKindRow copyWithCompanion(TransactionKindsCompanion data) {
    return TransactionKindRow(
      code: data.code.present ? data.code.value : this.code,
      requiresEntry: data.requiresEntry.present
          ? data.requiresEntry.value
          : this.requiresEntry,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionKindRow(')
          ..write('code: $code, ')
          ..write('requiresEntry: $requiresEntry')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, requiresEntry);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionKindRow &&
          other.code == this.code &&
          other.requiresEntry == this.requiresEntry);
}

class TransactionKindsCompanion extends UpdateCompanion<TransactionKindRow> {
  final Value<String> code;
  final Value<int> requiresEntry;
  final Value<int> rowid;
  const TransactionKindsCompanion({
    this.code = const Value.absent(),
    this.requiresEntry = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionKindsCompanion.insert({
    required String code,
    required int requiresEntry,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       requiresEntry = Value(requiresEntry);
  static Insertable<TransactionKindRow> custom({
    Expression<String>? code,
    Expression<int>? requiresEntry,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (requiresEntry != null) 'requires_entry': requiresEntry,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionKindsCompanion copyWith({
    Value<String>? code,
    Value<int>? requiresEntry,
    Value<int>? rowid,
  }) {
    return TransactionKindsCompanion(
      code: code ?? this.code,
      requiresEntry: requiresEntry ?? this.requiresEntry,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (requiresEntry.present) {
      map['requires_entry'] = Variable<int>(requiresEntry.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionKindsCompanion(')
          ..write('code: $code, ')
          ..write('requiresEntry: $requiresEntry, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Transactions extends Table with TableInfo<Transactions, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Transactions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES transaction_kinds(code)',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (status IN (\'DRAFT\', \'PENDING_CONFIRMATION\', \'POSTED\', \'REJECTED\', \'CANCELLED\', \'REVERSED\'))',
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(idempotency_key) BETWEEN 8 AND 128)',
  );
  static const VerificationMeta _payloadHashMeta = const VerificationMeta(
    'payloadHash',
  );
  late final GeneratedColumn<String> payloadHash = GeneratedColumn<String>(
    'payload_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(payload_hash) = 64 AND payload_hash NOT GLOB \'*[^0-9a-f]*\')',
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  late final GeneratedColumn<int> recordedAt = GeneratedColumn<int>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _postedAtMeta = const VerificationMeta(
    'postedAt',
  );
  late final GeneratedColumn<int> postedAt = GeneratedColumn<int>(
    'posted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _reversedAtMeta = const VerificationMeta(
    'reversedAt',
  );
  late final GeneratedColumn<int> reversedAt = GeneratedColumn<int>(
    'reversed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _reversalOfMeta = const VerificationMeta(
    'reversalOf',
  );
  late final GeneratedColumn<String> reversalOf = GeneratedColumn<String>(
    'reversal_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    kind,
    status,
    idempotencyKey,
    payloadHash,
    occurredAt,
    recordedAt,
    postedAt,
    reversedAt,
    reversalOf,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('payload_hash')) {
      context.handle(
        _payloadHashMeta,
        payloadHash.isAcceptableOrUnknown(
          data['payload_hash']!,
          _payloadHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadHashMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('posted_at')) {
      context.handle(
        _postedAtMeta,
        postedAt.isAcceptableOrUnknown(data['posted_at']!, _postedAtMeta),
      );
    }
    if (data.containsKey('reversed_at')) {
      context.handle(
        _reversedAtMeta,
        reversedAt.isAcceptableOrUnknown(data['reversed_at']!, _reversedAtMeta),
      );
    }
    if (data.containsKey('reversal_of')) {
      context.handle(
        _reversalOfMeta,
        reversalOf.isAcceptableOrUnknown(data['reversal_of']!, _reversalOfMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerId, idempotencyKey},
    {id, ownerId},
    {reversalOf},
  ];
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      payloadHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_hash'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at'],
      )!,
      postedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}posted_at'],
      ),
      reversedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reversed_at'],
      ),
      reversalOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reversal_of'],
      ),
    );
  }

  @override
  Transactions createAlias(String alias) {
    return Transactions(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(owner_id, idempotency_key)',
    'UNIQUE(id, owner_id)',
    'UNIQUE(reversal_of)',
    'FOREIGN KEY(reversal_of, owner_id)REFERENCES transactions(id, owner_id)',
    'CHECK((kind = \'REVERSAL\')=(reversal_of IS NOT NULL))',
    'CHECK(reversal_of IS NULL OR reversal_of <> id)',
    'CHECK((status IN (\'POSTED\', \'REVERSED\'))=(posted_at IS NOT NULL))',
    'CHECK((status = \'REVERSED\')=(reversed_at IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final String ownerId;
  final String kind;
  final String status;
  final String idempotencyKey;

  /// SHA-256 hexadécimal (minuscules) de la charge canonique (ADR-068).
  final String payloadHash;
  final int occurredAt;
  final int recordedAt;
  final int? postedAt;
  final int? reversedAt;
  final String? reversalOf;
  const TransactionRow({
    required this.id,
    required this.ownerId,
    required this.kind,
    required this.status,
    required this.idempotencyKey,
    required this.payloadHash,
    required this.occurredAt,
    required this.recordedAt,
    this.postedAt,
    this.reversedAt,
    this.reversalOf,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['kind'] = Variable<String>(kind);
    map['status'] = Variable<String>(status);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['payload_hash'] = Variable<String>(payloadHash);
    map['occurred_at'] = Variable<int>(occurredAt);
    map['recorded_at'] = Variable<int>(recordedAt);
    if (!nullToAbsent || postedAt != null) {
      map['posted_at'] = Variable<int>(postedAt);
    }
    if (!nullToAbsent || reversedAt != null) {
      map['reversed_at'] = Variable<int>(reversedAt);
    }
    if (!nullToAbsent || reversalOf != null) {
      map['reversal_of'] = Variable<String>(reversalOf);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      kind: Value(kind),
      status: Value(status),
      idempotencyKey: Value(idempotencyKey),
      payloadHash: Value(payloadHash),
      occurredAt: Value(occurredAt),
      recordedAt: Value(recordedAt),
      postedAt: postedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(postedAt),
      reversedAt: reversedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reversedAt),
      reversalOf: reversalOf == null && nullToAbsent
          ? const Value.absent()
          : Value(reversalOf),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      kind: serializer.fromJson<String>(json['kind']),
      status: serializer.fromJson<String>(json['status']),
      idempotencyKey: serializer.fromJson<String>(json['idempotency_key']),
      payloadHash: serializer.fromJson<String>(json['payload_hash']),
      occurredAt: serializer.fromJson<int>(json['occurred_at']),
      recordedAt: serializer.fromJson<int>(json['recorded_at']),
      postedAt: serializer.fromJson<int?>(json['posted_at']),
      reversedAt: serializer.fromJson<int?>(json['reversed_at']),
      reversalOf: serializer.fromJson<String?>(json['reversal_of']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'kind': serializer.toJson<String>(kind),
      'status': serializer.toJson<String>(status),
      'idempotency_key': serializer.toJson<String>(idempotencyKey),
      'payload_hash': serializer.toJson<String>(payloadHash),
      'occurred_at': serializer.toJson<int>(occurredAt),
      'recorded_at': serializer.toJson<int>(recordedAt),
      'posted_at': serializer.toJson<int?>(postedAt),
      'reversed_at': serializer.toJson<int?>(reversedAt),
      'reversal_of': serializer.toJson<String?>(reversalOf),
    };
  }

  TransactionRow copyWith({
    String? id,
    String? ownerId,
    String? kind,
    String? status,
    String? idempotencyKey,
    String? payloadHash,
    int? occurredAt,
    int? recordedAt,
    Value<int?> postedAt = const Value.absent(),
    Value<int?> reversedAt = const Value.absent(),
    Value<String?> reversalOf = const Value.absent(),
  }) => TransactionRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    kind: kind ?? this.kind,
    status: status ?? this.status,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    payloadHash: payloadHash ?? this.payloadHash,
    occurredAt: occurredAt ?? this.occurredAt,
    recordedAt: recordedAt ?? this.recordedAt,
    postedAt: postedAt.present ? postedAt.value : this.postedAt,
    reversedAt: reversedAt.present ? reversedAt.value : this.reversedAt,
    reversalOf: reversalOf.present ? reversalOf.value : this.reversalOf,
  );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      status: data.status.present ? data.status.value : this.status,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      payloadHash: data.payloadHash.present
          ? data.payloadHash.value
          : this.payloadHash,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      postedAt: data.postedAt.present ? data.postedAt.value : this.postedAt,
      reversedAt: data.reversedAt.present
          ? data.reversedAt.value
          : this.reversedAt,
      reversalOf: data.reversalOf.present
          ? data.reversalOf.value
          : this.reversalOf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('status: $status, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('postedAt: $postedAt, ')
          ..write('reversedAt: $reversedAt, ')
          ..write('reversalOf: $reversalOf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    kind,
    status,
    idempotencyKey,
    payloadHash,
    occurredAt,
    recordedAt,
    postedAt,
    reversedAt,
    reversalOf,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.kind == this.kind &&
          other.status == this.status &&
          other.idempotencyKey == this.idempotencyKey &&
          other.payloadHash == this.payloadHash &&
          other.occurredAt == this.occurredAt &&
          other.recordedAt == this.recordedAt &&
          other.postedAt == this.postedAt &&
          other.reversedAt == this.reversedAt &&
          other.reversalOf == this.reversalOf);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> kind;
  final Value<String> status;
  final Value<String> idempotencyKey;
  final Value<String> payloadHash;
  final Value<int> occurredAt;
  final Value<int> recordedAt;
  final Value<int?> postedAt;
  final Value<int?> reversedAt;
  final Value<String?> reversalOf;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.status = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.payloadHash = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.postedAt = const Value.absent(),
    this.reversedAt = const Value.absent(),
    this.reversalOf = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String ownerId,
    required String kind,
    required String status,
    required String idempotencyKey,
    required String payloadHash,
    required int occurredAt,
    required int recordedAt,
    this.postedAt = const Value.absent(),
    this.reversedAt = const Value.absent(),
    this.reversalOf = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       kind = Value(kind),
       status = Value(status),
       idempotencyKey = Value(idempotencyKey),
       payloadHash = Value(payloadHash),
       occurredAt = Value(occurredAt),
       recordedAt = Value(recordedAt);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? kind,
    Expression<String>? status,
    Expression<String>? idempotencyKey,
    Expression<String>? payloadHash,
    Expression<int>? occurredAt,
    Expression<int>? recordedAt,
    Expression<int>? postedAt,
    Expression<int>? reversedAt,
    Expression<String>? reversalOf,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (kind != null) 'kind': kind,
      if (status != null) 'status': status,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (payloadHash != null) 'payload_hash': payloadHash,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (postedAt != null) 'posted_at': postedAt,
      if (reversedAt != null) 'reversed_at': reversedAt,
      if (reversalOf != null) 'reversal_of': reversalOf,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? kind,
    Value<String>? status,
    Value<String>? idempotencyKey,
    Value<String>? payloadHash,
    Value<int>? occurredAt,
    Value<int>? recordedAt,
    Value<int?>? postedAt,
    Value<int?>? reversedAt,
    Value<String?>? reversalOf,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      kind: kind ?? this.kind,
      status: status ?? this.status,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      payloadHash: payloadHash ?? this.payloadHash,
      occurredAt: occurredAt ?? this.occurredAt,
      recordedAt: recordedAt ?? this.recordedAt,
      postedAt: postedAt ?? this.postedAt,
      reversedAt: reversedAt ?? this.reversedAt,
      reversalOf: reversalOf ?? this.reversalOf,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (payloadHash.present) {
      map['payload_hash'] = Variable<String>(payloadHash.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<int>(recordedAt.value);
    }
    if (postedAt.present) {
      map['posted_at'] = Variable<int>(postedAt.value);
    }
    if (reversedAt.present) {
      map['reversed_at'] = Variable<int>(reversedAt.value);
    }
    if (reversalOf.present) {
      map['reversal_of'] = Variable<String>(reversalOf.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('status: $status, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('postedAt: $postedAt, ')
          ..write('reversedAt: $reversedAt, ')
          ..write('reversalOf: $reversalOf, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AllocationPolicies extends Table
    with TableInfo<AllocationPolicies, AllocationPolicyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AllocationPolicies(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (version >= 1)',
  );
  static const VerificationMeta _roundingMeta = const VerificationMeta(
    'rounding',
  );
  late final GeneratedColumn<String> rounding = GeneratedColumn<String>(
    'rounding',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (rounding IN (\'LARGEST_REMAINDER\', \'CARRY_REMAINDERS\'))',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _supersededAtMeta = const VerificationMeta(
    'supersededAt',
  );
  late final GeneratedColumn<int> supersededAt = GeneratedColumn<int>(
    'superseded_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    version,
    rounding,
    createdAt,
    supersededAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocation_policies';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllocationPolicyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('rounding')) {
      context.handle(
        _roundingMeta,
        rounding.isAcceptableOrUnknown(data['rounding']!, _roundingMeta),
      );
    } else if (isInserting) {
      context.missing(_roundingMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('superseded_at')) {
      context.handle(
        _supersededAtMeta,
        supersededAt.isAcceptableOrUnknown(
          data['superseded_at']!,
          _supersededAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerId, version},
    {id, ownerId},
  ];
  @override
  AllocationPolicyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllocationPolicyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      rounding: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rounding'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      supersededAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}superseded_at'],
      ),
    );
  }

  @override
  AllocationPolicies createAlias(String alias) {
    return AllocationPolicies(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(owner_id, version)',
    'UNIQUE(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AllocationPolicyRow extends DataClass
    implements Insertable<AllocationPolicyRow> {
  final String id;
  final String ownerId;
  final int version;

  /// LARGEST_REMAINDER : plus forts restes à chaque revenu (ADR-011).
  /// CARRY_REMAINDERS : compensation cumulative (US-144), soumise à la
  /// validation du propriétaire (AC-144-01).
  final String rounding;
  final int createdAt;
  final int? supersededAt;
  const AllocationPolicyRow({
    required this.id,
    required this.ownerId,
    required this.version,
    required this.rounding,
    required this.createdAt,
    this.supersededAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['version'] = Variable<int>(version);
    map['rounding'] = Variable<String>(rounding);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || supersededAt != null) {
      map['superseded_at'] = Variable<int>(supersededAt);
    }
    return map;
  }

  AllocationPoliciesCompanion toCompanion(bool nullToAbsent) {
    return AllocationPoliciesCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      version: Value(version),
      rounding: Value(rounding),
      createdAt: Value(createdAt),
      supersededAt: supersededAt == null && nullToAbsent
          ? const Value.absent()
          : Value(supersededAt),
    );
  }

  factory AllocationPolicyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllocationPolicyRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      version: serializer.fromJson<int>(json['version']),
      rounding: serializer.fromJson<String>(json['rounding']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      supersededAt: serializer.fromJson<int?>(json['superseded_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'version': serializer.toJson<int>(version),
      'rounding': serializer.toJson<String>(rounding),
      'created_at': serializer.toJson<int>(createdAt),
      'superseded_at': serializer.toJson<int?>(supersededAt),
    };
  }

  AllocationPolicyRow copyWith({
    String? id,
    String? ownerId,
    int? version,
    String? rounding,
    int? createdAt,
    Value<int?> supersededAt = const Value.absent(),
  }) => AllocationPolicyRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    version: version ?? this.version,
    rounding: rounding ?? this.rounding,
    createdAt: createdAt ?? this.createdAt,
    supersededAt: supersededAt.present ? supersededAt.value : this.supersededAt,
  );
  AllocationPolicyRow copyWithCompanion(AllocationPoliciesCompanion data) {
    return AllocationPolicyRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      version: data.version.present ? data.version.value : this.version,
      rounding: data.rounding.present ? data.rounding.value : this.rounding,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      supersededAt: data.supersededAt.present
          ? data.supersededAt.value
          : this.supersededAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllocationPolicyRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('version: $version, ')
          ..write('rounding: $rounding, ')
          ..write('createdAt: $createdAt, ')
          ..write('supersededAt: $supersededAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerId, version, rounding, createdAt, supersededAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllocationPolicyRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.version == this.version &&
          other.rounding == this.rounding &&
          other.createdAt == this.createdAt &&
          other.supersededAt == this.supersededAt);
}

class AllocationPoliciesCompanion extends UpdateCompanion<AllocationPolicyRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<int> version;
  final Value<String> rounding;
  final Value<int> createdAt;
  final Value<int?> supersededAt;
  final Value<int> rowid;
  const AllocationPoliciesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.version = const Value.absent(),
    this.rounding = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.supersededAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationPoliciesCompanion.insert({
    required String id,
    required String ownerId,
    required int version,
    required String rounding,
    required int createdAt,
    this.supersededAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       version = Value(version),
       rounding = Value(rounding),
       createdAt = Value(createdAt);
  static Insertable<AllocationPolicyRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<int>? version,
    Expression<String>? rounding,
    Expression<int>? createdAt,
    Expression<int>? supersededAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (version != null) 'version': version,
      if (rounding != null) 'rounding': rounding,
      if (createdAt != null) 'created_at': createdAt,
      if (supersededAt != null) 'superseded_at': supersededAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationPoliciesCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<int>? version,
    Value<String>? rounding,
    Value<int>? createdAt,
    Value<int?>? supersededAt,
    Value<int>? rowid,
  }) {
    return AllocationPoliciesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      version: version ?? this.version,
      rounding: rounding ?? this.rounding,
      createdAt: createdAt ?? this.createdAt,
      supersededAt: supersededAt ?? this.supersededAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rounding.present) {
      map['rounding'] = Variable<String>(rounding.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (supersededAt.present) {
      map['superseded_at'] = Variable<int>(supersededAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationPoliciesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('version: $version, ')
          ..write('rounding: $rounding, ')
          ..write('createdAt: $createdAt, ')
          ..write('supersededAt: $supersededAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class BudgetMovements extends Table
    with TableInfo<BudgetMovements, BudgetMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  BudgetMovements(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'UNASSIGNED\', \'ENVELOPE\', \'POLICY_ALLOCATION\', \'TRANSFER\', \'REFUND\', \'REVERSAL\', \'REALLOCATION\', \'MIGRATION_INIT\'))',
  );
  static const VerificationMeta _policyIdMeta = const VerificationMeta(
    'policyId',
  );
  late final GeneratedColumn<String> policyId = GeneratedColumn<String>(
    'policy_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _reversalOfMeta = const VerificationMeta(
    'reversalOf',
  );
  late final GeneratedColumn<String> reversalOf = GeneratedColumn<String>(
    'reversal_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (note IS NULL OR length(note) <= 280)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    transactionId,
    kind,
    policyId,
    reversalOf,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetMovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('policy_id')) {
      context.handle(
        _policyIdMeta,
        policyId.isAcceptableOrUnknown(data['policy_id']!, _policyIdMeta),
      );
    }
    if (data.containsKey('reversal_of')) {
      context.handle(
        _reversalOfMeta,
        reversalOf.isAcceptableOrUnknown(data['reversal_of']!, _reversalOfMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, ownerId},
  ];
  @override
  BudgetMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetMovementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      policyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}policy_id'],
      ),
      reversalOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reversal_of'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  BudgetMovements createAlias(String alias) {
    return BudgetMovements(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(id, owner_id)',
    'FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)',
    'FOREIGN KEY(policy_id, owner_id)REFERENCES allocation_policies(id, owner_id)',
    'FOREIGN KEY(reversal_of, owner_id)REFERENCES budget_movements(id, owner_id)',
    'CHECK((kind = \'POLICY_ALLOCATION\')=(policy_id IS NOT NULL))',
    'CHECK((kind IN (\'REALLOCATION\', \'MIGRATION_INIT\'))=(transaction_id IS NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class BudgetMovementRow extends DataClass
    implements Insertable<BudgetMovementRow> {
  final String id;
  final String ownerId;
  final String? transactionId;
  final String kind;
  final String? policyId;
  final String? reversalOf;
  final String? note;
  final int createdAt;
  const BudgetMovementRow({
    required this.id,
    required this.ownerId,
    this.transactionId,
    required this.kind,
    this.policyId,
    this.reversalOf,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<String>(transactionId);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || policyId != null) {
      map['policy_id'] = Variable<String>(policyId);
    }
    if (!nullToAbsent || reversalOf != null) {
      map['reversal_of'] = Variable<String>(reversalOf);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  BudgetMovementsCompanion toCompanion(bool nullToAbsent) {
    return BudgetMovementsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      kind: Value(kind),
      policyId: policyId == null && nullToAbsent
          ? const Value.absent()
          : Value(policyId),
      reversalOf: reversalOf == null && nullToAbsent
          ? const Value.absent()
          : Value(reversalOf),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory BudgetMovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetMovementRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      transactionId: serializer.fromJson<String?>(json['transaction_id']),
      kind: serializer.fromJson<String>(json['kind']),
      policyId: serializer.fromJson<String?>(json['policy_id']),
      reversalOf: serializer.fromJson<String?>(json['reversal_of']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'transaction_id': serializer.toJson<String?>(transactionId),
      'kind': serializer.toJson<String>(kind),
      'policy_id': serializer.toJson<String?>(policyId),
      'reversal_of': serializer.toJson<String?>(reversalOf),
      'note': serializer.toJson<String?>(note),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  BudgetMovementRow copyWith({
    String? id,
    String? ownerId,
    Value<String?> transactionId = const Value.absent(),
    String? kind,
    Value<String?> policyId = const Value.absent(),
    Value<String?> reversalOf = const Value.absent(),
    Value<String?> note = const Value.absent(),
    int? createdAt,
  }) => BudgetMovementRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    transactionId: transactionId.present
        ? transactionId.value
        : this.transactionId,
    kind: kind ?? this.kind,
    policyId: policyId.present ? policyId.value : this.policyId,
    reversalOf: reversalOf.present ? reversalOf.value : this.reversalOf,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  BudgetMovementRow copyWithCompanion(BudgetMovementsCompanion data) {
    return BudgetMovementRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      kind: data.kind.present ? data.kind.value : this.kind,
      policyId: data.policyId.present ? data.policyId.value : this.policyId,
      reversalOf: data.reversalOf.present
          ? data.reversalOf.value
          : this.reversalOf,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetMovementRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('transactionId: $transactionId, ')
          ..write('kind: $kind, ')
          ..write('policyId: $policyId, ')
          ..write('reversalOf: $reversalOf, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    transactionId,
    kind,
    policyId,
    reversalOf,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetMovementRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.transactionId == this.transactionId &&
          other.kind == this.kind &&
          other.policyId == this.policyId &&
          other.reversalOf == this.reversalOf &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class BudgetMovementsCompanion extends UpdateCompanion<BudgetMovementRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String?> transactionId;
  final Value<String> kind;
  final Value<String?> policyId;
  final Value<String?> reversalOf;
  final Value<String?> note;
  final Value<int> createdAt;
  final Value<int> rowid;
  const BudgetMovementsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.kind = const Value.absent(),
    this.policyId = const Value.absent(),
    this.reversalOf = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetMovementsCompanion.insert({
    required String id,
    required String ownerId,
    this.transactionId = const Value.absent(),
    required String kind,
    this.policyId = const Value.absent(),
    this.reversalOf = const Value.absent(),
    this.note = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<BudgetMovementRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? transactionId,
    Expression<String>? kind,
    Expression<String>? policyId,
    Expression<String>? reversalOf,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (kind != null) 'kind': kind,
      if (policyId != null) 'policy_id': policyId,
      if (reversalOf != null) 'reversal_of': reversalOf,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String?>? transactionId,
    Value<String>? kind,
    Value<String?>? policyId,
    Value<String?>? reversalOf,
    Value<String?>? note,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return BudgetMovementsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      transactionId: transactionId ?? this.transactionId,
      kind: kind ?? this.kind,
      policyId: policyId ?? this.policyId,
      reversalOf: reversalOf ?? this.reversalOf,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (policyId.present) {
      map['policy_id'] = Variable<String>(policyId.value);
    }
    if (reversalOf.present) {
      map['reversal_of'] = Variable<String>(reversalOf.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetMovementsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('transactionId: $transactionId, ')
          ..write('kind: $kind, ')
          ..write('policyId: $policyId, ')
          ..write('reversalOf: $reversalOf, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AllocationAlternatives extends Table
    with TableInfo<AllocationAlternatives, AllocationAlternativeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AllocationAlternatives(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _movementIdMeta = const VerificationMeta(
    'movementId',
  );
  late final GeneratedColumn<String> movementId = GeneratedColumn<String>(
    'movement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _incomeMovementIdMeta = const VerificationMeta(
    'incomeMovementId',
  );
  late final GeneratedColumn<String> incomeMovementId = GeneratedColumn<String>(
    'income_movement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  @override
  List<GeneratedColumn> get $columns => [movementId, ownerId, incomeMovementId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocation_alternatives';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllocationAlternativeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('movement_id')) {
      context.handle(
        _movementIdMeta,
        movementId.isAcceptableOrUnknown(data['movement_id']!, _movementIdMeta),
      );
    } else if (isInserting) {
      context.missing(_movementIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('income_movement_id')) {
      context.handle(
        _incomeMovementIdMeta,
        incomeMovementId.isAcceptableOrUnknown(
          data['income_movement_id']!,
          _incomeMovementIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incomeMovementIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {movementId};
  @override
  AllocationAlternativeRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllocationAlternativeRow(
      movementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      incomeMovementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}income_movement_id'],
      )!,
    );
  }

  @override
  AllocationAlternatives createAlias(String alias) {
    return AllocationAlternatives(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id)',
    'FOREIGN KEY(income_movement_id, owner_id)REFERENCES budget_movements(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AllocationAlternativeRow extends DataClass
    implements Insertable<AllocationAlternativeRow> {
  final String movementId;
  final String ownerId;
  final String incomeMovementId;
  const AllocationAlternativeRow({
    required this.movementId,
    required this.ownerId,
    required this.incomeMovementId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['movement_id'] = Variable<String>(movementId);
    map['owner_id'] = Variable<String>(ownerId);
    map['income_movement_id'] = Variable<String>(incomeMovementId);
    return map;
  }

  AllocationAlternativesCompanion toCompanion(bool nullToAbsent) {
    return AllocationAlternativesCompanion(
      movementId: Value(movementId),
      ownerId: Value(ownerId),
      incomeMovementId: Value(incomeMovementId),
    );
  }

  factory AllocationAlternativeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllocationAlternativeRow(
      movementId: serializer.fromJson<String>(json['movement_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      incomeMovementId: serializer.fromJson<String>(json['income_movement_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'movement_id': serializer.toJson<String>(movementId),
      'owner_id': serializer.toJson<String>(ownerId),
      'income_movement_id': serializer.toJson<String>(incomeMovementId),
    };
  }

  AllocationAlternativeRow copyWith({
    String? movementId,
    String? ownerId,
    String? incomeMovementId,
  }) => AllocationAlternativeRow(
    movementId: movementId ?? this.movementId,
    ownerId: ownerId ?? this.ownerId,
    incomeMovementId: incomeMovementId ?? this.incomeMovementId,
  );
  AllocationAlternativeRow copyWithCompanion(
    AllocationAlternativesCompanion data,
  ) {
    return AllocationAlternativeRow(
      movementId: data.movementId.present
          ? data.movementId.value
          : this.movementId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      incomeMovementId: data.incomeMovementId.present
          ? data.incomeMovementId.value
          : this.incomeMovementId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllocationAlternativeRow(')
          ..write('movementId: $movementId, ')
          ..write('ownerId: $ownerId, ')
          ..write('incomeMovementId: $incomeMovementId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(movementId, ownerId, incomeMovementId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllocationAlternativeRow &&
          other.movementId == this.movementId &&
          other.ownerId == this.ownerId &&
          other.incomeMovementId == this.incomeMovementId);
}

class AllocationAlternativesCompanion
    extends UpdateCompanion<AllocationAlternativeRow> {
  final Value<String> movementId;
  final Value<String> ownerId;
  final Value<String> incomeMovementId;
  final Value<int> rowid;
  const AllocationAlternativesCompanion({
    this.movementId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.incomeMovementId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationAlternativesCompanion.insert({
    required String movementId,
    required String ownerId,
    required String incomeMovementId,
    this.rowid = const Value.absent(),
  }) : movementId = Value(movementId),
       ownerId = Value(ownerId),
       incomeMovementId = Value(incomeMovementId);
  static Insertable<AllocationAlternativeRow> custom({
    Expression<String>? movementId,
    Expression<String>? ownerId,
    Expression<String>? incomeMovementId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (movementId != null) 'movement_id': movementId,
      if (ownerId != null) 'owner_id': ownerId,
      if (incomeMovementId != null) 'income_movement_id': incomeMovementId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationAlternativesCompanion copyWith({
    Value<String>? movementId,
    Value<String>? ownerId,
    Value<String>? incomeMovementId,
    Value<int>? rowid,
  }) {
    return AllocationAlternativesCompanion(
      movementId: movementId ?? this.movementId,
      ownerId: ownerId ?? this.ownerId,
      incomeMovementId: incomeMovementId ?? this.incomeMovementId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (movementId.present) {
      map['movement_id'] = Variable<String>(movementId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (incomeMovementId.present) {
      map['income_movement_id'] = Variable<String>(incomeMovementId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationAlternativesCompanion(')
          ..write('movementId: $movementId, ')
          ..write('ownerId: $ownerId, ')
          ..write('incomeMovementId: $incomeMovementId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class OwnerProfiles extends Table
    with TableInfo<OwnerProfiles, OwnerProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OwnerProfiles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY REFERENCES users(id)',
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(display_name)) >= 1 AND length(display_name) <= 60)',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (currency = \'XAF\')',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerId,
    displayName,
    currency,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owner_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnerProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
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
  Set<GeneratedColumn> get $primaryKey => {ownerId};
  @override
  OwnerProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnerProfileRow(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  OwnerProfiles createAlias(String alias) {
    return OwnerProfiles(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class OwnerProfileRow extends DataClass implements Insertable<OwnerProfileRow> {
  final String ownerId;
  final String displayName;
  final String currency;
  final int updatedAt;
  const OwnerProfileRow({
    required this.ownerId,
    required this.displayName,
    required this.currency,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['display_name'] = Variable<String>(displayName);
    map['currency'] = Variable<String>(currency);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  OwnerProfilesCompanion toCompanion(bool nullToAbsent) {
    return OwnerProfilesCompanion(
      ownerId: Value(ownerId),
      displayName: Value(displayName),
      currency: Value(currency),
      updatedAt: Value(updatedAt),
    );
  }

  factory OwnerProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnerProfileRow(
      ownerId: serializer.fromJson<String>(json['owner_id']),
      displayName: serializer.fromJson<String>(json['display_name']),
      currency: serializer.fromJson<String>(json['currency']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'owner_id': serializer.toJson<String>(ownerId),
      'display_name': serializer.toJson<String>(displayName),
      'currency': serializer.toJson<String>(currency),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  OwnerProfileRow copyWith({
    String? ownerId,
    String? displayName,
    String? currency,
    int? updatedAt,
  }) => OwnerProfileRow(
    ownerId: ownerId ?? this.ownerId,
    displayName: displayName ?? this.displayName,
    currency: currency ?? this.currency,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OwnerProfileRow copyWithCompanion(OwnerProfilesCompanion data) {
    return OwnerProfileRow(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      currency: data.currency.present ? data.currency.value : this.currency,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnerProfileRow(')
          ..write('ownerId: $ownerId, ')
          ..write('displayName: $displayName, ')
          ..write('currency: $currency, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ownerId, displayName, currency, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnerProfileRow &&
          other.ownerId == this.ownerId &&
          other.displayName == this.displayName &&
          other.currency == this.currency &&
          other.updatedAt == this.updatedAt);
}

class OwnerProfilesCompanion extends UpdateCompanion<OwnerProfileRow> {
  final Value<String> ownerId;
  final Value<String> displayName;
  final Value<String> currency;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const OwnerProfilesCompanion({
    this.ownerId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.currency = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnerProfilesCompanion.insert({
    required String ownerId,
    required String displayName,
    required String currency,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       displayName = Value(displayName),
       currency = Value(currency),
       updatedAt = Value(updatedAt);
  static Insertable<OwnerProfileRow> custom({
    Expression<String>? ownerId,
    Expression<String>? displayName,
    Expression<String>? currency,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (displayName != null) 'display_name': displayName,
      if (currency != null) 'currency': currency,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnerProfilesCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? displayName,
    Value<String>? currency,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return OwnerProfilesCompanion(
      ownerId: ownerId ?? this.ownerId,
      displayName: displayName ?? this.displayName,
      currency: currency ?? this.currency,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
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
    return (StringBuffer('OwnerProfilesCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('displayName: $displayName, ')
          ..write('currency: $currency, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Categories extends Table with TableInfo<Categories, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Categories(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'INCOME\', \'EXPENSE\'))',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60)',
  );
  static const VerificationMeta _labelSearchMeta = const VerificationMeta(
    'labelSearch',
  );
  late final GeneratedColumn<String> labelSearch = GeneratedColumn<String>(
    'label_search',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  late final GeneratedColumn<int> isDefault = GeneratedColumn<int>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (is_default IN (0, 1))',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    kind,
    label,
    labelSearch,
    isDefault,
    createdAt,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('label_search')) {
      context.handle(
        _labelSearchMeta,
        labelSearch.isAcceptableOrUnknown(
          data['label_search']!,
          _labelSearchMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_labelSearchMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    } else if (isInserting) {
      context.missing(_isDefaultMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, ownerId, kind},
  ];
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      labelSearch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_search'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_default'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  Categories createAlias(String alias) {
    return Categories(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const ['UNIQUE(id, owner_id, kind)'];
  @override
  bool get dontWriteConstraints => true;
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String ownerId;
  final String kind;
  final String label;
  final String labelSearch;
  final int isDefault;
  final int createdAt;
  final int? archivedAt;
  const CategoryRow({
    required this.id,
    required this.ownerId,
    required this.kind,
    required this.label,
    required this.labelSearch,
    required this.isDefault,
    required this.createdAt,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    map['label_search'] = Variable<String>(labelSearch);
    map['is_default'] = Variable<int>(isDefault);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      kind: Value(kind),
      label: Value(label),
      labelSearch: Value(labelSearch),
      isDefault: Value(isDefault),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
      labelSearch: serializer.fromJson<String>(json['label_search']),
      isDefault: serializer.fromJson<int>(json['is_default']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      archivedAt: serializer.fromJson<int?>(json['archived_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
      'label_search': serializer.toJson<String>(labelSearch),
      'is_default': serializer.toJson<int>(isDefault),
      'created_at': serializer.toJson<int>(createdAt),
      'archived_at': serializer.toJson<int?>(archivedAt),
    };
  }

  CategoryRow copyWith({
    String? id,
    String? ownerId,
    String? kind,
    String? label,
    String? labelSearch,
    int? isDefault,
    int? createdAt,
    Value<int?> archivedAt = const Value.absent(),
  }) => CategoryRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    labelSearch: labelSearch ?? this.labelSearch,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  CategoryRow copyWithCompanion(CategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      labelSearch: data.labelSearch.present
          ? data.labelSearch.value
          : this.labelSearch,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('labelSearch: $labelSearch, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    kind,
    label,
    labelSearch,
    isDefault,
    createdAt,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.labelSearch == this.labelSearch &&
          other.isDefault == this.isDefault &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> kind;
  final Value<String> label;
  final Value<String> labelSearch;
  final Value<int> isDefault;
  final Value<int> createdAt;
  final Value<int?> archivedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.labelSearch = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String ownerId,
    required String kind,
    required String label,
    required String labelSearch,
    required int isDefault,
    required int createdAt,
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       kind = Value(kind),
       label = Value(label),
       labelSearch = Value(labelSearch),
       isDefault = Value(isDefault),
       createdAt = Value(createdAt);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<String>? labelSearch,
    Expression<int>? isDefault,
    Expression<int>? createdAt,
    Expression<int>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (labelSearch != null) 'label_search': labelSearch,
      if (isDefault != null) 'is_default': isDefault,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? kind,
    Value<String>? label,
    Value<String>? labelSearch,
    Value<int>? isDefault,
    Value<int>? createdAt,
    Value<int?>? archivedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      labelSearch: labelSearch ?? this.labelSearch,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (labelSearch.present) {
      map['label_search'] = Variable<String>(labelSearch.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<int>(isDefault.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('labelSearch: $labelSearch, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CategoryEssentials extends Table
    with TableInfo<CategoryEssentials, CategoryEssentialRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CategoryEssentials(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _categoryKindMeta = const VerificationMeta(
    'categoryKind',
  );
  late final GeneratedColumn<String> categoryKind = GeneratedColumn<String>(
    'category_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (category_kind = \'EXPENSE\')',
  );
  static const VerificationMeta _essentialMeta = const VerificationMeta(
    'essential',
  );
  late final GeneratedColumn<int> essential = GeneratedColumn<int>(
    'essential',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (essential IN (0, 1))',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    categoryId,
    ownerId,
    categoryKind,
    essential,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_essentials';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryEssentialRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('category_kind')) {
      context.handle(
        _categoryKindMeta,
        categoryKind.isAcceptableOrUnknown(
          data['category_kind']!,
          _categoryKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryKindMeta);
    }
    if (data.containsKey('essential')) {
      context.handle(
        _essentialMeta,
        essential.isAcceptableOrUnknown(data['essential']!, _essentialMeta),
      );
    } else if (isInserting) {
      context.missing(_essentialMeta);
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
  Set<GeneratedColumn> get $primaryKey => {categoryId};
  @override
  CategoryEssentialRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryEssentialRow(
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      categoryKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_kind'],
      )!,
      essential: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}essential'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  CategoryEssentials createAlias(String alias) {
    return CategoryEssentials(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(category_id, owner_id, category_kind)REFERENCES categories(id, owner_id, kind)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CategoryEssentialRow extends DataClass
    implements Insertable<CategoryEssentialRow> {
  final String categoryId;
  final String ownerId;
  final String categoryKind;
  final int essential;
  final int updatedAt;
  const CategoryEssentialRow({
    required this.categoryId,
    required this.ownerId,
    required this.categoryKind,
    required this.essential,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category_id'] = Variable<String>(categoryId);
    map['owner_id'] = Variable<String>(ownerId);
    map['category_kind'] = Variable<String>(categoryKind);
    map['essential'] = Variable<int>(essential);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  CategoryEssentialsCompanion toCompanion(bool nullToAbsent) {
    return CategoryEssentialsCompanion(
      categoryId: Value(categoryId),
      ownerId: Value(ownerId),
      categoryKind: Value(categoryKind),
      essential: Value(essential),
      updatedAt: Value(updatedAt),
    );
  }

  factory CategoryEssentialRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryEssentialRow(
      categoryId: serializer.fromJson<String>(json['category_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      categoryKind: serializer.fromJson<String>(json['category_kind']),
      essential: serializer.fromJson<int>(json['essential']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'category_id': serializer.toJson<String>(categoryId),
      'owner_id': serializer.toJson<String>(ownerId),
      'category_kind': serializer.toJson<String>(categoryKind),
      'essential': serializer.toJson<int>(essential),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  CategoryEssentialRow copyWith({
    String? categoryId,
    String? ownerId,
    String? categoryKind,
    int? essential,
    int? updatedAt,
  }) => CategoryEssentialRow(
    categoryId: categoryId ?? this.categoryId,
    ownerId: ownerId ?? this.ownerId,
    categoryKind: categoryKind ?? this.categoryKind,
    essential: essential ?? this.essential,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CategoryEssentialRow copyWithCompanion(CategoryEssentialsCompanion data) {
    return CategoryEssentialRow(
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      categoryKind: data.categoryKind.present
          ? data.categoryKind.value
          : this.categoryKind,
      essential: data.essential.present ? data.essential.value : this.essential,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryEssentialRow(')
          ..write('categoryId: $categoryId, ')
          ..write('ownerId: $ownerId, ')
          ..write('categoryKind: $categoryKind, ')
          ..write('essential: $essential, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(categoryId, ownerId, categoryKind, essential, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryEssentialRow &&
          other.categoryId == this.categoryId &&
          other.ownerId == this.ownerId &&
          other.categoryKind == this.categoryKind &&
          other.essential == this.essential &&
          other.updatedAt == this.updatedAt);
}

class CategoryEssentialsCompanion
    extends UpdateCompanion<CategoryEssentialRow> {
  final Value<String> categoryId;
  final Value<String> ownerId;
  final Value<String> categoryKind;
  final Value<int> essential;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const CategoryEssentialsCompanion({
    this.categoryId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.categoryKind = const Value.absent(),
    this.essential = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryEssentialsCompanion.insert({
    required String categoryId,
    required String ownerId,
    required String categoryKind,
    required int essential,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : categoryId = Value(categoryId),
       ownerId = Value(ownerId),
       categoryKind = Value(categoryKind),
       essential = Value(essential),
       updatedAt = Value(updatedAt);
  static Insertable<CategoryEssentialRow> custom({
    Expression<String>? categoryId,
    Expression<String>? ownerId,
    Expression<String>? categoryKind,
    Expression<int>? essential,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (categoryId != null) 'category_id': categoryId,
      if (ownerId != null) 'owner_id': ownerId,
      if (categoryKind != null) 'category_kind': categoryKind,
      if (essential != null) 'essential': essential,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryEssentialsCompanion copyWith({
    Value<String>? categoryId,
    Value<String>? ownerId,
    Value<String>? categoryKind,
    Value<int>? essential,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return CategoryEssentialsCompanion(
      categoryId: categoryId ?? this.categoryId,
      ownerId: ownerId ?? this.ownerId,
      categoryKind: categoryKind ?? this.categoryKind,
      essential: essential ?? this.essential,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (categoryKind.present) {
      map['category_kind'] = Variable<String>(categoryKind.value);
    }
    if (essential.present) {
      map['essential'] = Variable<int>(essential.value);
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
    return (StringBuffer('CategoryEssentialsCompanion(')
          ..write('categoryId: $categoryId, ')
          ..write('ownerId: $ownerId, ')
          ..write('categoryKind: $categoryKind, ')
          ..write('essential: $essential, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CyclePlans extends Table with TableInfo<CyclePlans, CyclePlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CyclePlans(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _cycleStartMeta = const VerificationMeta(
    'cycleStart',
  );
  late final GeneratedColumn<String> cycleStart = GeneratedColumn<String>(
    'cycle_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (cycle_start GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (version >= 1)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    cycleStart,
    version,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<CyclePlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('cycle_start')) {
      context.handle(
        _cycleStartMeta,
        cycleStart.isAcceptableOrUnknown(data['cycle_start']!, _cycleStartMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleStartMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerId, cycleStart, version},
    {id, ownerId},
  ];
  @override
  CyclePlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CyclePlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      cycleStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_start'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  CyclePlans createAlias(String alias) {
    return CyclePlans(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(owner_id, cycle_start, version)',
    'UNIQUE(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CyclePlanRow extends DataClass implements Insertable<CyclePlanRow> {
  final String id;
  final String ownerId;
  final String cycleStart;
  final int version;
  final int createdAt;
  const CyclePlanRow({
    required this.id,
    required this.ownerId,
    required this.cycleStart,
    required this.version,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['cycle_start'] = Variable<String>(cycleStart);
    map['version'] = Variable<int>(version);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CyclePlansCompanion toCompanion(bool nullToAbsent) {
    return CyclePlansCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      cycleStart: Value(cycleStart),
      version: Value(version),
      createdAt: Value(createdAt),
    );
  }

  factory CyclePlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CyclePlanRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      cycleStart: serializer.fromJson<String>(json['cycle_start']),
      version: serializer.fromJson<int>(json['version']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'cycle_start': serializer.toJson<String>(cycleStart),
      'version': serializer.toJson<int>(version),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  CyclePlanRow copyWith({
    String? id,
    String? ownerId,
    String? cycleStart,
    int? version,
    int? createdAt,
  }) => CyclePlanRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    cycleStart: cycleStart ?? this.cycleStart,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
  );
  CyclePlanRow copyWithCompanion(CyclePlansCompanion data) {
    return CyclePlanRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      cycleStart: data.cycleStart.present
          ? data.cycleStart.value
          : this.cycleStart,
      version: data.version.present ? data.version.value : this.version,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CyclePlanRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('cycleStart: $cycleStart, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerId, cycleStart, version, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CyclePlanRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.cycleStart == this.cycleStart &&
          other.version == this.version &&
          other.createdAt == this.createdAt);
}

class CyclePlansCompanion extends UpdateCompanion<CyclePlanRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> cycleStart;
  final Value<int> version;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CyclePlansCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.cycleStart = const Value.absent(),
    this.version = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CyclePlansCompanion.insert({
    required String id,
    required String ownerId,
    required String cycleStart,
    required int version,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       cycleStart = Value(cycleStart),
       version = Value(version),
       createdAt = Value(createdAt);
  static Insertable<CyclePlanRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? cycleStart,
    Expression<int>? version,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (cycleStart != null) 'cycle_start': cycleStart,
      if (version != null) 'version': version,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CyclePlansCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? cycleStart,
    Value<int>? version,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CyclePlansCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      cycleStart: cycleStart ?? this.cycleStart,
      version: version ?? this.version,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (cycleStart.present) {
      map['cycle_start'] = Variable<String>(cycleStart.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CyclePlansCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('cycleStart: $cycleStart, ')
          ..write('version: $version, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Envelopes extends Table with TableInfo<Envelopes, EnvelopeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Envelopes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (code IN (\'SAVINGS\', \'PERSONAL_USAGE\', \'PERSONAL_HELP\', \'HELP\', \'TITHE\', \'SAVINGS_SUB\'))',
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60)',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    code,
    parentId,
    label,
    sortOrder,
    createdAt,
    archivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'envelopes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnvelopeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, ownerId},
  ];
  @override
  EnvelopeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnvelopeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  Envelopes createAlias(String alias) {
    return Envelopes(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(id, owner_id)',
    'FOREIGN KEY(parent_id, owner_id)REFERENCES envelopes(id, owner_id)',
    'CHECK((code = \'SAVINGS_SUB\')=(parent_id IS NOT NULL))',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class EnvelopeRow extends DataClass implements Insertable<EnvelopeRow> {
  final String id;
  final String ownerId;
  final String code;
  final String? parentId;
  final String label;
  final int sortOrder;
  final int createdAt;
  final int? archivedAt;
  const EnvelopeRow({
    required this.id,
    required this.ownerId,
    required this.code,
    this.parentId,
    required this.label,
    required this.sortOrder,
    required this.createdAt,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['code'] = Variable<String>(code);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['label'] = Variable<String>(label);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    return map;
  }

  EnvelopesCompanion toCompanion(bool nullToAbsent) {
    return EnvelopesCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      code: Value(code),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      label: Value(label),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory EnvelopeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnvelopeRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      code: serializer.fromJson<String>(json['code']),
      parentId: serializer.fromJson<String?>(json['parent_id']),
      label: serializer.fromJson<String>(json['label']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      archivedAt: serializer.fromJson<int?>(json['archived_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'code': serializer.toJson<String>(code),
      'parent_id': serializer.toJson<String?>(parentId),
      'label': serializer.toJson<String>(label),
      'sort_order': serializer.toJson<int>(sortOrder),
      'created_at': serializer.toJson<int>(createdAt),
      'archived_at': serializer.toJson<int?>(archivedAt),
    };
  }

  EnvelopeRow copyWith({
    String? id,
    String? ownerId,
    String? code,
    Value<String?> parentId = const Value.absent(),
    String? label,
    int? sortOrder,
    int? createdAt,
    Value<int?> archivedAt = const Value.absent(),
  }) => EnvelopeRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    code: code ?? this.code,
    parentId: parentId.present ? parentId.value : this.parentId,
    label: label ?? this.label,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  EnvelopeRow copyWithCompanion(EnvelopesCompanion data) {
    return EnvelopeRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      code: data.code.present ? data.code.value : this.code,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      label: data.label.present ? data.label.value : this.label,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopeRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('code: $code, ')
          ..write('parentId: $parentId, ')
          ..write('label: $label, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    code,
    parentId,
    label,
    sortOrder,
    createdAt,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnvelopeRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.code == this.code &&
          other.parentId == this.parentId &&
          other.label == this.label &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt);
}

class EnvelopesCompanion extends UpdateCompanion<EnvelopeRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> code;
  final Value<String?> parentId;
  final Value<String> label;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int?> archivedAt;
  final Value<int> rowid;
  const EnvelopesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.code = const Value.absent(),
    this.parentId = const Value.absent(),
    this.label = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnvelopesCompanion.insert({
    required String id,
    required String ownerId,
    required String code,
    this.parentId = const Value.absent(),
    required String label,
    required int sortOrder,
    required int createdAt,
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       code = Value(code),
       label = Value(label),
       sortOrder = Value(sortOrder),
       createdAt = Value(createdAt);
  static Insertable<EnvelopeRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? code,
    Expression<String>? parentId,
    Expression<String>? label,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (code != null) 'code': code,
      if (parentId != null) 'parent_id': parentId,
      if (label != null) 'label': label,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnvelopesCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? code,
    Value<String?>? parentId,
    Value<String>? label,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int?>? archivedAt,
    Value<int>? rowid,
  }) {
    return EnvelopesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      code: code ?? this.code,
      parentId: parentId ?? this.parentId,
      label: label ?? this.label,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('code: $code, ')
          ..write('parentId: $parentId, ')
          ..write('label: $label, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CyclePlanLines extends Table
    with TableInfo<CyclePlanLines, CyclePlanLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CyclePlanLines(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineNoMeta = const VerificationMeta('lineNo');
  late final GeneratedColumn<int> lineNo = GeneratedColumn<int>(
    'line_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (line_no BETWEEN 1 AND 1000)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _categoryKindMeta = const VerificationMeta(
    'categoryKind',
  );
  late final GeneratedColumn<String> categoryKind = GeneratedColumn<String>(
    'category_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _plannedMinorMeta = const VerificationMeta(
    'plannedMinor',
  );
  late final GeneratedColumn<int> plannedMinor = GeneratedColumn<int>(
    'planned_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (planned_minor BETWEEN 0 AND 1000000000000000)',
  );
  static const VerificationMeta _capMinorMeta = const VerificationMeta(
    'capMinor',
  );
  late final GeneratedColumn<int> capMinor = GeneratedColumn<int>(
    'cap_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (cap_minor IS NULL OR cap_minor BETWEEN 1 AND 1000000000000000)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    planId,
    lineNo,
    ownerId,
    envelopeId,
    categoryId,
    categoryKind,
    plannedMinor,
    capMinor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_plan_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<CyclePlanLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('line_no')) {
      context.handle(
        _lineNoMeta,
        lineNo.isAcceptableOrUnknown(data['line_no']!, _lineNoMeta),
      );
    } else if (isInserting) {
      context.missing(_lineNoMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('category_kind')) {
      context.handle(
        _categoryKindMeta,
        categoryKind.isAcceptableOrUnknown(
          data['category_kind']!,
          _categoryKindMeta,
        ),
      );
    }
    if (data.containsKey('planned_minor')) {
      context.handle(
        _plannedMinorMeta,
        plannedMinor.isAcceptableOrUnknown(
          data['planned_minor']!,
          _plannedMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedMinorMeta);
    }
    if (data.containsKey('cap_minor')) {
      context.handle(
        _capMinorMeta,
        capMinor.isAcceptableOrUnknown(data['cap_minor']!, _capMinorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {planId, lineNo};
  @override
  CyclePlanLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CyclePlanLineRow(
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      lineNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_no'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      categoryKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_kind'],
      ),
      plannedMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}planned_minor'],
      )!,
      capMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cap_minor'],
      ),
    );
  }

  @override
  CyclePlanLines createAlias(String alias) {
    return CyclePlanLines(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(plan_id, line_no)',
    'CHECK((category_id IS NULL)=(category_kind IS NULL))',
    'CHECK(category_kind IS NULL OR category_kind = \'EXPENSE\')',
    'FOREIGN KEY(plan_id, owner_id)REFERENCES cycle_plans(id, owner_id)',
    'FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)',
    'FOREIGN KEY(category_id, owner_id, category_kind)REFERENCES categories(id, owner_id, kind)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CyclePlanLineRow extends DataClass
    implements Insertable<CyclePlanLineRow> {
  final String planId;
  final int lineNo;
  final String ownerId;
  final String envelopeId;
  final String? categoryId;
  final String? categoryKind;
  final int plannedMinor;
  final int? capMinor;
  const CyclePlanLineRow({
    required this.planId,
    required this.lineNo,
    required this.ownerId,
    required this.envelopeId,
    this.categoryId,
    this.categoryKind,
    required this.plannedMinor,
    this.capMinor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['plan_id'] = Variable<String>(planId);
    map['line_no'] = Variable<int>(lineNo);
    map['owner_id'] = Variable<String>(ownerId);
    map['envelope_id'] = Variable<String>(envelopeId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || categoryKind != null) {
      map['category_kind'] = Variable<String>(categoryKind);
    }
    map['planned_minor'] = Variable<int>(plannedMinor);
    if (!nullToAbsent || capMinor != null) {
      map['cap_minor'] = Variable<int>(capMinor);
    }
    return map;
  }

  CyclePlanLinesCompanion toCompanion(bool nullToAbsent) {
    return CyclePlanLinesCompanion(
      planId: Value(planId),
      lineNo: Value(lineNo),
      ownerId: Value(ownerId),
      envelopeId: Value(envelopeId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      categoryKind: categoryKind == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryKind),
      plannedMinor: Value(plannedMinor),
      capMinor: capMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(capMinor),
    );
  }

  factory CyclePlanLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CyclePlanLineRow(
      planId: serializer.fromJson<String>(json['plan_id']),
      lineNo: serializer.fromJson<int>(json['line_no']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      envelopeId: serializer.fromJson<String>(json['envelope_id']),
      categoryId: serializer.fromJson<String?>(json['category_id']),
      categoryKind: serializer.fromJson<String?>(json['category_kind']),
      plannedMinor: serializer.fromJson<int>(json['planned_minor']),
      capMinor: serializer.fromJson<int?>(json['cap_minor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'plan_id': serializer.toJson<String>(planId),
      'line_no': serializer.toJson<int>(lineNo),
      'owner_id': serializer.toJson<String>(ownerId),
      'envelope_id': serializer.toJson<String>(envelopeId),
      'category_id': serializer.toJson<String?>(categoryId),
      'category_kind': serializer.toJson<String?>(categoryKind),
      'planned_minor': serializer.toJson<int>(plannedMinor),
      'cap_minor': serializer.toJson<int?>(capMinor),
    };
  }

  CyclePlanLineRow copyWith({
    String? planId,
    int? lineNo,
    String? ownerId,
    String? envelopeId,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> categoryKind = const Value.absent(),
    int? plannedMinor,
    Value<int?> capMinor = const Value.absent(),
  }) => CyclePlanLineRow(
    planId: planId ?? this.planId,
    lineNo: lineNo ?? this.lineNo,
    ownerId: ownerId ?? this.ownerId,
    envelopeId: envelopeId ?? this.envelopeId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    categoryKind: categoryKind.present ? categoryKind.value : this.categoryKind,
    plannedMinor: plannedMinor ?? this.plannedMinor,
    capMinor: capMinor.present ? capMinor.value : this.capMinor,
  );
  CyclePlanLineRow copyWithCompanion(CyclePlanLinesCompanion data) {
    return CyclePlanLineRow(
      planId: data.planId.present ? data.planId.value : this.planId,
      lineNo: data.lineNo.present ? data.lineNo.value : this.lineNo,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryKind: data.categoryKind.present
          ? data.categoryKind.value
          : this.categoryKind,
      plannedMinor: data.plannedMinor.present
          ? data.plannedMinor.value
          : this.plannedMinor,
      capMinor: data.capMinor.present ? data.capMinor.value : this.capMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CyclePlanLineRow(')
          ..write('planId: $planId, ')
          ..write('lineNo: $lineNo, ')
          ..write('ownerId: $ownerId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryKind: $categoryKind, ')
          ..write('plannedMinor: $plannedMinor, ')
          ..write('capMinor: $capMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    planId,
    lineNo,
    ownerId,
    envelopeId,
    categoryId,
    categoryKind,
    plannedMinor,
    capMinor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CyclePlanLineRow &&
          other.planId == this.planId &&
          other.lineNo == this.lineNo &&
          other.ownerId == this.ownerId &&
          other.envelopeId == this.envelopeId &&
          other.categoryId == this.categoryId &&
          other.categoryKind == this.categoryKind &&
          other.plannedMinor == this.plannedMinor &&
          other.capMinor == this.capMinor);
}

class CyclePlanLinesCompanion extends UpdateCompanion<CyclePlanLineRow> {
  final Value<String> planId;
  final Value<int> lineNo;
  final Value<String> ownerId;
  final Value<String> envelopeId;
  final Value<String?> categoryId;
  final Value<String?> categoryKind;
  final Value<int> plannedMinor;
  final Value<int?> capMinor;
  final Value<int> rowid;
  const CyclePlanLinesCompanion({
    this.planId = const Value.absent(),
    this.lineNo = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryKind = const Value.absent(),
    this.plannedMinor = const Value.absent(),
    this.capMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CyclePlanLinesCompanion.insert({
    required String planId,
    required int lineNo,
    required String ownerId,
    required String envelopeId,
    this.categoryId = const Value.absent(),
    this.categoryKind = const Value.absent(),
    required int plannedMinor,
    this.capMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : planId = Value(planId),
       lineNo = Value(lineNo),
       ownerId = Value(ownerId),
       envelopeId = Value(envelopeId),
       plannedMinor = Value(plannedMinor);
  static Insertable<CyclePlanLineRow> custom({
    Expression<String>? planId,
    Expression<int>? lineNo,
    Expression<String>? ownerId,
    Expression<String>? envelopeId,
    Expression<String>? categoryId,
    Expression<String>? categoryKind,
    Expression<int>? plannedMinor,
    Expression<int>? capMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (planId != null) 'plan_id': planId,
      if (lineNo != null) 'line_no': lineNo,
      if (ownerId != null) 'owner_id': ownerId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryKind != null) 'category_kind': categoryKind,
      if (plannedMinor != null) 'planned_minor': plannedMinor,
      if (capMinor != null) 'cap_minor': capMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CyclePlanLinesCompanion copyWith({
    Value<String>? planId,
    Value<int>? lineNo,
    Value<String>? ownerId,
    Value<String>? envelopeId,
    Value<String?>? categoryId,
    Value<String?>? categoryKind,
    Value<int>? plannedMinor,
    Value<int?>? capMinor,
    Value<int>? rowid,
  }) {
    return CyclePlanLinesCompanion(
      planId: planId ?? this.planId,
      lineNo: lineNo ?? this.lineNo,
      ownerId: ownerId ?? this.ownerId,
      envelopeId: envelopeId ?? this.envelopeId,
      categoryId: categoryId ?? this.categoryId,
      categoryKind: categoryKind ?? this.categoryKind,
      plannedMinor: plannedMinor ?? this.plannedMinor,
      capMinor: capMinor ?? this.capMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (lineNo.present) {
      map['line_no'] = Variable<int>(lineNo.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryKind.present) {
      map['category_kind'] = Variable<String>(categoryKind.value);
    }
    if (plannedMinor.present) {
      map['planned_minor'] = Variable<int>(plannedMinor.value);
    }
    if (capMinor.present) {
      map['cap_minor'] = Variable<int>(capMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CyclePlanLinesCompanion(')
          ..write('planId: $planId, ')
          ..write('lineNo: $lineNo, ')
          ..write('ownerId: $ownerId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryKind: $categoryKind, ')
          ..write('plannedMinor: $plannedMinor, ')
          ..write('capMinor: $capMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AlertThresholds extends Table
    with TableInfo<AlertThresholds, AlertThresholdRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AlertThresholds(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _warningPercentMeta = const VerificationMeta(
    'warningPercent',
  );
  late final GeneratedColumn<int> warningPercent = GeneratedColumn<int>(
    'warning_percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (warning_percent BETWEEN 1 AND 99)',
  );
  static const VerificationMeta _limitPercentMeta = const VerificationMeta(
    'limitPercent',
  );
  late final GeneratedColumn<int> limitPercent = GeneratedColumn<int>(
    'limit_percent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (limit_percent BETWEEN 2 AND 100)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    warningPercent,
    limitPercent,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_thresholds';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertThresholdRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('warning_percent')) {
      context.handle(
        _warningPercentMeta,
        warningPercent.isAcceptableOrUnknown(
          data['warning_percent']!,
          _warningPercentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_warningPercentMeta);
    }
    if (data.containsKey('limit_percent')) {
      context.handle(
        _limitPercentMeta,
        limitPercent.isAcceptableOrUnknown(
          data['limit_percent']!,
          _limitPercentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_limitPercentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlertThresholdRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertThresholdRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      warningPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warning_percent'],
      )!,
      limitPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_percent'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  AlertThresholds createAlias(String alias) {
    return AlertThresholds(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK(warning_percent < limit_percent)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AlertThresholdRow extends DataClass
    implements Insertable<AlertThresholdRow> {
  final int id;
  final String ownerId;
  final int warningPercent;
  final int limitPercent;
  final int createdAt;
  const AlertThresholdRow({
    required this.id,
    required this.ownerId,
    required this.warningPercent,
    required this.limitPercent,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['warning_percent'] = Variable<int>(warningPercent);
    map['limit_percent'] = Variable<int>(limitPercent);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AlertThresholdsCompanion toCompanion(bool nullToAbsent) {
    return AlertThresholdsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      warningPercent: Value(warningPercent),
      limitPercent: Value(limitPercent),
      createdAt: Value(createdAt),
    );
  }

  factory AlertThresholdRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertThresholdRow(
      id: serializer.fromJson<int>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      warningPercent: serializer.fromJson<int>(json['warning_percent']),
      limitPercent: serializer.fromJson<int>(json['limit_percent']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'warning_percent': serializer.toJson<int>(warningPercent),
      'limit_percent': serializer.toJson<int>(limitPercent),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  AlertThresholdRow copyWith({
    int? id,
    String? ownerId,
    int? warningPercent,
    int? limitPercent,
    int? createdAt,
  }) => AlertThresholdRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    warningPercent: warningPercent ?? this.warningPercent,
    limitPercent: limitPercent ?? this.limitPercent,
    createdAt: createdAt ?? this.createdAt,
  );
  AlertThresholdRow copyWithCompanion(AlertThresholdsCompanion data) {
    return AlertThresholdRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      warningPercent: data.warningPercent.present
          ? data.warningPercent.value
          : this.warningPercent,
      limitPercent: data.limitPercent.present
          ? data.limitPercent.value
          : this.limitPercent,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertThresholdRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('warningPercent: $warningPercent, ')
          ..write('limitPercent: $limitPercent, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerId, warningPercent, limitPercent, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertThresholdRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.warningPercent == this.warningPercent &&
          other.limitPercent == this.limitPercent &&
          other.createdAt == this.createdAt);
}

class AlertThresholdsCompanion extends UpdateCompanion<AlertThresholdRow> {
  final Value<int> id;
  final Value<String> ownerId;
  final Value<int> warningPercent;
  final Value<int> limitPercent;
  final Value<int> createdAt;
  const AlertThresholdsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.warningPercent = const Value.absent(),
    this.limitPercent = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AlertThresholdsCompanion.insert({
    this.id = const Value.absent(),
    required String ownerId,
    required int warningPercent,
    required int limitPercent,
    required int createdAt,
  }) : ownerId = Value(ownerId),
       warningPercent = Value(warningPercent),
       limitPercent = Value(limitPercent),
       createdAt = Value(createdAt);
  static Insertable<AlertThresholdRow> custom({
    Expression<int>? id,
    Expression<String>? ownerId,
    Expression<int>? warningPercent,
    Expression<int>? limitPercent,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (warningPercent != null) 'warning_percent': warningPercent,
      if (limitPercent != null) 'limit_percent': limitPercent,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AlertThresholdsCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerId,
    Value<int>? warningPercent,
    Value<int>? limitPercent,
    Value<int>? createdAt,
  }) {
    return AlertThresholdsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      warningPercent: warningPercent ?? this.warningPercent,
      limitPercent: limitPercent ?? this.limitPercent,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (warningPercent.present) {
      map['warning_percent'] = Variable<int>(warningPercent.value);
    }
    if (limitPercent.present) {
      map['limit_percent'] = Variable<int>(limitPercent.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertThresholdsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('warningPercent: $warningPercent, ')
          ..write('limitPercent: $limitPercent, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class AccountFunctions extends Table
    with TableInfo<AccountFunctions, AccountFunctionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AccountFunctions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (family IN (\'ASSET\', \'LIABILITY\', \'EQUITY\', \'INCOME\', \'EXPENSE\'))',
  );
  static const VerificationMeta _isSingletonMeta = const VerificationMeta(
    'isSingleton',
  );
  late final GeneratedColumn<int> isSingleton = GeneratedColumn<int>(
    'is_singleton',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (is_singleton IN (0, 1))',
  );
  static const VerificationMeta _isBoundedMeta = const VerificationMeta(
    'isBounded',
  );
  late final GeneratedColumn<int> isBounded = GeneratedColumn<int>(
    'is_bounded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (is_bounded IN (0, 1))',
  );
  @override
  List<GeneratedColumn> get $columns => [code, family, isSingleton, isBounded];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_functions';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountFunctionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    } else if (isInserting) {
      context.missing(_familyMeta);
    }
    if (data.containsKey('is_singleton')) {
      context.handle(
        _isSingletonMeta,
        isSingleton.isAcceptableOrUnknown(
          data['is_singleton']!,
          _isSingletonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isSingletonMeta);
    }
    if (data.containsKey('is_bounded')) {
      context.handle(
        _isBoundedMeta,
        isBounded.isAcceptableOrUnknown(data['is_bounded']!, _isBoundedMeta),
      );
    } else if (isInserting) {
      context.missing(_isBoundedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {code, family},
  ];
  @override
  AccountFunctionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountFunctionRow(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      )!,
      isSingleton: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_singleton'],
      )!,
      isBounded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_bounded'],
      )!,
    );
  }

  @override
  AccountFunctions createAlias(String alias) {
    return AccountFunctions(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const ['UNIQUE(code, family)'];
  @override
  bool get dontWriteConstraints => true;
}

class AccountFunctionRow extends DataClass
    implements Insertable<AccountFunctionRow> {
  final String code;
  final String family;

  /// 1 : au plus un compte par propriétaire et par devise (comptes génériques).
  final int isSingleton;

  /// 1 : solde opérationnel borné à 10^15 (portefeuilles, ADR-063).
  final int isBounded;
  const AccountFunctionRow({
    required this.code,
    required this.family,
    required this.isSingleton,
    required this.isBounded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['family'] = Variable<String>(family);
    map['is_singleton'] = Variable<int>(isSingleton);
    map['is_bounded'] = Variable<int>(isBounded);
    return map;
  }

  AccountFunctionsCompanion toCompanion(bool nullToAbsent) {
    return AccountFunctionsCompanion(
      code: Value(code),
      family: Value(family),
      isSingleton: Value(isSingleton),
      isBounded: Value(isBounded),
    );
  }

  factory AccountFunctionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountFunctionRow(
      code: serializer.fromJson<String>(json['code']),
      family: serializer.fromJson<String>(json['family']),
      isSingleton: serializer.fromJson<int>(json['is_singleton']),
      isBounded: serializer.fromJson<int>(json['is_bounded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'family': serializer.toJson<String>(family),
      'is_singleton': serializer.toJson<int>(isSingleton),
      'is_bounded': serializer.toJson<int>(isBounded),
    };
  }

  AccountFunctionRow copyWith({
    String? code,
    String? family,
    int? isSingleton,
    int? isBounded,
  }) => AccountFunctionRow(
    code: code ?? this.code,
    family: family ?? this.family,
    isSingleton: isSingleton ?? this.isSingleton,
    isBounded: isBounded ?? this.isBounded,
  );
  AccountFunctionRow copyWithCompanion(AccountFunctionsCompanion data) {
    return AccountFunctionRow(
      code: data.code.present ? data.code.value : this.code,
      family: data.family.present ? data.family.value : this.family,
      isSingleton: data.isSingleton.present
          ? data.isSingleton.value
          : this.isSingleton,
      isBounded: data.isBounded.present ? data.isBounded.value : this.isBounded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountFunctionRow(')
          ..write('code: $code, ')
          ..write('family: $family, ')
          ..write('isSingleton: $isSingleton, ')
          ..write('isBounded: $isBounded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, family, isSingleton, isBounded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountFunctionRow &&
          other.code == this.code &&
          other.family == this.family &&
          other.isSingleton == this.isSingleton &&
          other.isBounded == this.isBounded);
}

class AccountFunctionsCompanion extends UpdateCompanion<AccountFunctionRow> {
  final Value<String> code;
  final Value<String> family;
  final Value<int> isSingleton;
  final Value<int> isBounded;
  final Value<int> rowid;
  const AccountFunctionsCompanion({
    this.code = const Value.absent(),
    this.family = const Value.absent(),
    this.isSingleton = const Value.absent(),
    this.isBounded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountFunctionsCompanion.insert({
    required String code,
    required String family,
    required int isSingleton,
    required int isBounded,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       family = Value(family),
       isSingleton = Value(isSingleton),
       isBounded = Value(isBounded);
  static Insertable<AccountFunctionRow> custom({
    Expression<String>? code,
    Expression<String>? family,
    Expression<int>? isSingleton,
    Expression<int>? isBounded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (family != null) 'family': family,
      if (isSingleton != null) 'is_singleton': isSingleton,
      if (isBounded != null) 'is_bounded': isBounded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountFunctionsCompanion copyWith({
    Value<String>? code,
    Value<String>? family,
    Value<int>? isSingleton,
    Value<int>? isBounded,
    Value<int>? rowid,
  }) {
    return AccountFunctionsCompanion(
      code: code ?? this.code,
      family: family ?? this.family,
      isSingleton: isSingleton ?? this.isSingleton,
      isBounded: isBounded ?? this.isBounded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    if (isSingleton.present) {
      map['is_singleton'] = Variable<int>(isSingleton.value);
    }
    if (isBounded.present) {
      map['is_bounded'] = Variable<int>(isBounded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountFunctionsCompanion(')
          ..write('code: $code, ')
          ..write('family: $family, ')
          ..write('isSingleton: $isSingleton, ')
          ..write('isBounded: $isBounded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Accounts extends Table with TableInfo<Accounts, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Accounts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _functionMeta = const VerificationMeta(
    'function',
  );
  late final GeneratedColumn<String> function = GeneratedColumn<String>(
    'function',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(currency) = 3 AND currency GLOB \'[A-Z][A-Z][A-Z]\')',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    family,
    function,
    currency,
    createdAt,
    archivedAt,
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
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    } else if (isInserting) {
      context.missing(_familyMeta);
    }
    if (data.containsKey('function')) {
      context.handle(
        _functionMeta,
        function.isAcceptableOrUnknown(data['function']!, _functionMeta),
      );
    } else if (isInserting) {
      context.missing(_functionMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, ownerId, currency},
  ];
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      )!,
      function: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}function'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}archived_at'],
      ),
    );
  }

  @override
  Accounts createAlias(String alias) {
    return Accounts(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(id, owner_id, currency)',
    'FOREIGN KEY(function, family)REFERENCES account_functions(code, family)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final String id;
  final String ownerId;
  final String family;
  final String function;
  final String currency;
  final int createdAt;
  final int? archivedAt;
  const AccountRow({
    required this.id,
    required this.ownerId,
    required this.family,
    required this.function,
    required this.currency,
    required this.createdAt,
    this.archivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['family'] = Variable<String>(family);
    map['function'] = Variable<String>(function);
    map['currency'] = Variable<String>(currency);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      family: Value(family),
      function: Value(function),
      currency: Value(currency),
      createdAt: Value(createdAt),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
    );
  }

  factory AccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      family: serializer.fromJson<String>(json['family']),
      function: serializer.fromJson<String>(json['function']),
      currency: serializer.fromJson<String>(json['currency']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      archivedAt: serializer.fromJson<int?>(json['archived_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'family': serializer.toJson<String>(family),
      'function': serializer.toJson<String>(function),
      'currency': serializer.toJson<String>(currency),
      'created_at': serializer.toJson<int>(createdAt),
      'archived_at': serializer.toJson<int?>(archivedAt),
    };
  }

  AccountRow copyWith({
    String? id,
    String? ownerId,
    String? family,
    String? function,
    String? currency,
    int? createdAt,
    Value<int?> archivedAt = const Value.absent(),
  }) => AccountRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    family: family ?? this.family,
    function: function ?? this.function,
    currency: currency ?? this.currency,
    createdAt: createdAt ?? this.createdAt,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
  );
  AccountRow copyWithCompanion(AccountsCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      family: data.family.present ? data.family.value : this.family,
      function: data.function.present ? data.function.value : this.function,
      currency: data.currency.present ? data.currency.value : this.currency,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('family: $family, ')
          ..write('function: $function, ')
          ..write('currency: $currency, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    family,
    function,
    currency,
    createdAt,
    archivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.family == this.family &&
          other.function == this.function &&
          other.currency == this.currency &&
          other.createdAt == this.createdAt &&
          other.archivedAt == this.archivedAt);
}

class AccountsCompanion extends UpdateCompanion<AccountRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> family;
  final Value<String> function;
  final Value<String> currency;
  final Value<int> createdAt;
  final Value<int?> archivedAt;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.family = const Value.absent(),
    this.function = const Value.absent(),
    this.currency = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String ownerId,
    required String family,
    required String function,
    required String currency,
    required int createdAt,
    this.archivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       family = Value(family),
       function = Value(function),
       currency = Value(currency),
       createdAt = Value(createdAt);
  static Insertable<AccountRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? family,
    Expression<String>? function,
    Expression<String>? currency,
    Expression<int>? createdAt,
    Expression<int>? archivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (family != null) 'family': family,
      if (function != null) 'function': function,
      if (currency != null) 'currency': currency,
      if (createdAt != null) 'created_at': createdAt,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? family,
    Value<String>? function,
    Value<String>? currency,
    Value<int>? createdAt,
    Value<int?>? archivedAt,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      family: family ?? this.family,
      function: function ?? this.function,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      archivedAt: archivedAt ?? this.archivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    if (function.present) {
      map['function'] = Variable<String>(function.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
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
          ..write('ownerId: $ownerId, ')
          ..write('family: $family, ')
          ..write('function: $function, ')
          ..write('currency: $currency, ')
          ..write('createdAt: $createdAt, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Wallets extends Table with TableInfo<Wallets, WalletRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Wallets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _accountFunctionMeta = const VerificationMeta(
    'accountFunction',
  );
  late final GeneratedColumn<String> accountFunction = GeneratedColumn<String>(
    'account_function',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (account_function = \'WALLET\')',
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (type IN (\'CASH\', \'MOBILE_MONEY\', \'PREPAID_CARD\', \'BANK_ACCOUNT\', \'OTHER\'))',
  );
  static const VerificationMeta _balancePolicyMeta = const VerificationMeta(
    'balancePolicy',
  );
  late final GeneratedColumn<String> balancePolicy = GeneratedColumn<String>(
    'balance_policy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (balance_policy = \'NON_NEGATIVE\')',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    accountId,
    currency,
    accountFunction,
    type,
    balancePolicy,
    label,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalletRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('account_function')) {
      context.handle(
        _accountFunctionMeta,
        accountFunction.isAcceptableOrUnknown(
          data['account_function']!,
          _accountFunctionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountFunctionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('balance_policy')) {
      context.handle(
        _balancePolicyMeta,
        balancePolicy.isAcceptableOrUnknown(
          data['balance_policy']!,
          _balancePolicyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balancePolicyMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, ownerId},
  ];
  @override
  WalletRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      accountFunction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_function'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      balancePolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}balance_policy'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  Wallets createAlias(String alias) {
    return Wallets(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(id, owner_id)',
    'FOREIGN KEY(account_id, owner_id, currency, account_function)REFERENCES accounts(id, owner_id, currency, function)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class WalletRow extends DataClass implements Insertable<WalletRow> {
  final String id;
  final String ownerId;

  /// Relation 1-1 avec un compte WALLET du même propriétaire et de la même devise.
  final String accountId;
  final String currency;
  final String accountFunction;
  final String type;
  final String balancePolicy;

  /// Libellé Unicode conservé tel que saisi, 1 à 60 caractères.
  final String label;
  final int createdAt;
  const WalletRow({
    required this.id,
    required this.ownerId,
    required this.accountId,
    required this.currency,
    required this.accountFunction,
    required this.type,
    required this.balancePolicy,
    required this.label,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['account_id'] = Variable<String>(accountId);
    map['currency'] = Variable<String>(currency);
    map['account_function'] = Variable<String>(accountFunction);
    map['type'] = Variable<String>(type);
    map['balance_policy'] = Variable<String>(balancePolicy);
    map['label'] = Variable<String>(label);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  WalletsCompanion toCompanion(bool nullToAbsent) {
    return WalletsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      accountId: Value(accountId),
      currency: Value(currency),
      accountFunction: Value(accountFunction),
      type: Value(type),
      balancePolicy: Value(balancePolicy),
      label: Value(label),
      createdAt: Value(createdAt),
    );
  }

  factory WalletRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      accountId: serializer.fromJson<String>(json['account_id']),
      currency: serializer.fromJson<String>(json['currency']),
      accountFunction: serializer.fromJson<String>(json['account_function']),
      type: serializer.fromJson<String>(json['type']),
      balancePolicy: serializer.fromJson<String>(json['balance_policy']),
      label: serializer.fromJson<String>(json['label']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'account_id': serializer.toJson<String>(accountId),
      'currency': serializer.toJson<String>(currency),
      'account_function': serializer.toJson<String>(accountFunction),
      'type': serializer.toJson<String>(type),
      'balance_policy': serializer.toJson<String>(balancePolicy),
      'label': serializer.toJson<String>(label),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  WalletRow copyWith({
    String? id,
    String? ownerId,
    String? accountId,
    String? currency,
    String? accountFunction,
    String? type,
    String? balancePolicy,
    String? label,
    int? createdAt,
  }) => WalletRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    accountId: accountId ?? this.accountId,
    currency: currency ?? this.currency,
    accountFunction: accountFunction ?? this.accountFunction,
    type: type ?? this.type,
    balancePolicy: balancePolicy ?? this.balancePolicy,
    label: label ?? this.label,
    createdAt: createdAt ?? this.createdAt,
  );
  WalletRow copyWithCompanion(WalletsCompanion data) {
    return WalletRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      currency: data.currency.present ? data.currency.value : this.currency,
      accountFunction: data.accountFunction.present
          ? data.accountFunction.value
          : this.accountFunction,
      type: data.type.present ? data.type.value : this.type,
      balancePolicy: data.balancePolicy.present
          ? data.balancePolicy.value
          : this.balancePolicy,
      label: data.label.present ? data.label.value : this.label,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('accountId: $accountId, ')
          ..write('currency: $currency, ')
          ..write('accountFunction: $accountFunction, ')
          ..write('type: $type, ')
          ..write('balancePolicy: $balancePolicy, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    accountId,
    currency,
    accountFunction,
    type,
    balancePolicy,
    label,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.accountId == this.accountId &&
          other.currency == this.currency &&
          other.accountFunction == this.accountFunction &&
          other.type == this.type &&
          other.balancePolicy == this.balancePolicy &&
          other.label == this.label &&
          other.createdAt == this.createdAt);
}

class WalletsCompanion extends UpdateCompanion<WalletRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> accountId;
  final Value<String> currency;
  final Value<String> accountFunction;
  final Value<String> type;
  final Value<String> balancePolicy;
  final Value<String> label;
  final Value<int> createdAt;
  final Value<int> rowid;
  const WalletsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.currency = const Value.absent(),
    this.accountFunction = const Value.absent(),
    this.type = const Value.absent(),
    this.balancePolicy = const Value.absent(),
    this.label = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletsCompanion.insert({
    required String id,
    required String ownerId,
    required String accountId,
    required String currency,
    required String accountFunction,
    required String type,
    required String balancePolicy,
    required String label,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       accountId = Value(accountId),
       currency = Value(currency),
       accountFunction = Value(accountFunction),
       type = Value(type),
       balancePolicy = Value(balancePolicy),
       label = Value(label),
       createdAt = Value(createdAt);
  static Insertable<WalletRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? accountId,
    Expression<String>? currency,
    Expression<String>? accountFunction,
    Expression<String>? type,
    Expression<String>? balancePolicy,
    Expression<String>? label,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (accountId != null) 'account_id': accountId,
      if (currency != null) 'currency': currency,
      if (accountFunction != null) 'account_function': accountFunction,
      if (type != null) 'type': type,
      if (balancePolicy != null) 'balance_policy': balancePolicy,
      if (label != null) 'label': label,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? accountId,
    Value<String>? currency,
    Value<String>? accountFunction,
    Value<String>? type,
    Value<String>? balancePolicy,
    Value<String>? label,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return WalletsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      accountId: accountId ?? this.accountId,
      currency: currency ?? this.currency,
      accountFunction: accountFunction ?? this.accountFunction,
      type: type ?? this.type,
      balancePolicy: balancePolicy ?? this.balancePolicy,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (accountFunction.present) {
      map['account_function'] = Variable<String>(accountFunction.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (balancePolicy.present) {
      map['balance_policy'] = Variable<String>(balancePolicy.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('accountId: $accountId, ')
          ..write('currency: $currency, ')
          ..write('accountFunction: $accountFunction, ')
          ..write('type: $type, ')
          ..write('balancePolicy: $balancePolicy, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class WalletLabelChanges extends Table
    with TableInfo<WalletLabelChanges, WalletLabelChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  WalletLabelChanges(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _oldLabelMeta = const VerificationMeta(
    'oldLabel',
  );
  late final GeneratedColumn<String> oldLabel = GeneratedColumn<String>(
    'old_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(old_label)) >= 1 AND length(old_label) <= 60)',
  );
  static const VerificationMeta _newLabelMeta = const VerificationMeta(
    'newLabel',
  );
  late final GeneratedColumn<String> newLabel = GeneratedColumn<String>(
    'new_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(new_label)) >= 1 AND length(new_label) <= 60)',
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  late final GeneratedColumn<int> changedAt = GeneratedColumn<int>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    walletId,
    oldLabel,
    newLabel,
    changedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallet_label_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalletLabelChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_walletIdMeta);
    }
    if (data.containsKey('old_label')) {
      context.handle(
        _oldLabelMeta,
        oldLabel.isAcceptableOrUnknown(data['old_label']!, _oldLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_oldLabelMeta);
    }
    if (data.containsKey('new_label')) {
      context.handle(
        _newLabelMeta,
        newLabel.isAcceptableOrUnknown(data['new_label']!, _newLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_newLabelMeta);
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_changedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletLabelChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletLabelChangeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      )!,
      oldLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_label'],
      )!,
      newLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_label'],
      )!,
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}changed_at'],
      )!,
    );
  }

  @override
  WalletLabelChanges createAlias(String alias) {
    return WalletLabelChanges(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK(new_label <> old_label)',
    'FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class WalletLabelChangeRow extends DataClass
    implements Insertable<WalletLabelChangeRow> {
  final String id;
  final String ownerId;
  final String walletId;
  final String oldLabel;
  final String newLabel;
  final int changedAt;
  const WalletLabelChangeRow({
    required this.id,
    required this.ownerId,
    required this.walletId,
    required this.oldLabel,
    required this.newLabel,
    required this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['wallet_id'] = Variable<String>(walletId);
    map['old_label'] = Variable<String>(oldLabel);
    map['new_label'] = Variable<String>(newLabel);
    map['changed_at'] = Variable<int>(changedAt);
    return map;
  }

  WalletLabelChangesCompanion toCompanion(bool nullToAbsent) {
    return WalletLabelChangesCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      walletId: Value(walletId),
      oldLabel: Value(oldLabel),
      newLabel: Value(newLabel),
      changedAt: Value(changedAt),
    );
  }

  factory WalletLabelChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletLabelChangeRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      walletId: serializer.fromJson<String>(json['wallet_id']),
      oldLabel: serializer.fromJson<String>(json['old_label']),
      newLabel: serializer.fromJson<String>(json['new_label']),
      changedAt: serializer.fromJson<int>(json['changed_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'wallet_id': serializer.toJson<String>(walletId),
      'old_label': serializer.toJson<String>(oldLabel),
      'new_label': serializer.toJson<String>(newLabel),
      'changed_at': serializer.toJson<int>(changedAt),
    };
  }

  WalletLabelChangeRow copyWith({
    String? id,
    String? ownerId,
    String? walletId,
    String? oldLabel,
    String? newLabel,
    int? changedAt,
  }) => WalletLabelChangeRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    walletId: walletId ?? this.walletId,
    oldLabel: oldLabel ?? this.oldLabel,
    newLabel: newLabel ?? this.newLabel,
    changedAt: changedAt ?? this.changedAt,
  );
  WalletLabelChangeRow copyWithCompanion(WalletLabelChangesCompanion data) {
    return WalletLabelChangeRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      oldLabel: data.oldLabel.present ? data.oldLabel.value : this.oldLabel,
      newLabel: data.newLabel.present ? data.newLabel.value : this.newLabel,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletLabelChangeRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('oldLabel: $oldLabel, ')
          ..write('newLabel: $newLabel, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerId, walletId, oldLabel, newLabel, changedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletLabelChangeRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.walletId == this.walletId &&
          other.oldLabel == this.oldLabel &&
          other.newLabel == this.newLabel &&
          other.changedAt == this.changedAt);
}

class WalletLabelChangesCompanion
    extends UpdateCompanion<WalletLabelChangeRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> walletId;
  final Value<String> oldLabel;
  final Value<String> newLabel;
  final Value<int> changedAt;
  final Value<int> rowid;
  const WalletLabelChangesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.walletId = const Value.absent(),
    this.oldLabel = const Value.absent(),
    this.newLabel = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletLabelChangesCompanion.insert({
    required String id,
    required String ownerId,
    required String walletId,
    required String oldLabel,
    required String newLabel,
    required int changedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       walletId = Value(walletId),
       oldLabel = Value(oldLabel),
       newLabel = Value(newLabel),
       changedAt = Value(changedAt);
  static Insertable<WalletLabelChangeRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? walletId,
    Expression<String>? oldLabel,
    Expression<String>? newLabel,
    Expression<int>? changedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (walletId != null) 'wallet_id': walletId,
      if (oldLabel != null) 'old_label': oldLabel,
      if (newLabel != null) 'new_label': newLabel,
      if (changedAt != null) 'changed_at': changedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletLabelChangesCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? walletId,
    Value<String>? oldLabel,
    Value<String>? newLabel,
    Value<int>? changedAt,
    Value<int>? rowid,
  }) {
    return WalletLabelChangesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      walletId: walletId ?? this.walletId,
      oldLabel: oldLabel ?? this.oldLabel,
      newLabel: newLabel ?? this.newLabel,
      changedAt: changedAt ?? this.changedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (oldLabel.present) {
      map['old_label'] = Variable<String>(oldLabel.value);
    }
    if (newLabel.present) {
      map['new_label'] = Variable<String>(newLabel.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<int>(changedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletLabelChangesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('oldLabel: $oldLabel, ')
          ..write('newLabel: $newLabel, ')
          ..write('changedAt: $changedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class BackupEvents extends Table with TableInfo<BackupEvents, BackupEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  BackupEvents(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (schema_version >= 8)',
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, schemaVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'backup_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<BackupEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BackupEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BackupEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  BackupEvents createAlias(String alias) {
    return BackupEvents(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class BackupEventRow extends DataClass implements Insertable<BackupEventRow> {
  final String id;
  final int createdAt;
  final int schemaVersion;
  const BackupEventRow({
    required this.id,
    required this.createdAt,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  BackupEventsCompanion toCompanion(bool nullToAbsent) {
    return BackupEventsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory BackupEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BackupEventRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      schemaVersion: serializer.fromJson<int>(json['schema_version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'created_at': serializer.toJson<int>(createdAt),
      'schema_version': serializer.toJson<int>(schemaVersion),
    };
  }

  BackupEventRow copyWith({String? id, int? createdAt, int? schemaVersion}) =>
      BackupEventRow(
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        schemaVersion: schemaVersion ?? this.schemaVersion,
      );
  BackupEventRow copyWithCompanion(BackupEventsCompanion data) {
    return BackupEventRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BackupEventRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, schemaVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BackupEventRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.schemaVersion == this.schemaVersion);
}

class BackupEventsCompanion extends UpdateCompanion<BackupEventRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const BackupEventsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BackupEventsCompanion.insert({
    required String id,
    required int createdAt,
    required int schemaVersion,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       schemaVersion = Value(schemaVersion);
  static Insertable<BackupEventRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BackupEventsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return BackupEventsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BackupEventsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CycleSettings extends Table
    with TableInfo<CycleSettings, CycleSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CycleSettings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  late final GeneratedColumn<int> startDay = GeneratedColumn<int>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (start_day BETWEEN 1 AND 28)',
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (effective_from GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    startDay,
    effectiveFrom,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerId, effectiveFrom},
  ];
  @override
  CycleSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleSettingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_day'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  CycleSettings createAlias(String alias) {
    return CycleSettings(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(owner_id, effective_from)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CycleSettingRow extends DataClass implements Insertable<CycleSettingRow> {
  final String id;
  final String ownerId;
  final int startDay;
  final String effectiveFrom;
  final int createdAt;
  const CycleSettingRow({
    required this.id,
    required this.ownerId,
    required this.startDay,
    required this.effectiveFrom,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['start_day'] = Variable<int>(startDay);
    map['effective_from'] = Variable<String>(effectiveFrom);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CycleSettingsCompanion toCompanion(bool nullToAbsent) {
    return CycleSettingsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      startDay: Value(startDay),
      effectiveFrom: Value(effectiveFrom),
      createdAt: Value(createdAt),
    );
  }

  factory CycleSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleSettingRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      startDay: serializer.fromJson<int>(json['start_day']),
      effectiveFrom: serializer.fromJson<String>(json['effective_from']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'start_day': serializer.toJson<int>(startDay),
      'effective_from': serializer.toJson<String>(effectiveFrom),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  CycleSettingRow copyWith({
    String? id,
    String? ownerId,
    int? startDay,
    String? effectiveFrom,
    int? createdAt,
  }) => CycleSettingRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    startDay: startDay ?? this.startDay,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    createdAt: createdAt ?? this.createdAt,
  );
  CycleSettingRow copyWithCompanion(CycleSettingsCompanion data) {
    return CycleSettingRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleSettingRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('startDay: $startDay, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerId, startDay, effectiveFrom, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleSettingRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.startDay == this.startDay &&
          other.effectiveFrom == this.effectiveFrom &&
          other.createdAt == this.createdAt);
}

class CycleSettingsCompanion extends UpdateCompanion<CycleSettingRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<int> startDay;
  final Value<String> effectiveFrom;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CycleSettingsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.startDay = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CycleSettingsCompanion.insert({
    required String id,
    required String ownerId,
    required int startDay,
    required String effectiveFrom,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       startDay = Value(startDay),
       effectiveFrom = Value(effectiveFrom),
       createdAt = Value(createdAt);
  static Insertable<CycleSettingRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<int>? startDay,
    Expression<String>? effectiveFrom,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (startDay != null) 'start_day': startDay,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CycleSettingsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<int>? startDay,
    Value<String>? effectiveFrom,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CycleSettingsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      startDay: startDay ?? this.startDay,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<int>(startDay.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleSettingsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('startDay: $startDay, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class EnvelopeCarryRules extends Table
    with TableInfo<EnvelopeCarryRules, EnvelopeCarryRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  EnvelopeCarryRules(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ruleMeta = const VerificationMeta('rule');
  late final GeneratedColumn<String> rule = GeneratedColumn<String>(
    'rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (rule IN (\'ACCUMULATE\', \'TO_SAVINGS\', \'UNTIL_PAID\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [envelopeId, ownerId, rule];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'envelope_carry_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnvelopeCarryRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('rule')) {
      context.handle(
        _ruleMeta,
        rule.isAcceptableOrUnknown(data['rule']!, _ruleMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {envelopeId};
  @override
  EnvelopeCarryRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnvelopeCarryRuleRow(
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      rule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule'],
      )!,
    );
  }

  @override
  EnvelopeCarryRules createAlias(String alias) {
    return EnvelopeCarryRules(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class EnvelopeCarryRuleRow extends DataClass
    implements Insertable<EnvelopeCarryRuleRow> {
  final String envelopeId;
  final String ownerId;
  final String rule;
  const EnvelopeCarryRuleRow({
    required this.envelopeId,
    required this.ownerId,
    required this.rule,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['envelope_id'] = Variable<String>(envelopeId);
    map['owner_id'] = Variable<String>(ownerId);
    map['rule'] = Variable<String>(rule);
    return map;
  }

  EnvelopeCarryRulesCompanion toCompanion(bool nullToAbsent) {
    return EnvelopeCarryRulesCompanion(
      envelopeId: Value(envelopeId),
      ownerId: Value(ownerId),
      rule: Value(rule),
    );
  }

  factory EnvelopeCarryRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnvelopeCarryRuleRow(
      envelopeId: serializer.fromJson<String>(json['envelope_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      rule: serializer.fromJson<String>(json['rule']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'envelope_id': serializer.toJson<String>(envelopeId),
      'owner_id': serializer.toJson<String>(ownerId),
      'rule': serializer.toJson<String>(rule),
    };
  }

  EnvelopeCarryRuleRow copyWith({
    String? envelopeId,
    String? ownerId,
    String? rule,
  }) => EnvelopeCarryRuleRow(
    envelopeId: envelopeId ?? this.envelopeId,
    ownerId: ownerId ?? this.ownerId,
    rule: rule ?? this.rule,
  );
  EnvelopeCarryRuleRow copyWithCompanion(EnvelopeCarryRulesCompanion data) {
    return EnvelopeCarryRuleRow(
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      rule: data.rule.present ? data.rule.value : this.rule,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopeCarryRuleRow(')
          ..write('envelopeId: $envelopeId, ')
          ..write('ownerId: $ownerId, ')
          ..write('rule: $rule')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(envelopeId, ownerId, rule);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnvelopeCarryRuleRow &&
          other.envelopeId == this.envelopeId &&
          other.ownerId == this.ownerId &&
          other.rule == this.rule);
}

class EnvelopeCarryRulesCompanion
    extends UpdateCompanion<EnvelopeCarryRuleRow> {
  final Value<String> envelopeId;
  final Value<String> ownerId;
  final Value<String> rule;
  final Value<int> rowid;
  const EnvelopeCarryRulesCompanion({
    this.envelopeId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.rule = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EnvelopeCarryRulesCompanion.insert({
    required String envelopeId,
    required String ownerId,
    required String rule,
    this.rowid = const Value.absent(),
  }) : envelopeId = Value(envelopeId),
       ownerId = Value(ownerId),
       rule = Value(rule);
  static Insertable<EnvelopeCarryRuleRow> custom({
    Expression<String>? envelopeId,
    Expression<String>? ownerId,
    Expression<String>? rule,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (ownerId != null) 'owner_id': ownerId,
      if (rule != null) 'rule': rule,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EnvelopeCarryRulesCompanion copyWith({
    Value<String>? envelopeId,
    Value<String>? ownerId,
    Value<String>? rule,
    Value<int>? rowid,
  }) {
    return EnvelopeCarryRulesCompanion(
      envelopeId: envelopeId ?? this.envelopeId,
      ownerId: ownerId ?? this.ownerId,
      rule: rule ?? this.rule,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (rule.present) {
      map['rule'] = Variable<String>(rule.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopeCarryRulesCompanion(')
          ..write('envelopeId: $envelopeId, ')
          ..write('ownerId: $ownerId, ')
          ..write('rule: $rule, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CycleClosures extends Table
    with TableInfo<CycleClosures, CycleClosureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CycleClosures(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _cycleStartMeta = const VerificationMeta(
    'cycleStart',
  );
  late final GeneratedColumn<String> cycleStart = GeneratedColumn<String>(
    'cycle_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (cycle_start GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _cycleEndMeta = const VerificationMeta(
    'cycleEnd',
  );
  late final GeneratedColumn<String> cycleEnd = GeneratedColumn<String>(
    'cycle_end',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (cycle_end GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  late final GeneratedColumn<int> closedAt = GeneratedColumn<int>(
    'closed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    cycleStart,
    cycleEnd,
    closedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_closures';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleClosureRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('cycle_start')) {
      context.handle(
        _cycleStartMeta,
        cycleStart.isAcceptableOrUnknown(data['cycle_start']!, _cycleStartMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleStartMeta);
    }
    if (data.containsKey('cycle_end')) {
      context.handle(
        _cycleEndMeta,
        cycleEnd.isAcceptableOrUnknown(data['cycle_end']!, _cycleEndMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleEndMeta);
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_closedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {ownerId, cycleStart},
    {id, ownerId},
  ];
  @override
  CycleClosureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleClosureRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      cycleStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_start'],
      )!,
      cycleEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_end'],
      )!,
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closed_at'],
      )!,
    );
  }

  @override
  CycleClosures createAlias(String alias) {
    return CycleClosures(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(owner_id, cycle_start)',
    'UNIQUE(id, owner_id)',
    'CHECK(cycle_end >= cycle_start)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CycleClosureRow extends DataClass implements Insertable<CycleClosureRow> {
  final String id;
  final String ownerId;
  final String cycleStart;
  final String cycleEnd;
  final int closedAt;
  const CycleClosureRow({
    required this.id,
    required this.ownerId,
    required this.cycleStart,
    required this.cycleEnd,
    required this.closedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['cycle_start'] = Variable<String>(cycleStart);
    map['cycle_end'] = Variable<String>(cycleEnd);
    map['closed_at'] = Variable<int>(closedAt);
    return map;
  }

  CycleClosuresCompanion toCompanion(bool nullToAbsent) {
    return CycleClosuresCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      cycleStart: Value(cycleStart),
      cycleEnd: Value(cycleEnd),
      closedAt: Value(closedAt),
    );
  }

  factory CycleClosureRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleClosureRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      cycleStart: serializer.fromJson<String>(json['cycle_start']),
      cycleEnd: serializer.fromJson<String>(json['cycle_end']),
      closedAt: serializer.fromJson<int>(json['closed_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'cycle_start': serializer.toJson<String>(cycleStart),
      'cycle_end': serializer.toJson<String>(cycleEnd),
      'closed_at': serializer.toJson<int>(closedAt),
    };
  }

  CycleClosureRow copyWith({
    String? id,
    String? ownerId,
    String? cycleStart,
    String? cycleEnd,
    int? closedAt,
  }) => CycleClosureRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    cycleStart: cycleStart ?? this.cycleStart,
    cycleEnd: cycleEnd ?? this.cycleEnd,
    closedAt: closedAt ?? this.closedAt,
  );
  CycleClosureRow copyWithCompanion(CycleClosuresCompanion data) {
    return CycleClosureRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      cycleStart: data.cycleStart.present
          ? data.cycleStart.value
          : this.cycleStart,
      cycleEnd: data.cycleEnd.present ? data.cycleEnd.value : this.cycleEnd,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleClosureRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('cycleStart: $cycleStart, ')
          ..write('cycleEnd: $cycleEnd, ')
          ..write('closedAt: $closedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerId, cycleStart, cycleEnd, closedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleClosureRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.cycleStart == this.cycleStart &&
          other.cycleEnd == this.cycleEnd &&
          other.closedAt == this.closedAt);
}

class CycleClosuresCompanion extends UpdateCompanion<CycleClosureRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> cycleStart;
  final Value<String> cycleEnd;
  final Value<int> closedAt;
  final Value<int> rowid;
  const CycleClosuresCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.cycleStart = const Value.absent(),
    this.cycleEnd = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CycleClosuresCompanion.insert({
    required String id,
    required String ownerId,
    required String cycleStart,
    required String cycleEnd,
    required int closedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       cycleStart = Value(cycleStart),
       cycleEnd = Value(cycleEnd),
       closedAt = Value(closedAt);
  static Insertable<CycleClosureRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? cycleStart,
    Expression<String>? cycleEnd,
    Expression<int>? closedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (cycleStart != null) 'cycle_start': cycleStart,
      if (cycleEnd != null) 'cycle_end': cycleEnd,
      if (closedAt != null) 'closed_at': closedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CycleClosuresCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? cycleStart,
    Value<String>? cycleEnd,
    Value<int>? closedAt,
    Value<int>? rowid,
  }) {
    return CycleClosuresCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      cycleStart: cycleStart ?? this.cycleStart,
      cycleEnd: cycleEnd ?? this.cycleEnd,
      closedAt: closedAt ?? this.closedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (cycleStart.present) {
      map['cycle_start'] = Variable<String>(cycleStart.value);
    }
    if (cycleEnd.present) {
      map['cycle_end'] = Variable<String>(cycleEnd.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<int>(closedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleClosuresCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('cycleStart: $cycleStart, ')
          ..write('cycleEnd: $cycleEnd, ')
          ..write('closedAt: $closedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CycleClosureLines extends Table
    with TableInfo<CycleClosureLines, CycleClosureLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CycleClosureLines(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _closureIdMeta = const VerificationMeta(
    'closureId',
  );
  late final GeneratedColumn<String> closureId = GeneratedColumn<String>(
    'closure_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineNoMeta = const VerificationMeta('lineNo');
  late final GeneratedColumn<int> lineNo = GeneratedColumn<int>(
    'line_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (line_no BETWEEN 1 AND 1000)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _openingMeta = const VerificationMeta(
    'opening',
  );
  late final GeneratedColumn<String> opening = GeneratedColumn<String>(
    'opening',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (opening GLOB \'[0-9-]*\' AND length(opening) BETWEEN 1 AND 41)',
  );
  static const VerificationMeta _inflowsMeta = const VerificationMeta(
    'inflows',
  );
  late final GeneratedColumn<String> inflows = GeneratedColumn<String>(
    'inflows',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (inflows GLOB \'[0-9]*\' AND length(inflows) BETWEEN 1 AND 40)',
  );
  static const VerificationMeta _outflowsMeta = const VerificationMeta(
    'outflows',
  );
  late final GeneratedColumn<String> outflows = GeneratedColumn<String>(
    'outflows',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (outflows GLOB \'[0-9]*\' AND length(outflows) BETWEEN 1 AND 40)',
  );
  static const VerificationMeta _closingMeta = const VerificationMeta(
    'closing',
  );
  late final GeneratedColumn<String> closing = GeneratedColumn<String>(
    'closing',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (closing GLOB \'[0-9-]*\' AND length(closing) BETWEEN 1 AND 41)',
  );
  static const VerificationMeta _toSavingsMeta = const VerificationMeta(
    'toSavings',
  );
  late final GeneratedColumn<String> toSavings = GeneratedColumn<String>(
    'to_savings',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (to_savings GLOB \'[0-9]*\' AND length(to_savings) BETWEEN 1 AND 40)',
  );
  static const VerificationMeta _retainedMeta = const VerificationMeta(
    'retained',
  );
  late final GeneratedColumn<String> retained = GeneratedColumn<String>(
    'retained',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (retained GLOB \'[0-9]*\' AND length(retained) BETWEEN 1 AND 40)',
  );
  static const VerificationMeta _overrunCauseMeta = const VerificationMeta(
    'overrunCause',
  );
  late final GeneratedColumn<String> overrunCause = GeneratedColumn<String>(
    'overrun_cause',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (overrun_cause IN (\'URGENCY\', \'INSUFFICIENT_BUDGET\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    closureId,
    lineNo,
    ownerId,
    envelopeId,
    opening,
    inflows,
    outflows,
    closing,
    toSavings,
    retained,
    overrunCause,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_closure_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleClosureLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('closure_id')) {
      context.handle(
        _closureIdMeta,
        closureId.isAcceptableOrUnknown(data['closure_id']!, _closureIdMeta),
      );
    } else if (isInserting) {
      context.missing(_closureIdMeta);
    }
    if (data.containsKey('line_no')) {
      context.handle(
        _lineNoMeta,
        lineNo.isAcceptableOrUnknown(data['line_no']!, _lineNoMeta),
      );
    } else if (isInserting) {
      context.missing(_lineNoMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    }
    if (data.containsKey('opening')) {
      context.handle(
        _openingMeta,
        opening.isAcceptableOrUnknown(data['opening']!, _openingMeta),
      );
    } else if (isInserting) {
      context.missing(_openingMeta);
    }
    if (data.containsKey('inflows')) {
      context.handle(
        _inflowsMeta,
        inflows.isAcceptableOrUnknown(data['inflows']!, _inflowsMeta),
      );
    } else if (isInserting) {
      context.missing(_inflowsMeta);
    }
    if (data.containsKey('outflows')) {
      context.handle(
        _outflowsMeta,
        outflows.isAcceptableOrUnknown(data['outflows']!, _outflowsMeta),
      );
    } else if (isInserting) {
      context.missing(_outflowsMeta);
    }
    if (data.containsKey('closing')) {
      context.handle(
        _closingMeta,
        closing.isAcceptableOrUnknown(data['closing']!, _closingMeta),
      );
    } else if (isInserting) {
      context.missing(_closingMeta);
    }
    if (data.containsKey('to_savings')) {
      context.handle(
        _toSavingsMeta,
        toSavings.isAcceptableOrUnknown(data['to_savings']!, _toSavingsMeta),
      );
    } else if (isInserting) {
      context.missing(_toSavingsMeta);
    }
    if (data.containsKey('retained')) {
      context.handle(
        _retainedMeta,
        retained.isAcceptableOrUnknown(data['retained']!, _retainedMeta),
      );
    } else if (isInserting) {
      context.missing(_retainedMeta);
    }
    if (data.containsKey('overrun_cause')) {
      context.handle(
        _overrunCauseMeta,
        overrunCause.isAcceptableOrUnknown(
          data['overrun_cause']!,
          _overrunCauseMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {closureId, lineNo};
  @override
  CycleClosureLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleClosureLineRow(
      closureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closure_id'],
      )!,
      lineNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_no'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      ),
      opening: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}opening'],
      )!,
      inflows: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inflows'],
      )!,
      outflows: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outflows'],
      )!,
      closing: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closing'],
      )!,
      toSavings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_savings'],
      )!,
      retained: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}retained'],
      )!,
      overrunCause: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overrun_cause'],
      ),
    );
  }

  @override
  CycleClosureLines createAlias(String alias) {
    return CycleClosureLines(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(closure_id, line_no)',
    'FOREIGN KEY(closure_id, owner_id)REFERENCES cycle_closures(id, owner_id)',
    'FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CycleClosureLineRow extends DataClass
    implements Insertable<CycleClosureLineRow> {
  final String closureId;
  final int lineNo;
  final String ownerId;
  final String? envelopeId;
  final String opening;
  final String inflows;
  final String outflows;
  final String closing;
  final String toSavings;
  final String retained;

  /// Dépassement qualifié (AC-055-01) ; nul si non précisé ou sans déficit.
  final String? overrunCause;
  const CycleClosureLineRow({
    required this.closureId,
    required this.lineNo,
    required this.ownerId,
    this.envelopeId,
    required this.opening,
    required this.inflows,
    required this.outflows,
    required this.closing,
    required this.toSavings,
    required this.retained,
    this.overrunCause,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['closure_id'] = Variable<String>(closureId);
    map['line_no'] = Variable<int>(lineNo);
    map['owner_id'] = Variable<String>(ownerId);
    if (!nullToAbsent || envelopeId != null) {
      map['envelope_id'] = Variable<String>(envelopeId);
    }
    map['opening'] = Variable<String>(opening);
    map['inflows'] = Variable<String>(inflows);
    map['outflows'] = Variable<String>(outflows);
    map['closing'] = Variable<String>(closing);
    map['to_savings'] = Variable<String>(toSavings);
    map['retained'] = Variable<String>(retained);
    if (!nullToAbsent || overrunCause != null) {
      map['overrun_cause'] = Variable<String>(overrunCause);
    }
    return map;
  }

  CycleClosureLinesCompanion toCompanion(bool nullToAbsent) {
    return CycleClosureLinesCompanion(
      closureId: Value(closureId),
      lineNo: Value(lineNo),
      ownerId: Value(ownerId),
      envelopeId: envelopeId == null && nullToAbsent
          ? const Value.absent()
          : Value(envelopeId),
      opening: Value(opening),
      inflows: Value(inflows),
      outflows: Value(outflows),
      closing: Value(closing),
      toSavings: Value(toSavings),
      retained: Value(retained),
      overrunCause: overrunCause == null && nullToAbsent
          ? const Value.absent()
          : Value(overrunCause),
    );
  }

  factory CycleClosureLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleClosureLineRow(
      closureId: serializer.fromJson<String>(json['closure_id']),
      lineNo: serializer.fromJson<int>(json['line_no']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      envelopeId: serializer.fromJson<String?>(json['envelope_id']),
      opening: serializer.fromJson<String>(json['opening']),
      inflows: serializer.fromJson<String>(json['inflows']),
      outflows: serializer.fromJson<String>(json['outflows']),
      closing: serializer.fromJson<String>(json['closing']),
      toSavings: serializer.fromJson<String>(json['to_savings']),
      retained: serializer.fromJson<String>(json['retained']),
      overrunCause: serializer.fromJson<String?>(json['overrun_cause']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'closure_id': serializer.toJson<String>(closureId),
      'line_no': serializer.toJson<int>(lineNo),
      'owner_id': serializer.toJson<String>(ownerId),
      'envelope_id': serializer.toJson<String?>(envelopeId),
      'opening': serializer.toJson<String>(opening),
      'inflows': serializer.toJson<String>(inflows),
      'outflows': serializer.toJson<String>(outflows),
      'closing': serializer.toJson<String>(closing),
      'to_savings': serializer.toJson<String>(toSavings),
      'retained': serializer.toJson<String>(retained),
      'overrun_cause': serializer.toJson<String?>(overrunCause),
    };
  }

  CycleClosureLineRow copyWith({
    String? closureId,
    int? lineNo,
    String? ownerId,
    Value<String?> envelopeId = const Value.absent(),
    String? opening,
    String? inflows,
    String? outflows,
    String? closing,
    String? toSavings,
    String? retained,
    Value<String?> overrunCause = const Value.absent(),
  }) => CycleClosureLineRow(
    closureId: closureId ?? this.closureId,
    lineNo: lineNo ?? this.lineNo,
    ownerId: ownerId ?? this.ownerId,
    envelopeId: envelopeId.present ? envelopeId.value : this.envelopeId,
    opening: opening ?? this.opening,
    inflows: inflows ?? this.inflows,
    outflows: outflows ?? this.outflows,
    closing: closing ?? this.closing,
    toSavings: toSavings ?? this.toSavings,
    retained: retained ?? this.retained,
    overrunCause: overrunCause.present ? overrunCause.value : this.overrunCause,
  );
  CycleClosureLineRow copyWithCompanion(CycleClosureLinesCompanion data) {
    return CycleClosureLineRow(
      closureId: data.closureId.present ? data.closureId.value : this.closureId,
      lineNo: data.lineNo.present ? data.lineNo.value : this.lineNo,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      opening: data.opening.present ? data.opening.value : this.opening,
      inflows: data.inflows.present ? data.inflows.value : this.inflows,
      outflows: data.outflows.present ? data.outflows.value : this.outflows,
      closing: data.closing.present ? data.closing.value : this.closing,
      toSavings: data.toSavings.present ? data.toSavings.value : this.toSavings,
      retained: data.retained.present ? data.retained.value : this.retained,
      overrunCause: data.overrunCause.present
          ? data.overrunCause.value
          : this.overrunCause,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleClosureLineRow(')
          ..write('closureId: $closureId, ')
          ..write('lineNo: $lineNo, ')
          ..write('ownerId: $ownerId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('opening: $opening, ')
          ..write('inflows: $inflows, ')
          ..write('outflows: $outflows, ')
          ..write('closing: $closing, ')
          ..write('toSavings: $toSavings, ')
          ..write('retained: $retained, ')
          ..write('overrunCause: $overrunCause')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    closureId,
    lineNo,
    ownerId,
    envelopeId,
    opening,
    inflows,
    outflows,
    closing,
    toSavings,
    retained,
    overrunCause,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleClosureLineRow &&
          other.closureId == this.closureId &&
          other.lineNo == this.lineNo &&
          other.ownerId == this.ownerId &&
          other.envelopeId == this.envelopeId &&
          other.opening == this.opening &&
          other.inflows == this.inflows &&
          other.outflows == this.outflows &&
          other.closing == this.closing &&
          other.toSavings == this.toSavings &&
          other.retained == this.retained &&
          other.overrunCause == this.overrunCause);
}

class CycleClosureLinesCompanion extends UpdateCompanion<CycleClosureLineRow> {
  final Value<String> closureId;
  final Value<int> lineNo;
  final Value<String> ownerId;
  final Value<String?> envelopeId;
  final Value<String> opening;
  final Value<String> inflows;
  final Value<String> outflows;
  final Value<String> closing;
  final Value<String> toSavings;
  final Value<String> retained;
  final Value<String?> overrunCause;
  final Value<int> rowid;
  const CycleClosureLinesCompanion({
    this.closureId = const Value.absent(),
    this.lineNo = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.opening = const Value.absent(),
    this.inflows = const Value.absent(),
    this.outflows = const Value.absent(),
    this.closing = const Value.absent(),
    this.toSavings = const Value.absent(),
    this.retained = const Value.absent(),
    this.overrunCause = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CycleClosureLinesCompanion.insert({
    required String closureId,
    required int lineNo,
    required String ownerId,
    this.envelopeId = const Value.absent(),
    required String opening,
    required String inflows,
    required String outflows,
    required String closing,
    required String toSavings,
    required String retained,
    this.overrunCause = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : closureId = Value(closureId),
       lineNo = Value(lineNo),
       ownerId = Value(ownerId),
       opening = Value(opening),
       inflows = Value(inflows),
       outflows = Value(outflows),
       closing = Value(closing),
       toSavings = Value(toSavings),
       retained = Value(retained);
  static Insertable<CycleClosureLineRow> custom({
    Expression<String>? closureId,
    Expression<int>? lineNo,
    Expression<String>? ownerId,
    Expression<String>? envelopeId,
    Expression<String>? opening,
    Expression<String>? inflows,
    Expression<String>? outflows,
    Expression<String>? closing,
    Expression<String>? toSavings,
    Expression<String>? retained,
    Expression<String>? overrunCause,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (closureId != null) 'closure_id': closureId,
      if (lineNo != null) 'line_no': lineNo,
      if (ownerId != null) 'owner_id': ownerId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (opening != null) 'opening': opening,
      if (inflows != null) 'inflows': inflows,
      if (outflows != null) 'outflows': outflows,
      if (closing != null) 'closing': closing,
      if (toSavings != null) 'to_savings': toSavings,
      if (retained != null) 'retained': retained,
      if (overrunCause != null) 'overrun_cause': overrunCause,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CycleClosureLinesCompanion copyWith({
    Value<String>? closureId,
    Value<int>? lineNo,
    Value<String>? ownerId,
    Value<String?>? envelopeId,
    Value<String>? opening,
    Value<String>? inflows,
    Value<String>? outflows,
    Value<String>? closing,
    Value<String>? toSavings,
    Value<String>? retained,
    Value<String?>? overrunCause,
    Value<int>? rowid,
  }) {
    return CycleClosureLinesCompanion(
      closureId: closureId ?? this.closureId,
      lineNo: lineNo ?? this.lineNo,
      ownerId: ownerId ?? this.ownerId,
      envelopeId: envelopeId ?? this.envelopeId,
      opening: opening ?? this.opening,
      inflows: inflows ?? this.inflows,
      outflows: outflows ?? this.outflows,
      closing: closing ?? this.closing,
      toSavings: toSavings ?? this.toSavings,
      retained: retained ?? this.retained,
      overrunCause: overrunCause ?? this.overrunCause,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (closureId.present) {
      map['closure_id'] = Variable<String>(closureId.value);
    }
    if (lineNo.present) {
      map['line_no'] = Variable<int>(lineNo.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (opening.present) {
      map['opening'] = Variable<String>(opening.value);
    }
    if (inflows.present) {
      map['inflows'] = Variable<String>(inflows.value);
    }
    if (outflows.present) {
      map['outflows'] = Variable<String>(outflows.value);
    }
    if (closing.present) {
      map['closing'] = Variable<String>(closing.value);
    }
    if (toSavings.present) {
      map['to_savings'] = Variable<String>(toSavings.value);
    }
    if (retained.present) {
      map['retained'] = Variable<String>(retained.value);
    }
    if (overrunCause.present) {
      map['overrun_cause'] = Variable<String>(overrunCause.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleClosureLinesCompanion(')
          ..write('closureId: $closureId, ')
          ..write('lineNo: $lineNo, ')
          ..write('ownerId: $ownerId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('opening: $opening, ')
          ..write('inflows: $inflows, ')
          ..write('outflows: $outflows, ')
          ..write('closing: $closing, ')
          ..write('toSavings: $toSavings, ')
          ..write('retained: $retained, ')
          ..write('overrunCause: $overrunCause, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ClosureMovements extends Table
    with TableInfo<ClosureMovements, ClosureMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ClosureMovements(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _closureIdMeta = const VerificationMeta(
    'closureId',
  );
  late final GeneratedColumn<String> closureId = GeneratedColumn<String>(
    'closure_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _movementIdMeta = const VerificationMeta(
    'movementId',
  );
  late final GeneratedColumn<String> movementId = GeneratedColumn<String>(
    'movement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [closureId, movementId, ownerId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'closure_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClosureMovementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('closure_id')) {
      context.handle(
        _closureIdMeta,
        closureId.isAcceptableOrUnknown(data['closure_id']!, _closureIdMeta),
      );
    } else if (isInserting) {
      context.missing(_closureIdMeta);
    }
    if (data.containsKey('movement_id')) {
      context.handle(
        _movementIdMeta,
        movementId.isAcceptableOrUnknown(data['movement_id']!, _movementIdMeta),
      );
    } else if (isInserting) {
      context.missing(_movementIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {movementId};
  @override
  ClosureMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClosureMovementRow(
      closureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closure_id'],
      )!,
      movementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
    );
  }

  @override
  ClosureMovements createAlias(String alias) {
    return ClosureMovements(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(closure_id, owner_id)REFERENCES cycle_closures(id, owner_id)',
    'FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ClosureMovementRow extends DataClass
    implements Insertable<ClosureMovementRow> {
  final String closureId;
  final String movementId;
  final String ownerId;
  const ClosureMovementRow({
    required this.closureId,
    required this.movementId,
    required this.ownerId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['closure_id'] = Variable<String>(closureId);
    map['movement_id'] = Variable<String>(movementId);
    map['owner_id'] = Variable<String>(ownerId);
    return map;
  }

  ClosureMovementsCompanion toCompanion(bool nullToAbsent) {
    return ClosureMovementsCompanion(
      closureId: Value(closureId),
      movementId: Value(movementId),
      ownerId: Value(ownerId),
    );
  }

  factory ClosureMovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClosureMovementRow(
      closureId: serializer.fromJson<String>(json['closure_id']),
      movementId: serializer.fromJson<String>(json['movement_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'closure_id': serializer.toJson<String>(closureId),
      'movement_id': serializer.toJson<String>(movementId),
      'owner_id': serializer.toJson<String>(ownerId),
    };
  }

  ClosureMovementRow copyWith({
    String? closureId,
    String? movementId,
    String? ownerId,
  }) => ClosureMovementRow(
    closureId: closureId ?? this.closureId,
    movementId: movementId ?? this.movementId,
    ownerId: ownerId ?? this.ownerId,
  );
  ClosureMovementRow copyWithCompanion(ClosureMovementsCompanion data) {
    return ClosureMovementRow(
      closureId: data.closureId.present ? data.closureId.value : this.closureId,
      movementId: data.movementId.present
          ? data.movementId.value
          : this.movementId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClosureMovementRow(')
          ..write('closureId: $closureId, ')
          ..write('movementId: $movementId, ')
          ..write('ownerId: $ownerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(closureId, movementId, ownerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClosureMovementRow &&
          other.closureId == this.closureId &&
          other.movementId == this.movementId &&
          other.ownerId == this.ownerId);
}

class ClosureMovementsCompanion extends UpdateCompanion<ClosureMovementRow> {
  final Value<String> closureId;
  final Value<String> movementId;
  final Value<String> ownerId;
  final Value<int> rowid;
  const ClosureMovementsCompanion({
    this.closureId = const Value.absent(),
    this.movementId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClosureMovementsCompanion.insert({
    required String closureId,
    required String movementId,
    required String ownerId,
    this.rowid = const Value.absent(),
  }) : closureId = Value(closureId),
       movementId = Value(movementId),
       ownerId = Value(ownerId);
  static Insertable<ClosureMovementRow> custom({
    Expression<String>? closureId,
    Expression<String>? movementId,
    Expression<String>? ownerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (closureId != null) 'closure_id': closureId,
      if (movementId != null) 'movement_id': movementId,
      if (ownerId != null) 'owner_id': ownerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClosureMovementsCompanion copyWith({
    Value<String>? closureId,
    Value<String>? movementId,
    Value<String>? ownerId,
    Value<int>? rowid,
  }) {
    return ClosureMovementsCompanion(
      closureId: closureId ?? this.closureId,
      movementId: movementId ?? this.movementId,
      ownerId: ownerId ?? this.ownerId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (closureId.present) {
      map['closure_id'] = Variable<String>(closureId.value);
    }
    if (movementId.present) {
      map['movement_id'] = Variable<String>(movementId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClosureMovementsCompanion(')
          ..write('closureId: $closureId, ')
          ..write('movementId: $movementId, ')
          ..write('ownerId: $ownerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Derogations extends Table with TableInfo<Derogations, DerogationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Derogations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _movementIdMeta = const VerificationMeta(
    'movementId',
  );
  late final GeneratedColumn<String> movementId = GeneratedColumn<String>(
    'movement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (amount_minor BETWEEN 1 AND 1000000000000000)',
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(trim(reason)) >= 1 AND length(reason) <= 280)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    movementId,
    amountMinor,
    reason,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'derogations';
  @override
  VerificationContext validateIntegrity(
    Insertable<DerogationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('movement_id')) {
      context.handle(
        _movementIdMeta,
        movementId.isAcceptableOrUnknown(data['movement_id']!, _movementIdMeta),
      );
    } else if (isInserting) {
      context.missing(_movementIdMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DerogationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DerogationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      movementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_id'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  Derogations createAlias(String alias) {
    return Derogations(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class DerogationRow extends DataClass implements Insertable<DerogationRow> {
  final String id;
  final String ownerId;
  final String movementId;
  final int amountMinor;
  final String reason;
  final int createdAt;
  const DerogationRow({
    required this.id,
    required this.ownerId,
    required this.movementId,
    required this.amountMinor,
    required this.reason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['movement_id'] = Variable<String>(movementId);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  DerogationsCompanion toCompanion(bool nullToAbsent) {
    return DerogationsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      movementId: Value(movementId),
      amountMinor: Value(amountMinor),
      reason: Value(reason),
      createdAt: Value(createdAt),
    );
  }

  factory DerogationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DerogationRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      movementId: serializer.fromJson<String>(json['movement_id']),
      amountMinor: serializer.fromJson<int>(json['amount_minor']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'movement_id': serializer.toJson<String>(movementId),
      'amount_minor': serializer.toJson<int>(amountMinor),
      'reason': serializer.toJson<String>(reason),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  DerogationRow copyWith({
    String? id,
    String? ownerId,
    String? movementId,
    int? amountMinor,
    String? reason,
    int? createdAt,
  }) => DerogationRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    movementId: movementId ?? this.movementId,
    amountMinor: amountMinor ?? this.amountMinor,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
  );
  DerogationRow copyWithCompanion(DerogationsCompanion data) {
    return DerogationRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      movementId: data.movementId.present
          ? data.movementId.value
          : this.movementId,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DerogationRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('movementId: $movementId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerId, movementId, amountMinor, reason, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DerogationRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.movementId == this.movementId &&
          other.amountMinor == this.amountMinor &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt);
}

class DerogationsCompanion extends UpdateCompanion<DerogationRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> movementId;
  final Value<int> amountMinor;
  final Value<String> reason;
  final Value<int> createdAt;
  final Value<int> rowid;
  const DerogationsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.movementId = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DerogationsCompanion.insert({
    required String id,
    required String ownerId,
    required String movementId,
    required int amountMinor,
    required String reason,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       movementId = Value(movementId),
       amountMinor = Value(amountMinor),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<DerogationRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? movementId,
    Expression<int>? amountMinor,
    Expression<String>? reason,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (movementId != null) 'movement_id': movementId,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DerogationsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? movementId,
    Value<int>? amountMinor,
    Value<String>? reason,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return DerogationsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      movementId: movementId ?? this.movementId,
      amountMinor: amountMinor ?? this.amountMinor,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (movementId.present) {
      map['movement_id'] = Variable<String>(movementId.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DerogationsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('movementId: $movementId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AllocationRules extends Table
    with TableInfo<AllocationRules, AllocationRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AllocationRules(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _policyIdMeta = const VerificationMeta(
    'policyId',
  );
  late final GeneratedColumn<String> policyId = GeneratedColumn<String>(
    'policy_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sortRankMeta = const VerificationMeta(
    'sortRank',
  );
  late final GeneratedColumn<int> sortRank = GeneratedColumn<int>(
    'sort_rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (sort_rank BETWEEN 1 AND 5)',
  );
  static const VerificationMeta _basisPointsMeta = const VerificationMeta(
    'basisPoints',
  );
  late final GeneratedColumn<int> basisPoints = GeneratedColumn<int>(
    'basis_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (basis_points BETWEEN 0 AND 10000)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    policyId,
    ownerId,
    envelopeId,
    sortRank,
    basisPoints,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocation_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllocationRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('policy_id')) {
      context.handle(
        _policyIdMeta,
        policyId.isAcceptableOrUnknown(data['policy_id']!, _policyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_policyIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('sort_rank')) {
      context.handle(
        _sortRankMeta,
        sortRank.isAcceptableOrUnknown(data['sort_rank']!, _sortRankMeta),
      );
    } else if (isInserting) {
      context.missing(_sortRankMeta);
    }
    if (data.containsKey('basis_points')) {
      context.handle(
        _basisPointsMeta,
        basisPoints.isAcceptableOrUnknown(
          data['basis_points']!,
          _basisPointsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_basisPointsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {policyId, envelopeId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {policyId, sortRank},
  ];
  @override
  AllocationRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllocationRuleRow(
      policyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}policy_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      )!,
      sortRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_rank'],
      )!,
      basisPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}basis_points'],
      )!,
    );
  }

  @override
  AllocationRules createAlias(String alias) {
    return AllocationRules(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(policy_id, envelope_id)',
    'UNIQUE(policy_id, sort_rank)',
    'FOREIGN KEY(policy_id, owner_id)REFERENCES allocation_policies(id, owner_id)',
    'FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AllocationRuleRow extends DataClass
    implements Insertable<AllocationRuleRow> {
  final String policyId;
  final String ownerId;
  final String envelopeId;

  /// Ordre stable de référence pour la répartition des restes.
  final int sortRank;
  final int basisPoints;
  const AllocationRuleRow({
    required this.policyId,
    required this.ownerId,
    required this.envelopeId,
    required this.sortRank,
    required this.basisPoints,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['policy_id'] = Variable<String>(policyId);
    map['owner_id'] = Variable<String>(ownerId);
    map['envelope_id'] = Variable<String>(envelopeId);
    map['sort_rank'] = Variable<int>(sortRank);
    map['basis_points'] = Variable<int>(basisPoints);
    return map;
  }

  AllocationRulesCompanion toCompanion(bool nullToAbsent) {
    return AllocationRulesCompanion(
      policyId: Value(policyId),
      ownerId: Value(ownerId),
      envelopeId: Value(envelopeId),
      sortRank: Value(sortRank),
      basisPoints: Value(basisPoints),
    );
  }

  factory AllocationRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllocationRuleRow(
      policyId: serializer.fromJson<String>(json['policy_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      envelopeId: serializer.fromJson<String>(json['envelope_id']),
      sortRank: serializer.fromJson<int>(json['sort_rank']),
      basisPoints: serializer.fromJson<int>(json['basis_points']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'policy_id': serializer.toJson<String>(policyId),
      'owner_id': serializer.toJson<String>(ownerId),
      'envelope_id': serializer.toJson<String>(envelopeId),
      'sort_rank': serializer.toJson<int>(sortRank),
      'basis_points': serializer.toJson<int>(basisPoints),
    };
  }

  AllocationRuleRow copyWith({
    String? policyId,
    String? ownerId,
    String? envelopeId,
    int? sortRank,
    int? basisPoints,
  }) => AllocationRuleRow(
    policyId: policyId ?? this.policyId,
    ownerId: ownerId ?? this.ownerId,
    envelopeId: envelopeId ?? this.envelopeId,
    sortRank: sortRank ?? this.sortRank,
    basisPoints: basisPoints ?? this.basisPoints,
  );
  AllocationRuleRow copyWithCompanion(AllocationRulesCompanion data) {
    return AllocationRuleRow(
      policyId: data.policyId.present ? data.policyId.value : this.policyId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      sortRank: data.sortRank.present ? data.sortRank.value : this.sortRank,
      basisPoints: data.basisPoints.present
          ? data.basisPoints.value
          : this.basisPoints,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllocationRuleRow(')
          ..write('policyId: $policyId, ')
          ..write('ownerId: $ownerId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('sortRank: $sortRank, ')
          ..write('basisPoints: $basisPoints')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(policyId, ownerId, envelopeId, sortRank, basisPoints);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllocationRuleRow &&
          other.policyId == this.policyId &&
          other.ownerId == this.ownerId &&
          other.envelopeId == this.envelopeId &&
          other.sortRank == this.sortRank &&
          other.basisPoints == this.basisPoints);
}

class AllocationRulesCompanion extends UpdateCompanion<AllocationRuleRow> {
  final Value<String> policyId;
  final Value<String> ownerId;
  final Value<String> envelopeId;
  final Value<int> sortRank;
  final Value<int> basisPoints;
  final Value<int> rowid;
  const AllocationRulesCompanion({
    this.policyId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.sortRank = const Value.absent(),
    this.basisPoints = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationRulesCompanion.insert({
    required String policyId,
    required String ownerId,
    required String envelopeId,
    required int sortRank,
    required int basisPoints,
    this.rowid = const Value.absent(),
  }) : policyId = Value(policyId),
       ownerId = Value(ownerId),
       envelopeId = Value(envelopeId),
       sortRank = Value(sortRank),
       basisPoints = Value(basisPoints);
  static Insertable<AllocationRuleRow> custom({
    Expression<String>? policyId,
    Expression<String>? ownerId,
    Expression<String>? envelopeId,
    Expression<int>? sortRank,
    Expression<int>? basisPoints,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (policyId != null) 'policy_id': policyId,
      if (ownerId != null) 'owner_id': ownerId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (sortRank != null) 'sort_rank': sortRank,
      if (basisPoints != null) 'basis_points': basisPoints,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationRulesCompanion copyWith({
    Value<String>? policyId,
    Value<String>? ownerId,
    Value<String>? envelopeId,
    Value<int>? sortRank,
    Value<int>? basisPoints,
    Value<int>? rowid,
  }) {
    return AllocationRulesCompanion(
      policyId: policyId ?? this.policyId,
      ownerId: ownerId ?? this.ownerId,
      envelopeId: envelopeId ?? this.envelopeId,
      sortRank: sortRank ?? this.sortRank,
      basisPoints: basisPoints ?? this.basisPoints,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (policyId.present) {
      map['policy_id'] = Variable<String>(policyId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (sortRank.present) {
      map['sort_rank'] = Variable<int>(sortRank.value);
    }
    if (basisPoints.present) {
      map['basis_points'] = Variable<int>(basisPoints.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationRulesCompanion(')
          ..write('policyId: $policyId, ')
          ..write('ownerId: $ownerId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('sortRank: $sortRank, ')
          ..write('basisPoints: $basisPoints, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class BudgetLines extends Table with TableInfo<BudgetLines, BudgetLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  BudgetLines(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _movementIdMeta = const VerificationMeta(
    'movementId',
  );
  late final GeneratedColumn<String> movementId = GeneratedColumn<String>(
    'movement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineNoMeta = const VerificationMeta('lineNo');
  late final GeneratedColumn<int> lineNo = GeneratedColumn<int>(
    'line_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (line_no BETWEEN 1 AND 100)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (amount_minor <> 0 AND amount_minor BETWEEN -1000000000000000 AND 1000000000000000)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    movementId,
    lineNo,
    ownerId,
    walletId,
    envelopeId,
    amountMinor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('movement_id')) {
      context.handle(
        _movementIdMeta,
        movementId.isAcceptableOrUnknown(data['movement_id']!, _movementIdMeta),
      );
    } else if (isInserting) {
      context.missing(_movementIdMeta);
    }
    if (data.containsKey('line_no')) {
      context.handle(
        _lineNoMeta,
        lineNo.isAcceptableOrUnknown(data['line_no']!, _lineNoMeta),
      );
    } else if (isInserting) {
      context.missing(_lineNoMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_walletIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {movementId, lineNo};
  @override
  BudgetLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetLineRow(
      movementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_id'],
      )!,
      lineNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_no'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      )!,
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      ),
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
    );
  }

  @override
  BudgetLines createAlias(String alias) {
    return BudgetLines(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(movement_id, line_no)',
    'FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id)',
    'FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id)',
    'FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class BudgetLineRow extends DataClass implements Insertable<BudgetLineRow> {
  final String movementId;
  final int lineNo;
  final String ownerId;
  final String walletId;
  final String? envelopeId;
  final int amountMinor;
  const BudgetLineRow({
    required this.movementId,
    required this.lineNo,
    required this.ownerId,
    required this.walletId,
    this.envelopeId,
    required this.amountMinor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['movement_id'] = Variable<String>(movementId);
    map['line_no'] = Variable<int>(lineNo);
    map['owner_id'] = Variable<String>(ownerId);
    map['wallet_id'] = Variable<String>(walletId);
    if (!nullToAbsent || envelopeId != null) {
      map['envelope_id'] = Variable<String>(envelopeId);
    }
    map['amount_minor'] = Variable<int>(amountMinor);
    return map;
  }

  BudgetLinesCompanion toCompanion(bool nullToAbsent) {
    return BudgetLinesCompanion(
      movementId: Value(movementId),
      lineNo: Value(lineNo),
      ownerId: Value(ownerId),
      walletId: Value(walletId),
      envelopeId: envelopeId == null && nullToAbsent
          ? const Value.absent()
          : Value(envelopeId),
      amountMinor: Value(amountMinor),
    );
  }

  factory BudgetLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetLineRow(
      movementId: serializer.fromJson<String>(json['movement_id']),
      lineNo: serializer.fromJson<int>(json['line_no']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      walletId: serializer.fromJson<String>(json['wallet_id']),
      envelopeId: serializer.fromJson<String?>(json['envelope_id']),
      amountMinor: serializer.fromJson<int>(json['amount_minor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'movement_id': serializer.toJson<String>(movementId),
      'line_no': serializer.toJson<int>(lineNo),
      'owner_id': serializer.toJson<String>(ownerId),
      'wallet_id': serializer.toJson<String>(walletId),
      'envelope_id': serializer.toJson<String?>(envelopeId),
      'amount_minor': serializer.toJson<int>(amountMinor),
    };
  }

  BudgetLineRow copyWith({
    String? movementId,
    int? lineNo,
    String? ownerId,
    String? walletId,
    Value<String?> envelopeId = const Value.absent(),
    int? amountMinor,
  }) => BudgetLineRow(
    movementId: movementId ?? this.movementId,
    lineNo: lineNo ?? this.lineNo,
    ownerId: ownerId ?? this.ownerId,
    walletId: walletId ?? this.walletId,
    envelopeId: envelopeId.present ? envelopeId.value : this.envelopeId,
    amountMinor: amountMinor ?? this.amountMinor,
  );
  BudgetLineRow copyWithCompanion(BudgetLinesCompanion data) {
    return BudgetLineRow(
      movementId: data.movementId.present
          ? data.movementId.value
          : this.movementId,
      lineNo: data.lineNo.present ? data.lineNo.value : this.lineNo,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetLineRow(')
          ..write('movementId: $movementId, ')
          ..write('lineNo: $lineNo, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('amountMinor: $amountMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    movementId,
    lineNo,
    ownerId,
    walletId,
    envelopeId,
    amountMinor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetLineRow &&
          other.movementId == this.movementId &&
          other.lineNo == this.lineNo &&
          other.ownerId == this.ownerId &&
          other.walletId == this.walletId &&
          other.envelopeId == this.envelopeId &&
          other.amountMinor == this.amountMinor);
}

class BudgetLinesCompanion extends UpdateCompanion<BudgetLineRow> {
  final Value<String> movementId;
  final Value<int> lineNo;
  final Value<String> ownerId;
  final Value<String> walletId;
  final Value<String?> envelopeId;
  final Value<int> amountMinor;
  final Value<int> rowid;
  const BudgetLinesCompanion({
    this.movementId = const Value.absent(),
    this.lineNo = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.walletId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetLinesCompanion.insert({
    required String movementId,
    required int lineNo,
    required String ownerId,
    required String walletId,
    this.envelopeId = const Value.absent(),
    required int amountMinor,
    this.rowid = const Value.absent(),
  }) : movementId = Value(movementId),
       lineNo = Value(lineNo),
       ownerId = Value(ownerId),
       walletId = Value(walletId),
       amountMinor = Value(amountMinor);
  static Insertable<BudgetLineRow> custom({
    Expression<String>? movementId,
    Expression<int>? lineNo,
    Expression<String>? ownerId,
    Expression<String>? walletId,
    Expression<String>? envelopeId,
    Expression<int>? amountMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (movementId != null) 'movement_id': movementId,
      if (lineNo != null) 'line_no': lineNo,
      if (ownerId != null) 'owner_id': ownerId,
      if (walletId != null) 'wallet_id': walletId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetLinesCompanion copyWith({
    Value<String>? movementId,
    Value<int>? lineNo,
    Value<String>? ownerId,
    Value<String>? walletId,
    Value<String?>? envelopeId,
    Value<int>? amountMinor,
    Value<int>? rowid,
  }) {
    return BudgetLinesCompanion(
      movementId: movementId ?? this.movementId,
      lineNo: lineNo ?? this.lineNo,
      ownerId: ownerId ?? this.ownerId,
      walletId: walletId ?? this.walletId,
      envelopeId: envelopeId ?? this.envelopeId,
      amountMinor: amountMinor ?? this.amountMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (movementId.present) {
      map['movement_id'] = Variable<String>(movementId.value);
    }
    if (lineNo.present) {
      map['line_no'] = Variable<int>(lineNo.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetLinesCompanion(')
          ..write('movementId: $movementId, ')
          ..write('lineNo: $lineNo, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AllocationResiduals extends Table
    with TableInfo<AllocationResiduals, AllocationResidualRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AllocationResiduals(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _movementIdMeta = const VerificationMeta(
    'movementId',
  );
  late final GeneratedColumn<String> movementId = GeneratedColumn<String>(
    'movement_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _envelopeIdMeta = const VerificationMeta(
    'envelopeId',
  );
  late final GeneratedColumn<String> envelopeId = GeneratedColumn<String>(
    'envelope_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _residualMeta = const VerificationMeta(
    'residual',
  );
  late final GeneratedColumn<int> residual = GeneratedColumn<int>(
    'residual',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (residual > -10000 AND residual < 10000)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    movementId,
    ownerId,
    envelopeId,
    residual,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'allocation_residuals';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllocationResidualRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('movement_id')) {
      context.handle(
        _movementIdMeta,
        movementId.isAcceptableOrUnknown(data['movement_id']!, _movementIdMeta),
      );
    } else if (isInserting) {
      context.missing(_movementIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('envelope_id')) {
      context.handle(
        _envelopeIdMeta,
        envelopeId.isAcceptableOrUnknown(data['envelope_id']!, _envelopeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_envelopeIdMeta);
    }
    if (data.containsKey('residual')) {
      context.handle(
        _residualMeta,
        residual.isAcceptableOrUnknown(data['residual']!, _residualMeta),
      );
    } else if (isInserting) {
      context.missing(_residualMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {movementId, envelopeId};
  @override
  AllocationResidualRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllocationResidualRow(
      movementId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      envelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}envelope_id'],
      )!,
      residual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}residual'],
      )!,
    );
  }

  @override
  AllocationResiduals createAlias(String alias) {
    return AllocationResiduals(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(movement_id, envelope_id)',
    'FOREIGN KEY(movement_id, owner_id)REFERENCES budget_movements(id, owner_id)',
    'FOREIGN KEY(envelope_id, owner_id)REFERENCES envelopes(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AllocationResidualRow extends DataClass
    implements Insertable<AllocationResidualRow> {
  final String movementId;
  final String ownerId;
  final String envelopeId;
  final int residual;
  const AllocationResidualRow({
    required this.movementId,
    required this.ownerId,
    required this.envelopeId,
    required this.residual,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['movement_id'] = Variable<String>(movementId);
    map['owner_id'] = Variable<String>(ownerId);
    map['envelope_id'] = Variable<String>(envelopeId);
    map['residual'] = Variable<int>(residual);
    return map;
  }

  AllocationResidualsCompanion toCompanion(bool nullToAbsent) {
    return AllocationResidualsCompanion(
      movementId: Value(movementId),
      ownerId: Value(ownerId),
      envelopeId: Value(envelopeId),
      residual: Value(residual),
    );
  }

  factory AllocationResidualRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllocationResidualRow(
      movementId: serializer.fromJson<String>(json['movement_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      envelopeId: serializer.fromJson<String>(json['envelope_id']),
      residual: serializer.fromJson<int>(json['residual']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'movement_id': serializer.toJson<String>(movementId),
      'owner_id': serializer.toJson<String>(ownerId),
      'envelope_id': serializer.toJson<String>(envelopeId),
      'residual': serializer.toJson<int>(residual),
    };
  }

  AllocationResidualRow copyWith({
    String? movementId,
    String? ownerId,
    String? envelopeId,
    int? residual,
  }) => AllocationResidualRow(
    movementId: movementId ?? this.movementId,
    ownerId: ownerId ?? this.ownerId,
    envelopeId: envelopeId ?? this.envelopeId,
    residual: residual ?? this.residual,
  );
  AllocationResidualRow copyWithCompanion(AllocationResidualsCompanion data) {
    return AllocationResidualRow(
      movementId: data.movementId.present
          ? data.movementId.value
          : this.movementId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      envelopeId: data.envelopeId.present
          ? data.envelopeId.value
          : this.envelopeId,
      residual: data.residual.present ? data.residual.value : this.residual,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllocationResidualRow(')
          ..write('movementId: $movementId, ')
          ..write('ownerId: $ownerId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('residual: $residual')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(movementId, ownerId, envelopeId, residual);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllocationResidualRow &&
          other.movementId == this.movementId &&
          other.ownerId == this.ownerId &&
          other.envelopeId == this.envelopeId &&
          other.residual == this.residual);
}

class AllocationResidualsCompanion
    extends UpdateCompanion<AllocationResidualRow> {
  final Value<String> movementId;
  final Value<String> ownerId;
  final Value<String> envelopeId;
  final Value<int> residual;
  final Value<int> rowid;
  const AllocationResidualsCompanion({
    this.movementId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.envelopeId = const Value.absent(),
    this.residual = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllocationResidualsCompanion.insert({
    required String movementId,
    required String ownerId,
    required String envelopeId,
    required int residual,
    this.rowid = const Value.absent(),
  }) : movementId = Value(movementId),
       ownerId = Value(ownerId),
       envelopeId = Value(envelopeId),
       residual = Value(residual);
  static Insertable<AllocationResidualRow> custom({
    Expression<String>? movementId,
    Expression<String>? ownerId,
    Expression<String>? envelopeId,
    Expression<int>? residual,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (movementId != null) 'movement_id': movementId,
      if (ownerId != null) 'owner_id': ownerId,
      if (envelopeId != null) 'envelope_id': envelopeId,
      if (residual != null) 'residual': residual,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllocationResidualsCompanion copyWith({
    Value<String>? movementId,
    Value<String>? ownerId,
    Value<String>? envelopeId,
    Value<int>? residual,
    Value<int>? rowid,
  }) {
    return AllocationResidualsCompanion(
      movementId: movementId ?? this.movementId,
      ownerId: ownerId ?? this.ownerId,
      envelopeId: envelopeId ?? this.envelopeId,
      residual: residual ?? this.residual,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (movementId.present) {
      map['movement_id'] = Variable<String>(movementId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (envelopeId.present) {
      map['envelope_id'] = Variable<String>(envelopeId.value);
    }
    if (residual.present) {
      map['residual'] = Variable<int>(residual.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllocationResidualsCompanion(')
          ..write('movementId: $movementId, ')
          ..write('ownerId: $ownerId, ')
          ..write('envelopeId: $envelopeId, ')
          ..write('residual: $residual, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AppSettings extends Table with TableInfo<AppSettings, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AppSettings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL PRIMARY KEY CHECK (name IN (\'lock_timeout_seconds\'))',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(value) BETWEEN 1 AND 64)',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [name, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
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
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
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
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  AppSettings createAlias(String alias) {
    return AppSettings(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String name;
  final String value;
  final int updatedAt;
  const AppSettingRow({
    required this.name,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      name: Value(name),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  AppSettingRow copyWith({String? name, String? value, int? updatedAt}) =>
      AppSettingRow(
        name: name ?? this.name,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.name == this.name &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String name,
    required String value,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingRow> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class RecoveryKeys extends Table with TableInfo<RecoveryKeys, RecoveryKeyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  RecoveryKeys(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _keyMaterialMeta = const VerificationMeta(
    'keyMaterial',
  );
  late final GeneratedColumn<Uint8List> keyMaterial =
      GeneratedColumn<Uint8List>(
        'key_material',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (length(key_material) = 32)',
      );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(fingerprint) = 16)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _confirmedAtMeta = const VerificationMeta(
    'confirmedAt',
  );
  late final GeneratedColumn<int> confirmedAt = GeneratedColumn<int>(
    'confirmed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _retiredAtMeta = const VerificationMeta(
    'retiredAt',
  );
  late final GeneratedColumn<int> retiredAt = GeneratedColumn<int>(
    'retired_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    keyMaterial,
    fingerprint,
    createdAt,
    confirmedAt,
    retiredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recovery_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecoveryKeyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('key_material')) {
      context.handle(
        _keyMaterialMeta,
        keyMaterial.isAcceptableOrUnknown(
          data['key_material']!,
          _keyMaterialMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_keyMaterialMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('confirmed_at')) {
      context.handle(
        _confirmedAtMeta,
        confirmedAt.isAcceptableOrUnknown(
          data['confirmed_at']!,
          _confirmedAtMeta,
        ),
      );
    }
    if (data.containsKey('retired_at')) {
      context.handle(
        _retiredAtMeta,
        retiredAt.isAcceptableOrUnknown(data['retired_at']!, _retiredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecoveryKeyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecoveryKeyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      keyMaterial: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}key_material'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      confirmedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confirmed_at'],
      ),
      retiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retired_at'],
      ),
    );
  }

  @override
  RecoveryKeys createAlias(String alias) {
    return RecoveryKeys(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class RecoveryKeyRow extends DataClass implements Insertable<RecoveryKeyRow> {
  final String id;
  final Uint8List keyMaterial;
  final String fingerprint;
  final int createdAt;
  final int? confirmedAt;
  final int? retiredAt;
  const RecoveryKeyRow({
    required this.id,
    required this.keyMaterial,
    required this.fingerprint,
    required this.createdAt,
    this.confirmedAt,
    this.retiredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['key_material'] = Variable<Uint8List>(keyMaterial);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || confirmedAt != null) {
      map['confirmed_at'] = Variable<int>(confirmedAt);
    }
    if (!nullToAbsent || retiredAt != null) {
      map['retired_at'] = Variable<int>(retiredAt);
    }
    return map;
  }

  RecoveryKeysCompanion toCompanion(bool nullToAbsent) {
    return RecoveryKeysCompanion(
      id: Value(id),
      keyMaterial: Value(keyMaterial),
      fingerprint: Value(fingerprint),
      createdAt: Value(createdAt),
      confirmedAt: confirmedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(confirmedAt),
      retiredAt: retiredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(retiredAt),
    );
  }

  factory RecoveryKeyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecoveryKeyRow(
      id: serializer.fromJson<String>(json['id']),
      keyMaterial: serializer.fromJson<Uint8List>(json['key_material']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      confirmedAt: serializer.fromJson<int?>(json['confirmed_at']),
      retiredAt: serializer.fromJson<int?>(json['retired_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'key_material': serializer.toJson<Uint8List>(keyMaterial),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'created_at': serializer.toJson<int>(createdAt),
      'confirmed_at': serializer.toJson<int?>(confirmedAt),
      'retired_at': serializer.toJson<int?>(retiredAt),
    };
  }

  RecoveryKeyRow copyWith({
    String? id,
    Uint8List? keyMaterial,
    String? fingerprint,
    int? createdAt,
    Value<int?> confirmedAt = const Value.absent(),
    Value<int?> retiredAt = const Value.absent(),
  }) => RecoveryKeyRow(
    id: id ?? this.id,
    keyMaterial: keyMaterial ?? this.keyMaterial,
    fingerprint: fingerprint ?? this.fingerprint,
    createdAt: createdAt ?? this.createdAt,
    confirmedAt: confirmedAt.present ? confirmedAt.value : this.confirmedAt,
    retiredAt: retiredAt.present ? retiredAt.value : this.retiredAt,
  );
  RecoveryKeyRow copyWithCompanion(RecoveryKeysCompanion data) {
    return RecoveryKeyRow(
      id: data.id.present ? data.id.value : this.id,
      keyMaterial: data.keyMaterial.present
          ? data.keyMaterial.value
          : this.keyMaterial,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      confirmedAt: data.confirmedAt.present
          ? data.confirmedAt.value
          : this.confirmedAt,
      retiredAt: data.retiredAt.present ? data.retiredAt.value : this.retiredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecoveryKeyRow(')
          ..write('id: $id, ')
          ..write('keyMaterial: $keyMaterial, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('createdAt: $createdAt, ')
          ..write('confirmedAt: $confirmedAt, ')
          ..write('retiredAt: $retiredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(keyMaterial),
    fingerprint,
    createdAt,
    confirmedAt,
    retiredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecoveryKeyRow &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.keyMaterial, this.keyMaterial) &&
          other.fingerprint == this.fingerprint &&
          other.createdAt == this.createdAt &&
          other.confirmedAt == this.confirmedAt &&
          other.retiredAt == this.retiredAt);
}

class RecoveryKeysCompanion extends UpdateCompanion<RecoveryKeyRow> {
  final Value<String> id;
  final Value<Uint8List> keyMaterial;
  final Value<String> fingerprint;
  final Value<int> createdAt;
  final Value<int?> confirmedAt;
  final Value<int?> retiredAt;
  final Value<int> rowid;
  const RecoveryKeysCompanion({
    this.id = const Value.absent(),
    this.keyMaterial = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.confirmedAt = const Value.absent(),
    this.retiredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecoveryKeysCompanion.insert({
    required String id,
    required Uint8List keyMaterial,
    required String fingerprint,
    required int createdAt,
    this.confirmedAt = const Value.absent(),
    this.retiredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       keyMaterial = Value(keyMaterial),
       fingerprint = Value(fingerprint),
       createdAt = Value(createdAt);
  static Insertable<RecoveryKeyRow> custom({
    Expression<String>? id,
    Expression<Uint8List>? keyMaterial,
    Expression<String>? fingerprint,
    Expression<int>? createdAt,
    Expression<int>? confirmedAt,
    Expression<int>? retiredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (keyMaterial != null) 'key_material': keyMaterial,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (createdAt != null) 'created_at': createdAt,
      if (confirmedAt != null) 'confirmed_at': confirmedAt,
      if (retiredAt != null) 'retired_at': retiredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecoveryKeysCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? keyMaterial,
    Value<String>? fingerprint,
    Value<int>? createdAt,
    Value<int?>? confirmedAt,
    Value<int?>? retiredAt,
    Value<int>? rowid,
  }) {
    return RecoveryKeysCompanion(
      id: id ?? this.id,
      keyMaterial: keyMaterial ?? this.keyMaterial,
      fingerprint: fingerprint ?? this.fingerprint,
      createdAt: createdAt ?? this.createdAt,
      confirmedAt: confirmedAt ?? this.confirmedAt,
      retiredAt: retiredAt ?? this.retiredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (keyMaterial.present) {
      map['key_material'] = Variable<Uint8List>(keyMaterial.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (confirmedAt.present) {
      map['confirmed_at'] = Variable<int>(confirmedAt.value);
    }
    if (retiredAt.present) {
      map['retired_at'] = Variable<int>(retiredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecoveryKeysCompanion(')
          ..write('id: $id, ')
          ..write('keyMaterial: $keyMaterial, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('createdAt: $createdAt, ')
          ..write('confirmedAt: $confirmedAt, ')
          ..write('retiredAt: $retiredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TransactionCivilDates extends Table
    with TableInfo<TransactionCivilDates, TransactionCivilDateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TransactionCivilDates(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _occurredOnMeta = const VerificationMeta(
    'occurredOn',
  );
  late final GeneratedColumn<String> occurredOn = GeneratedColumn<String>(
    'occurred_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (occurred_on GLOB \'[0-9][0-9][0-9][0-9]-[0-1][0-9]-[0-3][0-9]\')',
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(time_zone) BETWEEN 1 AND 64)',
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (source IN (\'ENTRY\', \'MIGRATION\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    transactionId,
    ownerId,
    occurredOn,
    timeZone,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_civil_dates';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionCivilDateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('occurred_on')) {
      context.handle(
        _occurredOnMeta,
        occurredOn.isAcceptableOrUnknown(data['occurred_on']!, _occurredOnMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredOnMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  TransactionCivilDateRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionCivilDateRow(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      occurredOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_on'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  TransactionCivilDates createAlias(String alias) {
    return TransactionCivilDates(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TransactionCivilDateRow extends DataClass
    implements Insertable<TransactionCivilDateRow> {
  final String transactionId;
  final String ownerId;
  final String occurredOn;
  final String timeZone;
  final String source;
  const TransactionCivilDateRow({
    required this.transactionId,
    required this.ownerId,
    required this.occurredOn,
    required this.timeZone,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<String>(transactionId);
    map['owner_id'] = Variable<String>(ownerId);
    map['occurred_on'] = Variable<String>(occurredOn);
    map['time_zone'] = Variable<String>(timeZone);
    map['source'] = Variable<String>(source);
    return map;
  }

  TransactionCivilDatesCompanion toCompanion(bool nullToAbsent) {
    return TransactionCivilDatesCompanion(
      transactionId: Value(transactionId),
      ownerId: Value(ownerId),
      occurredOn: Value(occurredOn),
      timeZone: Value(timeZone),
      source: Value(source),
    );
  }

  factory TransactionCivilDateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionCivilDateRow(
      transactionId: serializer.fromJson<String>(json['transaction_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      occurredOn: serializer.fromJson<String>(json['occurred_on']),
      timeZone: serializer.fromJson<String>(json['time_zone']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transaction_id': serializer.toJson<String>(transactionId),
      'owner_id': serializer.toJson<String>(ownerId),
      'occurred_on': serializer.toJson<String>(occurredOn),
      'time_zone': serializer.toJson<String>(timeZone),
      'source': serializer.toJson<String>(source),
    };
  }

  TransactionCivilDateRow copyWith({
    String? transactionId,
    String? ownerId,
    String? occurredOn,
    String? timeZone,
    String? source,
  }) => TransactionCivilDateRow(
    transactionId: transactionId ?? this.transactionId,
    ownerId: ownerId ?? this.ownerId,
    occurredOn: occurredOn ?? this.occurredOn,
    timeZone: timeZone ?? this.timeZone,
    source: source ?? this.source,
  );
  TransactionCivilDateRow copyWithCompanion(
    TransactionCivilDatesCompanion data,
  ) {
    return TransactionCivilDateRow(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      occurredOn: data.occurredOn.present
          ? data.occurredOn.value
          : this.occurredOn,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionCivilDateRow(')
          ..write('transactionId: $transactionId, ')
          ..write('ownerId: $ownerId, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('timeZone: $timeZone, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(transactionId, ownerId, occurredOn, timeZone, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionCivilDateRow &&
          other.transactionId == this.transactionId &&
          other.ownerId == this.ownerId &&
          other.occurredOn == this.occurredOn &&
          other.timeZone == this.timeZone &&
          other.source == this.source);
}

class TransactionCivilDatesCompanion
    extends UpdateCompanion<TransactionCivilDateRow> {
  final Value<String> transactionId;
  final Value<String> ownerId;
  final Value<String> occurredOn;
  final Value<String> timeZone;
  final Value<String> source;
  final Value<int> rowid;
  const TransactionCivilDatesCompanion({
    this.transactionId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.occurredOn = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionCivilDatesCompanion.insert({
    required String transactionId,
    required String ownerId,
    required String occurredOn,
    required String timeZone,
    required String source,
    this.rowid = const Value.absent(),
  }) : transactionId = Value(transactionId),
       ownerId = Value(ownerId),
       occurredOn = Value(occurredOn),
       timeZone = Value(timeZone),
       source = Value(source);
  static Insertable<TransactionCivilDateRow> custom({
    Expression<String>? transactionId,
    Expression<String>? ownerId,
    Expression<String>? occurredOn,
    Expression<String>? timeZone,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (ownerId != null) 'owner_id': ownerId,
      if (occurredOn != null) 'occurred_on': occurredOn,
      if (timeZone != null) 'time_zone': timeZone,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionCivilDatesCompanion copyWith({
    Value<String>? transactionId,
    Value<String>? ownerId,
    Value<String>? occurredOn,
    Value<String>? timeZone,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return TransactionCivilDatesCompanion(
      transactionId: transactionId ?? this.transactionId,
      ownerId: ownerId ?? this.ownerId,
      occurredOn: occurredOn ?? this.occurredOn,
      timeZone: timeZone ?? this.timeZone,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (occurredOn.present) {
      map['occurred_on'] = Variable<String>(occurredOn.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionCivilDatesCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('ownerId: $ownerId, ')
          ..write('occurredOn: $occurredOn, ')
          ..write('timeZone: $timeZone, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TransactionDetails extends Table
    with TableInfo<TransactionDetails, TransactionDetailRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TransactionDetails(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _categoryKindMeta = const VerificationMeta(
    'categoryKind',
  );
  late final GeneratedColumn<String> categoryKind = GeneratedColumn<String>(
    'category_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (note IS NULL OR length(note) <= 280)',
  );
  static const VerificationMeta _noteSearchMeta = const VerificationMeta(
    'noteSearch',
  );
  late final GeneratedColumn<String> noteSearch = GeneratedColumn<String>(
    'note_search',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _refundOfMeta = const VerificationMeta(
    'refundOf',
  );
  late final GeneratedColumn<String> refundOf = GeneratedColumn<String>(
    'refund_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _correctsMeta = const VerificationMeta(
    'corrects',
  );
  late final GeneratedColumn<String> corrects = GeneratedColumn<String>(
    'corrects',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'UNIQUE',
  );
  @override
  List<GeneratedColumn> get $columns => [
    transactionId,
    ownerId,
    categoryId,
    categoryKind,
    note,
    noteSearch,
    refundOf,
    corrects,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_details';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionDetailRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('category_kind')) {
      context.handle(
        _categoryKindMeta,
        categoryKind.isAcceptableOrUnknown(
          data['category_kind']!,
          _categoryKindMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('note_search')) {
      context.handle(
        _noteSearchMeta,
        noteSearch.isAcceptableOrUnknown(data['note_search']!, _noteSearchMeta),
      );
    }
    if (data.containsKey('refund_of')) {
      context.handle(
        _refundOfMeta,
        refundOf.isAcceptableOrUnknown(data['refund_of']!, _refundOfMeta),
      );
    }
    if (data.containsKey('corrects')) {
      context.handle(
        _correctsMeta,
        corrects.isAcceptableOrUnknown(data['corrects']!, _correctsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {transactionId};
  @override
  TransactionDetailRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionDetailRow(
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      categoryKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_kind'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      noteSearch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_search'],
      ),
      refundOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refund_of'],
      ),
      corrects: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corrects'],
      ),
    );
  }

  @override
  TransactionDetails createAlias(String alias) {
    return TransactionDetails(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK((category_id IS NULL)=(category_kind IS NULL))',
    'CHECK((note IS NULL)=(note_search IS NULL))',
    'FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)',
    'FOREIGN KEY(category_id, owner_id, category_kind)REFERENCES categories(id, owner_id, kind)',
    'FOREIGN KEY(refund_of, owner_id)REFERENCES transactions(id, owner_id)',
    'FOREIGN KEY(corrects, owner_id)REFERENCES transactions(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TransactionDetailRow extends DataClass
    implements Insertable<TransactionDetailRow> {
  final String transactionId;
  final String ownerId;
  final String? categoryId;
  final String? categoryKind;
  final String? note;
  final String? noteSearch;

  /// Remboursement : dépense remboursée (partiellement ou totalement).
  final String? refundOf;

  /// Correction : transaction remplacée par celle-ci.
  final String? corrects;
  const TransactionDetailRow({
    required this.transactionId,
    required this.ownerId,
    this.categoryId,
    this.categoryKind,
    this.note,
    this.noteSearch,
    this.refundOf,
    this.corrects,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['transaction_id'] = Variable<String>(transactionId);
    map['owner_id'] = Variable<String>(ownerId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || categoryKind != null) {
      map['category_kind'] = Variable<String>(categoryKind);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || noteSearch != null) {
      map['note_search'] = Variable<String>(noteSearch);
    }
    if (!nullToAbsent || refundOf != null) {
      map['refund_of'] = Variable<String>(refundOf);
    }
    if (!nullToAbsent || corrects != null) {
      map['corrects'] = Variable<String>(corrects);
    }
    return map;
  }

  TransactionDetailsCompanion toCompanion(bool nullToAbsent) {
    return TransactionDetailsCompanion(
      transactionId: Value(transactionId),
      ownerId: Value(ownerId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      categoryKind: categoryKind == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryKind),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      noteSearch: noteSearch == null && nullToAbsent
          ? const Value.absent()
          : Value(noteSearch),
      refundOf: refundOf == null && nullToAbsent
          ? const Value.absent()
          : Value(refundOf),
      corrects: corrects == null && nullToAbsent
          ? const Value.absent()
          : Value(corrects),
    );
  }

  factory TransactionDetailRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionDetailRow(
      transactionId: serializer.fromJson<String>(json['transaction_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      categoryId: serializer.fromJson<String?>(json['category_id']),
      categoryKind: serializer.fromJson<String?>(json['category_kind']),
      note: serializer.fromJson<String?>(json['note']),
      noteSearch: serializer.fromJson<String?>(json['note_search']),
      refundOf: serializer.fromJson<String?>(json['refund_of']),
      corrects: serializer.fromJson<String?>(json['corrects']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'transaction_id': serializer.toJson<String>(transactionId),
      'owner_id': serializer.toJson<String>(ownerId),
      'category_id': serializer.toJson<String?>(categoryId),
      'category_kind': serializer.toJson<String?>(categoryKind),
      'note': serializer.toJson<String?>(note),
      'note_search': serializer.toJson<String?>(noteSearch),
      'refund_of': serializer.toJson<String?>(refundOf),
      'corrects': serializer.toJson<String?>(corrects),
    };
  }

  TransactionDetailRow copyWith({
    String? transactionId,
    String? ownerId,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> categoryKind = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> noteSearch = const Value.absent(),
    Value<String?> refundOf = const Value.absent(),
    Value<String?> corrects = const Value.absent(),
  }) => TransactionDetailRow(
    transactionId: transactionId ?? this.transactionId,
    ownerId: ownerId ?? this.ownerId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    categoryKind: categoryKind.present ? categoryKind.value : this.categoryKind,
    note: note.present ? note.value : this.note,
    noteSearch: noteSearch.present ? noteSearch.value : this.noteSearch,
    refundOf: refundOf.present ? refundOf.value : this.refundOf,
    corrects: corrects.present ? corrects.value : this.corrects,
  );
  TransactionDetailRow copyWithCompanion(TransactionDetailsCompanion data) {
    return TransactionDetailRow(
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryKind: data.categoryKind.present
          ? data.categoryKind.value
          : this.categoryKind,
      note: data.note.present ? data.note.value : this.note,
      noteSearch: data.noteSearch.present
          ? data.noteSearch.value
          : this.noteSearch,
      refundOf: data.refundOf.present ? data.refundOf.value : this.refundOf,
      corrects: data.corrects.present ? data.corrects.value : this.corrects,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionDetailRow(')
          ..write('transactionId: $transactionId, ')
          ..write('ownerId: $ownerId, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryKind: $categoryKind, ')
          ..write('note: $note, ')
          ..write('noteSearch: $noteSearch, ')
          ..write('refundOf: $refundOf, ')
          ..write('corrects: $corrects')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    transactionId,
    ownerId,
    categoryId,
    categoryKind,
    note,
    noteSearch,
    refundOf,
    corrects,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionDetailRow &&
          other.transactionId == this.transactionId &&
          other.ownerId == this.ownerId &&
          other.categoryId == this.categoryId &&
          other.categoryKind == this.categoryKind &&
          other.note == this.note &&
          other.noteSearch == this.noteSearch &&
          other.refundOf == this.refundOf &&
          other.corrects == this.corrects);
}

class TransactionDetailsCompanion
    extends UpdateCompanion<TransactionDetailRow> {
  final Value<String> transactionId;
  final Value<String> ownerId;
  final Value<String?> categoryId;
  final Value<String?> categoryKind;
  final Value<String?> note;
  final Value<String?> noteSearch;
  final Value<String?> refundOf;
  final Value<String?> corrects;
  final Value<int> rowid;
  const TransactionDetailsCompanion({
    this.transactionId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryKind = const Value.absent(),
    this.note = const Value.absent(),
    this.noteSearch = const Value.absent(),
    this.refundOf = const Value.absent(),
    this.corrects = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionDetailsCompanion.insert({
    required String transactionId,
    required String ownerId,
    this.categoryId = const Value.absent(),
    this.categoryKind = const Value.absent(),
    this.note = const Value.absent(),
    this.noteSearch = const Value.absent(),
    this.refundOf = const Value.absent(),
    this.corrects = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : transactionId = Value(transactionId),
       ownerId = Value(ownerId);
  static Insertable<TransactionDetailRow> custom({
    Expression<String>? transactionId,
    Expression<String>? ownerId,
    Expression<String>? categoryId,
    Expression<String>? categoryKind,
    Expression<String>? note,
    Expression<String>? noteSearch,
    Expression<String>? refundOf,
    Expression<String>? corrects,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (transactionId != null) 'transaction_id': transactionId,
      if (ownerId != null) 'owner_id': ownerId,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryKind != null) 'category_kind': categoryKind,
      if (note != null) 'note': note,
      if (noteSearch != null) 'note_search': noteSearch,
      if (refundOf != null) 'refund_of': refundOf,
      if (corrects != null) 'corrects': corrects,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionDetailsCompanion copyWith({
    Value<String>? transactionId,
    Value<String>? ownerId,
    Value<String?>? categoryId,
    Value<String?>? categoryKind,
    Value<String?>? note,
    Value<String?>? noteSearch,
    Value<String?>? refundOf,
    Value<String?>? corrects,
    Value<int>? rowid,
  }) {
    return TransactionDetailsCompanion(
      transactionId: transactionId ?? this.transactionId,
      ownerId: ownerId ?? this.ownerId,
      categoryId: categoryId ?? this.categoryId,
      categoryKind: categoryKind ?? this.categoryKind,
      note: note ?? this.note,
      noteSearch: noteSearch ?? this.noteSearch,
      refundOf: refundOf ?? this.refundOf,
      corrects: corrects ?? this.corrects,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (categoryKind.present) {
      map['category_kind'] = Variable<String>(categoryKind.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (noteSearch.present) {
      map['note_search'] = Variable<String>(noteSearch.value);
    }
    if (refundOf.present) {
      map['refund_of'] = Variable<String>(refundOf.value);
    }
    if (corrects.present) {
      map['corrects'] = Variable<String>(corrects.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionDetailsCompanion(')
          ..write('transactionId: $transactionId, ')
          ..write('ownerId: $ownerId, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryKind: $categoryKind, ')
          ..write('note: $note, ')
          ..write('noteSearch: $noteSearch, ')
          ..write('refundOf: $refundOf, ')
          ..write('corrects: $corrects, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TransactionMetadataChanges extends Table
    with TableInfo<TransactionMetadataChanges, TransactionMetadataChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TransactionMetadataChanges(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _fieldMeta = const VerificationMeta('field');
  late final GeneratedColumn<String> field = GeneratedColumn<String>(
    'field',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (field IN (\'CATEGORY\', \'NOTE\'))',
  );
  static const VerificationMeta _oldValueMeta = const VerificationMeta(
    'oldValue',
  );
  late final GeneratedColumn<String> oldValue = GeneratedColumn<String>(
    'old_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _newValueMeta = const VerificationMeta(
    'newValue',
  );
  late final GeneratedColumn<String> newValue = GeneratedColumn<String>(
    'new_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  late final GeneratedColumn<int> changedAt = GeneratedColumn<int>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    transactionId,
    field,
    oldValue,
    newValue,
    changedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_metadata_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionMetadataChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('field')) {
      context.handle(
        _fieldMeta,
        field.isAcceptableOrUnknown(data['field']!, _fieldMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldMeta);
    }
    if (data.containsKey('old_value')) {
      context.handle(
        _oldValueMeta,
        oldValue.isAcceptableOrUnknown(data['old_value']!, _oldValueMeta),
      );
    }
    if (data.containsKey('new_value')) {
      context.handle(
        _newValueMeta,
        newValue.isAcceptableOrUnknown(data['new_value']!, _newValueMeta),
      );
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_changedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionMetadataChangeRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionMetadataChangeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      field: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field'],
      )!,
      oldValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_value'],
      ),
      newValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_value'],
      ),
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}changed_at'],
      )!,
    );
  }

  @override
  TransactionMetadataChanges createAlias(String alias) {
    return TransactionMetadataChanges(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TransactionMetadataChangeRow extends DataClass
    implements Insertable<TransactionMetadataChangeRow> {
  final int id;
  final String ownerId;
  final String transactionId;
  final String field;
  final String? oldValue;
  final String? newValue;
  final int changedAt;
  const TransactionMetadataChangeRow({
    required this.id,
    required this.ownerId,
    required this.transactionId,
    required this.field,
    this.oldValue,
    this.newValue,
    required this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['transaction_id'] = Variable<String>(transactionId);
    map['field'] = Variable<String>(field);
    if (!nullToAbsent || oldValue != null) {
      map['old_value'] = Variable<String>(oldValue);
    }
    if (!nullToAbsent || newValue != null) {
      map['new_value'] = Variable<String>(newValue);
    }
    map['changed_at'] = Variable<int>(changedAt);
    return map;
  }

  TransactionMetadataChangesCompanion toCompanion(bool nullToAbsent) {
    return TransactionMetadataChangesCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      transactionId: Value(transactionId),
      field: Value(field),
      oldValue: oldValue == null && nullToAbsent
          ? const Value.absent()
          : Value(oldValue),
      newValue: newValue == null && nullToAbsent
          ? const Value.absent()
          : Value(newValue),
      changedAt: Value(changedAt),
    );
  }

  factory TransactionMetadataChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionMetadataChangeRow(
      id: serializer.fromJson<int>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      transactionId: serializer.fromJson<String>(json['transaction_id']),
      field: serializer.fromJson<String>(json['field']),
      oldValue: serializer.fromJson<String?>(json['old_value']),
      newValue: serializer.fromJson<String?>(json['new_value']),
      changedAt: serializer.fromJson<int>(json['changed_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'transaction_id': serializer.toJson<String>(transactionId),
      'field': serializer.toJson<String>(field),
      'old_value': serializer.toJson<String?>(oldValue),
      'new_value': serializer.toJson<String?>(newValue),
      'changed_at': serializer.toJson<int>(changedAt),
    };
  }

  TransactionMetadataChangeRow copyWith({
    int? id,
    String? ownerId,
    String? transactionId,
    String? field,
    Value<String?> oldValue = const Value.absent(),
    Value<String?> newValue = const Value.absent(),
    int? changedAt,
  }) => TransactionMetadataChangeRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    transactionId: transactionId ?? this.transactionId,
    field: field ?? this.field,
    oldValue: oldValue.present ? oldValue.value : this.oldValue,
    newValue: newValue.present ? newValue.value : this.newValue,
    changedAt: changedAt ?? this.changedAt,
  );
  TransactionMetadataChangeRow copyWithCompanion(
    TransactionMetadataChangesCompanion data,
  ) {
    return TransactionMetadataChangeRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      field: data.field.present ? data.field.value : this.field,
      oldValue: data.oldValue.present ? data.oldValue.value : this.oldValue,
      newValue: data.newValue.present ? data.newValue.value : this.newValue,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionMetadataChangeRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('transactionId: $transactionId, ')
          ..write('field: $field, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    transactionId,
    field,
    oldValue,
    newValue,
    changedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionMetadataChangeRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.transactionId == this.transactionId &&
          other.field == this.field &&
          other.oldValue == this.oldValue &&
          other.newValue == this.newValue &&
          other.changedAt == this.changedAt);
}

class TransactionMetadataChangesCompanion
    extends UpdateCompanion<TransactionMetadataChangeRow> {
  final Value<int> id;
  final Value<String> ownerId;
  final Value<String> transactionId;
  final Value<String> field;
  final Value<String?> oldValue;
  final Value<String?> newValue;
  final Value<int> changedAt;
  const TransactionMetadataChangesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.field = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.changedAt = const Value.absent(),
  });
  TransactionMetadataChangesCompanion.insert({
    this.id = const Value.absent(),
    required String ownerId,
    required String transactionId,
    required String field,
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    required int changedAt,
  }) : ownerId = Value(ownerId),
       transactionId = Value(transactionId),
       field = Value(field),
       changedAt = Value(changedAt);
  static Insertable<TransactionMetadataChangeRow> custom({
    Expression<int>? id,
    Expression<String>? ownerId,
    Expression<String>? transactionId,
    Expression<String>? field,
    Expression<String>? oldValue,
    Expression<String>? newValue,
    Expression<int>? changedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (field != null) 'field': field,
      if (oldValue != null) 'old_value': oldValue,
      if (newValue != null) 'new_value': newValue,
      if (changedAt != null) 'changed_at': changedAt,
    });
  }

  TransactionMetadataChangesCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerId,
    Value<String>? transactionId,
    Value<String>? field,
    Value<String?>? oldValue,
    Value<String?>? newValue,
    Value<int>? changedAt,
  }) {
    return TransactionMetadataChangesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      transactionId: transactionId ?? this.transactionId,
      field: field ?? this.field,
      oldValue: oldValue ?? this.oldValue,
      newValue: newValue ?? this.newValue,
      changedAt: changedAt ?? this.changedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (field.present) {
      map['field'] = Variable<String>(field.value);
    }
    if (oldValue.present) {
      map['old_value'] = Variable<String>(oldValue.value);
    }
    if (newValue.present) {
      map['new_value'] = Variable<String>(newValue.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<int>(changedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionMetadataChangesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('transactionId: $transactionId, ')
          ..write('field: $field, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }
}

class JournalEntries extends Table
    with TableInfo<JournalEntries, JournalEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  JournalEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(currency) = 3 AND currency GLOB \'[A-Z][A-Z][A-Z]\')',
  );
  @override
  List<GeneratedColumn> get $columns => [id, transactionId, ownerId, currency];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {id, ownerId, currency},
  ];
  @override
  JournalEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transaction_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
    );
  }

  @override
  JournalEntries createAlias(String alias) {
    return JournalEntries(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(id, owner_id, currency)',
    'FOREIGN KEY(transaction_id, owner_id)REFERENCES transactions(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class JournalEntryRow extends DataClass implements Insertable<JournalEntryRow> {
  final String id;

  /// Cardinalité : une transaction porte 0 ou 1 écriture.
  final String transactionId;
  final String ownerId;
  final String currency;
  const JournalEntryRow({
    required this.id,
    required this.transactionId,
    required this.ownerId,
    required this.currency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['transaction_id'] = Variable<String>(transactionId);
    map['owner_id'] = Variable<String>(ownerId);
    map['currency'] = Variable<String>(currency);
    return map;
  }

  JournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return JournalEntriesCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      ownerId: Value(ownerId),
      currency: Value(currency),
    );
  }

  factory JournalEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalEntryRow(
      id: serializer.fromJson<String>(json['id']),
      transactionId: serializer.fromJson<String>(json['transaction_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      currency: serializer.fromJson<String>(json['currency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'transaction_id': serializer.toJson<String>(transactionId),
      'owner_id': serializer.toJson<String>(ownerId),
      'currency': serializer.toJson<String>(currency),
    };
  }

  JournalEntryRow copyWith({
    String? id,
    String? transactionId,
    String? ownerId,
    String? currency,
  }) => JournalEntryRow(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    ownerId: ownerId ?? this.ownerId,
    currency: currency ?? this.currency,
  );
  JournalEntryRow copyWithCompanion(JournalEntriesCompanion data) {
    return JournalEntryRow(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      currency: data.currency.present ? data.currency.value : this.currency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntryRow(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('ownerId: $ownerId, ')
          ..write('currency: $currency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, transactionId, ownerId, currency);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalEntryRow &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.ownerId == this.ownerId &&
          other.currency == this.currency);
}

class JournalEntriesCompanion extends UpdateCompanion<JournalEntryRow> {
  final Value<String> id;
  final Value<String> transactionId;
  final Value<String> ownerId;
  final Value<String> currency;
  final Value<int> rowid;
  const JournalEntriesCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalEntriesCompanion.insert({
    required String id,
    required String transactionId,
    required String ownerId,
    required String currency,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       transactionId = Value(transactionId),
       ownerId = Value(ownerId),
       currency = Value(currency);
  static Insertable<JournalEntryRow> custom({
    Expression<String>? id,
    Expression<String>? transactionId,
    Expression<String>? ownerId,
    Expression<String>? currency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (ownerId != null) 'owner_id': ownerId,
      if (currency != null) 'currency': currency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? transactionId,
    Value<String>? ownerId,
    Value<String>? currency,
    Value<int>? rowid,
  }) {
    return JournalEntriesCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      ownerId: ownerId ?? this.ownerId,
      currency: currency ?? this.currency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('ownerId: $ownerId, ')
          ..write('currency: $currency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Postings extends Table with TableInfo<Postings, PostingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Postings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineNoMeta = const VerificationMeta('lineNo');
  late final GeneratedColumn<int> lineNo = GeneratedColumn<int>(
    'line_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (line_no BETWEEN 1 AND 100)',
  );
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
    'side',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (side IN (\'DEBIT\', \'CREDIT\'))',
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (amount_minor > 0 AND amount_minor <= 1000000000000000)',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    entryId,
    ownerId,
    currency,
    accountId,
    lineNo,
    side,
    amountMinor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'postings';
  @override
  VerificationContext validateIntegrity(
    Insertable<PostingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('line_no')) {
      context.handle(
        _lineNoMeta,
        lineNo.isAcceptableOrUnknown(data['line_no']!, _lineNoMeta),
      );
    } else if (isInserting) {
      context.missing(_lineNoMeta);
    }
    if (data.containsKey('side')) {
      context.handle(
        _sideMeta,
        side.isAcceptableOrUnknown(data['side']!, _sideMeta),
      );
    } else if (isInserting) {
      context.missing(_sideMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {entryId, lineNo},
  ];
  @override
  PostingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PostingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      lineNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line_no'],
      )!,
      side: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}side'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
    );
  }

  @override
  Postings createAlias(String alias) {
    return Postings(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'UNIQUE(entry_id, line_no)',
    'FOREIGN KEY(entry_id, owner_id, currency)REFERENCES journal_entries(id, owner_id, currency)',
    'FOREIGN KEY(account_id, owner_id, currency)REFERENCES accounts(id, owner_id, currency)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PostingRow extends DataClass implements Insertable<PostingRow> {
  final String id;
  final String entryId;
  final String ownerId;
  final String currency;
  final String accountId;

  /// 1 à 100 lignes par écriture : borne aussi les sommes de contrôle.
  final int lineNo;
  final String side;
  final int amountMinor;
  const PostingRow({
    required this.id,
    required this.entryId,
    required this.ownerId,
    required this.currency,
    required this.accountId,
    required this.lineNo,
    required this.side,
    required this.amountMinor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['entry_id'] = Variable<String>(entryId);
    map['owner_id'] = Variable<String>(ownerId);
    map['currency'] = Variable<String>(currency);
    map['account_id'] = Variable<String>(accountId);
    map['line_no'] = Variable<int>(lineNo);
    map['side'] = Variable<String>(side);
    map['amount_minor'] = Variable<int>(amountMinor);
    return map;
  }

  PostingsCompanion toCompanion(bool nullToAbsent) {
    return PostingsCompanion(
      id: Value(id),
      entryId: Value(entryId),
      ownerId: Value(ownerId),
      currency: Value(currency),
      accountId: Value(accountId),
      lineNo: Value(lineNo),
      side: Value(side),
      amountMinor: Value(amountMinor),
    );
  }

  factory PostingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PostingRow(
      id: serializer.fromJson<String>(json['id']),
      entryId: serializer.fromJson<String>(json['entry_id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      currency: serializer.fromJson<String>(json['currency']),
      accountId: serializer.fromJson<String>(json['account_id']),
      lineNo: serializer.fromJson<int>(json['line_no']),
      side: serializer.fromJson<String>(json['side']),
      amountMinor: serializer.fromJson<int>(json['amount_minor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'entry_id': serializer.toJson<String>(entryId),
      'owner_id': serializer.toJson<String>(ownerId),
      'currency': serializer.toJson<String>(currency),
      'account_id': serializer.toJson<String>(accountId),
      'line_no': serializer.toJson<int>(lineNo),
      'side': serializer.toJson<String>(side),
      'amount_minor': serializer.toJson<int>(amountMinor),
    };
  }

  PostingRow copyWith({
    String? id,
    String? entryId,
    String? ownerId,
    String? currency,
    String? accountId,
    int? lineNo,
    String? side,
    int? amountMinor,
  }) => PostingRow(
    id: id ?? this.id,
    entryId: entryId ?? this.entryId,
    ownerId: ownerId ?? this.ownerId,
    currency: currency ?? this.currency,
    accountId: accountId ?? this.accountId,
    lineNo: lineNo ?? this.lineNo,
    side: side ?? this.side,
    amountMinor: amountMinor ?? this.amountMinor,
  );
  PostingRow copyWithCompanion(PostingsCompanion data) {
    return PostingRow(
      id: data.id.present ? data.id.value : this.id,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      currency: data.currency.present ? data.currency.value : this.currency,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      lineNo: data.lineNo.present ? data.lineNo.value : this.lineNo,
      side: data.side.present ? data.side.value : this.side,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PostingRow(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('ownerId: $ownerId, ')
          ..write('currency: $currency, ')
          ..write('accountId: $accountId, ')
          ..write('lineNo: $lineNo, ')
          ..write('side: $side, ')
          ..write('amountMinor: $amountMinor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    entryId,
    ownerId,
    currency,
    accountId,
    lineNo,
    side,
    amountMinor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PostingRow &&
          other.id == this.id &&
          other.entryId == this.entryId &&
          other.ownerId == this.ownerId &&
          other.currency == this.currency &&
          other.accountId == this.accountId &&
          other.lineNo == this.lineNo &&
          other.side == this.side &&
          other.amountMinor == this.amountMinor);
}

class PostingsCompanion extends UpdateCompanion<PostingRow> {
  final Value<String> id;
  final Value<String> entryId;
  final Value<String> ownerId;
  final Value<String> currency;
  final Value<String> accountId;
  final Value<int> lineNo;
  final Value<String> side;
  final Value<int> amountMinor;
  final Value<int> rowid;
  const PostingsCompanion({
    this.id = const Value.absent(),
    this.entryId = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.currency = const Value.absent(),
    this.accountId = const Value.absent(),
    this.lineNo = const Value.absent(),
    this.side = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PostingsCompanion.insert({
    required String id,
    required String entryId,
    required String ownerId,
    required String currency,
    required String accountId,
    required int lineNo,
    required String side,
    required int amountMinor,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       entryId = Value(entryId),
       ownerId = Value(ownerId),
       currency = Value(currency),
       accountId = Value(accountId),
       lineNo = Value(lineNo),
       side = Value(side),
       amountMinor = Value(amountMinor);
  static Insertable<PostingRow> custom({
    Expression<String>? id,
    Expression<String>? entryId,
    Expression<String>? ownerId,
    Expression<String>? currency,
    Expression<String>? accountId,
    Expression<int>? lineNo,
    Expression<String>? side,
    Expression<int>? amountMinor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryId != null) 'entry_id': entryId,
      if (ownerId != null) 'owner_id': ownerId,
      if (currency != null) 'currency': currency,
      if (accountId != null) 'account_id': accountId,
      if (lineNo != null) 'line_no': lineNo,
      if (side != null) 'side': side,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PostingsCompanion copyWith({
    Value<String>? id,
    Value<String>? entryId,
    Value<String>? ownerId,
    Value<String>? currency,
    Value<String>? accountId,
    Value<int>? lineNo,
    Value<String>? side,
    Value<int>? amountMinor,
    Value<int>? rowid,
  }) {
    return PostingsCompanion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      ownerId: ownerId ?? this.ownerId,
      currency: currency ?? this.currency,
      accountId: accountId ?? this.accountId,
      lineNo: lineNo ?? this.lineNo,
      side: side ?? this.side,
      amountMinor: amountMinor ?? this.amountMinor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (lineNo.present) {
      map['line_no'] = Variable<int>(lineNo.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostingsCompanion(')
          ..write('id: $id, ')
          ..write('entryId: $entryId, ')
          ..write('ownerId: $ownerId, ')
          ..write('currency: $currency, ')
          ..write('accountId: $accountId, ')
          ..write('lineNo: $lineNo, ')
          ..write('side: $side, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AccessInstruments extends Table
    with TableInfo<AccessInstruments, AccessInstrumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AccessInstruments(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (kind IN (\'DEBIT_CARD\', \'PREPAID_LINKED_CARD\', \'VIRTUAL_CARD\', \'OTHER\'))',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(trim(label)) >= 1 AND length(label) <= 60)',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (status IN (\'ACTIVE\', \'DEACTIVATED\'))',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _deactivatedAtMeta = const VerificationMeta(
    'deactivatedAt',
  );
  late final GeneratedColumn<int> deactivatedAt = GeneratedColumn<int>(
    'deactivated_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    walletId,
    kind,
    label,
    status,
    createdAt,
    deactivatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'access_instruments';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccessInstrumentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_walletIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('deactivated_at')) {
      context.handle(
        _deactivatedAtMeta,
        deactivatedAt.isAcceptableOrUnknown(
          data['deactivated_at']!,
          _deactivatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccessInstrumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccessInstrumentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      deactivatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deactivated_at'],
      ),
    );
  }

  @override
  AccessInstruments createAlias(String alias) {
    return AccessInstruments(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK((status = \'DEACTIVATED\')=(deactivated_at IS NOT NULL))',
    'FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AccessInstrumentRow extends DataClass
    implements Insertable<AccessInstrumentRow> {
  final String id;
  final String ownerId;
  final String walletId;
  final String kind;
  final String label;
  final String status;
  final int createdAt;
  final int? deactivatedAt;
  const AccessInstrumentRow({
    required this.id,
    required this.ownerId,
    required this.walletId,
    required this.kind,
    required this.label,
    required this.status,
    required this.createdAt,
    this.deactivatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['wallet_id'] = Variable<String>(walletId);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || deactivatedAt != null) {
      map['deactivated_at'] = Variable<int>(deactivatedAt);
    }
    return map;
  }

  AccessInstrumentsCompanion toCompanion(bool nullToAbsent) {
    return AccessInstrumentsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      walletId: Value(walletId),
      kind: Value(kind),
      label: Value(label),
      status: Value(status),
      createdAt: Value(createdAt),
      deactivatedAt: deactivatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deactivatedAt),
    );
  }

  factory AccessInstrumentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccessInstrumentRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      walletId: serializer.fromJson<String>(json['wallet_id']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      deactivatedAt: serializer.fromJson<int?>(json['deactivated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'wallet_id': serializer.toJson<String>(walletId),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
      'status': serializer.toJson<String>(status),
      'created_at': serializer.toJson<int>(createdAt),
      'deactivated_at': serializer.toJson<int?>(deactivatedAt),
    };
  }

  AccessInstrumentRow copyWith({
    String? id,
    String? ownerId,
    String? walletId,
    String? kind,
    String? label,
    String? status,
    int? createdAt,
    Value<int?> deactivatedAt = const Value.absent(),
  }) => AccessInstrumentRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    walletId: walletId ?? this.walletId,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    deactivatedAt: deactivatedAt.present
        ? deactivatedAt.value
        : this.deactivatedAt,
  );
  AccessInstrumentRow copyWithCompanion(AccessInstrumentsCompanion data) {
    return AccessInstrumentRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      deactivatedAt: data.deactivatedAt.present
          ? data.deactivatedAt.value
          : this.deactivatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccessInstrumentRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('deactivatedAt: $deactivatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    walletId,
    kind,
    label,
    status,
    createdAt,
    deactivatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccessInstrumentRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.walletId == this.walletId &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.deactivatedAt == this.deactivatedAt);
}

class AccessInstrumentsCompanion extends UpdateCompanion<AccessInstrumentRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> walletId;
  final Value<String> kind;
  final Value<String> label;
  final Value<String> status;
  final Value<int> createdAt;
  final Value<int?> deactivatedAt;
  final Value<int> rowid;
  const AccessInstrumentsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.walletId = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.deactivatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccessInstrumentsCompanion.insert({
    required String id,
    required String ownerId,
    required String walletId,
    required String kind,
    required String label,
    required String status,
    required int createdAt,
    this.deactivatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       walletId = Value(walletId),
       kind = Value(kind),
       label = Value(label),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<AccessInstrumentRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? walletId,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<String>? status,
    Expression<int>? createdAt,
    Expression<int>? deactivatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (walletId != null) 'wallet_id': walletId,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (deactivatedAt != null) 'deactivated_at': deactivatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccessInstrumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? walletId,
    Value<String>? kind,
    Value<String>? label,
    Value<String>? status,
    Value<int>? createdAt,
    Value<int?>? deactivatedAt,
    Value<int>? rowid,
  }) {
    return AccessInstrumentsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      walletId: walletId ?? this.walletId,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      deactivatedAt: deactivatedAt ?? this.deactivatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (deactivatedAt.present) {
      map['deactivated_at'] = Variable<int>(deactivatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccessInstrumentsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('deactivatedAt: $deactivatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class WalletStatusEvents extends Table
    with TableInfo<WalletStatusEvents, WalletStatusEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  WalletStatusEvents(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _eventMeta = const VerificationMeta('event');
  late final GeneratedColumn<String> event = GeneratedColumn<String>(
    'event',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (event IN (\'ARCHIVED\', \'REACTIVATED\'))',
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    walletId,
    event,
    occurredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallet_status_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<WalletStatusEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_walletIdMeta);
    }
    if (data.containsKey('event')) {
      context.handle(
        _eventMeta,
        event.isAcceptableOrUnknown(data['event']!, _eventMeta),
      );
    } else if (isInserting) {
      context.missing(_eventMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WalletStatusEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WalletStatusEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      )!,
      event: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
    );
  }

  @override
  WalletStatusEvents createAlias(String alias) {
    return WalletStatusEvents(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class WalletStatusEventRow extends DataClass
    implements Insertable<WalletStatusEventRow> {
  final String id;
  final String ownerId;
  final String walletId;
  final String event;
  final int occurredAt;
  const WalletStatusEventRow({
    required this.id,
    required this.ownerId,
    required this.walletId,
    required this.event,
    required this.occurredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['wallet_id'] = Variable<String>(walletId);
    map['event'] = Variable<String>(event);
    map['occurred_at'] = Variable<int>(occurredAt);
    return map;
  }

  WalletStatusEventsCompanion toCompanion(bool nullToAbsent) {
    return WalletStatusEventsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      walletId: Value(walletId),
      event: Value(event),
      occurredAt: Value(occurredAt),
    );
  }

  factory WalletStatusEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WalletStatusEventRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      walletId: serializer.fromJson<String>(json['wallet_id']),
      event: serializer.fromJson<String>(json['event']),
      occurredAt: serializer.fromJson<int>(json['occurred_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'wallet_id': serializer.toJson<String>(walletId),
      'event': serializer.toJson<String>(event),
      'occurred_at': serializer.toJson<int>(occurredAt),
    };
  }

  WalletStatusEventRow copyWith({
    String? id,
    String? ownerId,
    String? walletId,
    String? event,
    int? occurredAt,
  }) => WalletStatusEventRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    walletId: walletId ?? this.walletId,
    event: event ?? this.event,
    occurredAt: occurredAt ?? this.occurredAt,
  );
  WalletStatusEventRow copyWithCompanion(WalletStatusEventsCompanion data) {
    return WalletStatusEventRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      event: data.event.present ? data.event.value : this.event,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WalletStatusEventRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('event: $event, ')
          ..write('occurredAt: $occurredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ownerId, walletId, event, occurredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WalletStatusEventRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.walletId == this.walletId &&
          other.event == this.event &&
          other.occurredAt == this.occurredAt);
}

class WalletStatusEventsCompanion
    extends UpdateCompanion<WalletStatusEventRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> walletId;
  final Value<String> event;
  final Value<int> occurredAt;
  final Value<int> rowid;
  const WalletStatusEventsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.walletId = const Value.absent(),
    this.event = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WalletStatusEventsCompanion.insert({
    required String id,
    required String ownerId,
    required String walletId,
    required String event,
    required int occurredAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       walletId = Value(walletId),
       event = Value(event),
       occurredAt = Value(occurredAt);
  static Insertable<WalletStatusEventRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? walletId,
    Expression<String>? event,
    Expression<int>? occurredAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (walletId != null) 'wallet_id': walletId,
      if (event != null) 'event': event,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WalletStatusEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? walletId,
    Value<String>? event,
    Value<int>? occurredAt,
    Value<int>? rowid,
  }) {
    return WalletStatusEventsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      walletId: walletId ?? this.walletId,
      event: event ?? this.event,
      occurredAt: occurredAt ?? this.occurredAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (event.present) {
      map['event'] = Variable<String>(event.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WalletStatusEventsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('event: $event, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Reconciliations extends Table
    with TableInfo<Reconciliations, ReconciliationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Reconciliations(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36)',
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _walletIdMeta = const VerificationMeta(
    'walletId',
  );
  late final GeneratedColumn<String> walletId = GeneratedColumn<String>(
    'wallet_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _observedMinorMeta = const VerificationMeta(
    'observedMinor',
  );
  late final GeneratedColumn<int> observedMinor = GeneratedColumn<int>(
    'observed_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (observed_minor >= 0 AND observed_minor <= 1000000000000000)',
  );
  static const VerificationMeta _expectedMinorMeta = const VerificationMeta(
    'expectedMinor',
  );
  late final GeneratedColumn<int> expectedMinor = GeneratedColumn<int>(
    'expected_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (expected_minor BETWEEN -1000000000000000 AND 1000000000000000)',
  );
  static const VerificationMeta _ledgerMarkerMeta = const VerificationMeta(
    'ledgerMarker',
  );
  late final GeneratedColumn<int> ledgerMarker = GeneratedColumn<int>(
    'ledger_marker',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (ledger_marker >= 0)',
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (status IN (\'MATCHED\', \'DIFFERENCE\', \'ADJUSTED\'))',
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (reason IN (\'UNIDENTIFIED_OMISSION\', \'COUNTING_ERROR\', \'UNDETAILED_FEES\', \'OTHER\'))',
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (note IS NULL OR length(note) <= 280)',
  );
  static const VerificationMeta _adjustmentTransactionIdMeta =
      const VerificationMeta('adjustmentTransactionId');
  late final GeneratedColumn<String> adjustmentTransactionId =
      GeneratedColumn<String>(
        'adjustment_transaction_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'UNIQUE',
      );
  static const VerificationMeta _adjustedAtMeta = const VerificationMeta(
    'adjustedAt',
  );
  late final GeneratedColumn<int> adjustedAt = GeneratedColumn<int>(
    'adjusted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    walletId,
    observedMinor,
    expectedMinor,
    ledgerMarker,
    checkedAt,
    status,
    reason,
    note,
    adjustmentTransactionId,
    adjustedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reconciliations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReconciliationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('wallet_id')) {
      context.handle(
        _walletIdMeta,
        walletId.isAcceptableOrUnknown(data['wallet_id']!, _walletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_walletIdMeta);
    }
    if (data.containsKey('observed_minor')) {
      context.handle(
        _observedMinorMeta,
        observedMinor.isAcceptableOrUnknown(
          data['observed_minor']!,
          _observedMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_observedMinorMeta);
    }
    if (data.containsKey('expected_minor')) {
      context.handle(
        _expectedMinorMeta,
        expectedMinor.isAcceptableOrUnknown(
          data['expected_minor']!,
          _expectedMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedMinorMeta);
    }
    if (data.containsKey('ledger_marker')) {
      context.handle(
        _ledgerMarkerMeta,
        ledgerMarker.isAcceptableOrUnknown(
          data['ledger_marker']!,
          _ledgerMarkerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ledgerMarkerMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('adjustment_transaction_id')) {
      context.handle(
        _adjustmentTransactionIdMeta,
        adjustmentTransactionId.isAcceptableOrUnknown(
          data['adjustment_transaction_id']!,
          _adjustmentTransactionIdMeta,
        ),
      );
    }
    if (data.containsKey('adjusted_at')) {
      context.handle(
        _adjustedAtMeta,
        adjustedAt.isAcceptableOrUnknown(data['adjusted_at']!, _adjustedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReconciliationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReconciliationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      walletId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wallet_id'],
      )!,
      observedMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}observed_minor'],
      )!,
      expectedMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_minor'],
      )!,
      ledgerMarker: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ledger_marker'],
      )!,
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      adjustmentTransactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adjustment_transaction_id'],
      ),
      adjustedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}adjusted_at'],
      ),
    );
  }

  @override
  Reconciliations createAlias(String alias) {
    return Reconciliations(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK((status = \'MATCHED\')=(observed_minor = expected_minor))',
    'CHECK((status = \'ADJUSTED\')=(adjustment_transaction_id IS NOT NULL))',
    'CHECK((status = \'ADJUSTED\')=(reason IS NOT NULL))',
    'CHECK((status = \'ADJUSTED\')=(adjusted_at IS NOT NULL))',
    'CHECK(status = \'ADJUSTED\' OR note IS NULL)',
    'FOREIGN KEY(wallet_id, owner_id)REFERENCES wallets(id, owner_id)',
    'FOREIGN KEY(adjustment_transaction_id, owner_id)REFERENCES transactions(id, owner_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ReconciliationRow extends DataClass
    implements Insertable<ReconciliationRow> {
  final String id;
  final String ownerId;
  final String walletId;
  final int observedMinor;
  final int expectedMinor;

  /// Marqueur d'activité du compte au moment du contrôle (fraîcheur).
  final int ledgerMarker;
  final int checkedAt;
  final String status;
  final String? reason;
  final String? note;
  final String? adjustmentTransactionId;
  final int? adjustedAt;
  const ReconciliationRow({
    required this.id,
    required this.ownerId,
    required this.walletId,
    required this.observedMinor,
    required this.expectedMinor,
    required this.ledgerMarker,
    required this.checkedAt,
    required this.status,
    this.reason,
    this.note,
    this.adjustmentTransactionId,
    this.adjustedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['wallet_id'] = Variable<String>(walletId);
    map['observed_minor'] = Variable<int>(observedMinor);
    map['expected_minor'] = Variable<int>(expectedMinor);
    map['ledger_marker'] = Variable<int>(ledgerMarker);
    map['checked_at'] = Variable<int>(checkedAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || adjustmentTransactionId != null) {
      map['adjustment_transaction_id'] = Variable<String>(
        adjustmentTransactionId,
      );
    }
    if (!nullToAbsent || adjustedAt != null) {
      map['adjusted_at'] = Variable<int>(adjustedAt);
    }
    return map;
  }

  ReconciliationsCompanion toCompanion(bool nullToAbsent) {
    return ReconciliationsCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      walletId: Value(walletId),
      observedMinor: Value(observedMinor),
      expectedMinor: Value(expectedMinor),
      ledgerMarker: Value(ledgerMarker),
      checkedAt: Value(checkedAt),
      status: Value(status),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      adjustmentTransactionId: adjustmentTransactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(adjustmentTransactionId),
      adjustedAt: adjustedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(adjustedAt),
    );
  }

  factory ReconciliationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReconciliationRow(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['owner_id']),
      walletId: serializer.fromJson<String>(json['wallet_id']),
      observedMinor: serializer.fromJson<int>(json['observed_minor']),
      expectedMinor: serializer.fromJson<int>(json['expected_minor']),
      ledgerMarker: serializer.fromJson<int>(json['ledger_marker']),
      checkedAt: serializer.fromJson<int>(json['checked_at']),
      status: serializer.fromJson<String>(json['status']),
      reason: serializer.fromJson<String?>(json['reason']),
      note: serializer.fromJson<String?>(json['note']),
      adjustmentTransactionId: serializer.fromJson<String?>(
        json['adjustment_transaction_id'],
      ),
      adjustedAt: serializer.fromJson<int?>(json['adjusted_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'owner_id': serializer.toJson<String>(ownerId),
      'wallet_id': serializer.toJson<String>(walletId),
      'observed_minor': serializer.toJson<int>(observedMinor),
      'expected_minor': serializer.toJson<int>(expectedMinor),
      'ledger_marker': serializer.toJson<int>(ledgerMarker),
      'checked_at': serializer.toJson<int>(checkedAt),
      'status': serializer.toJson<String>(status),
      'reason': serializer.toJson<String?>(reason),
      'note': serializer.toJson<String?>(note),
      'adjustment_transaction_id': serializer.toJson<String?>(
        adjustmentTransactionId,
      ),
      'adjusted_at': serializer.toJson<int?>(adjustedAt),
    };
  }

  ReconciliationRow copyWith({
    String? id,
    String? ownerId,
    String? walletId,
    int? observedMinor,
    int? expectedMinor,
    int? ledgerMarker,
    int? checkedAt,
    String? status,
    Value<String?> reason = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> adjustmentTransactionId = const Value.absent(),
    Value<int?> adjustedAt = const Value.absent(),
  }) => ReconciliationRow(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    walletId: walletId ?? this.walletId,
    observedMinor: observedMinor ?? this.observedMinor,
    expectedMinor: expectedMinor ?? this.expectedMinor,
    ledgerMarker: ledgerMarker ?? this.ledgerMarker,
    checkedAt: checkedAt ?? this.checkedAt,
    status: status ?? this.status,
    reason: reason.present ? reason.value : this.reason,
    note: note.present ? note.value : this.note,
    adjustmentTransactionId: adjustmentTransactionId.present
        ? adjustmentTransactionId.value
        : this.adjustmentTransactionId,
    adjustedAt: adjustedAt.present ? adjustedAt.value : this.adjustedAt,
  );
  ReconciliationRow copyWithCompanion(ReconciliationsCompanion data) {
    return ReconciliationRow(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      walletId: data.walletId.present ? data.walletId.value : this.walletId,
      observedMinor: data.observedMinor.present
          ? data.observedMinor.value
          : this.observedMinor,
      expectedMinor: data.expectedMinor.present
          ? data.expectedMinor.value
          : this.expectedMinor,
      ledgerMarker: data.ledgerMarker.present
          ? data.ledgerMarker.value
          : this.ledgerMarker,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      status: data.status.present ? data.status.value : this.status,
      reason: data.reason.present ? data.reason.value : this.reason,
      note: data.note.present ? data.note.value : this.note,
      adjustmentTransactionId: data.adjustmentTransactionId.present
          ? data.adjustmentTransactionId.value
          : this.adjustmentTransactionId,
      adjustedAt: data.adjustedAt.present
          ? data.adjustedAt.value
          : this.adjustedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReconciliationRow(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('observedMinor: $observedMinor, ')
          ..write('expectedMinor: $expectedMinor, ')
          ..write('ledgerMarker: $ledgerMarker, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('status: $status, ')
          ..write('reason: $reason, ')
          ..write('note: $note, ')
          ..write('adjustmentTransactionId: $adjustmentTransactionId, ')
          ..write('adjustedAt: $adjustedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    walletId,
    observedMinor,
    expectedMinor,
    ledgerMarker,
    checkedAt,
    status,
    reason,
    note,
    adjustmentTransactionId,
    adjustedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReconciliationRow &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.walletId == this.walletId &&
          other.observedMinor == this.observedMinor &&
          other.expectedMinor == this.expectedMinor &&
          other.ledgerMarker == this.ledgerMarker &&
          other.checkedAt == this.checkedAt &&
          other.status == this.status &&
          other.reason == this.reason &&
          other.note == this.note &&
          other.adjustmentTransactionId == this.adjustmentTransactionId &&
          other.adjustedAt == this.adjustedAt);
}

class ReconciliationsCompanion extends UpdateCompanion<ReconciliationRow> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> walletId;
  final Value<int> observedMinor;
  final Value<int> expectedMinor;
  final Value<int> ledgerMarker;
  final Value<int> checkedAt;
  final Value<String> status;
  final Value<String?> reason;
  final Value<String?> note;
  final Value<String?> adjustmentTransactionId;
  final Value<int?> adjustedAt;
  final Value<int> rowid;
  const ReconciliationsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.walletId = const Value.absent(),
    this.observedMinor = const Value.absent(),
    this.expectedMinor = const Value.absent(),
    this.ledgerMarker = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.reason = const Value.absent(),
    this.note = const Value.absent(),
    this.adjustmentTransactionId = const Value.absent(),
    this.adjustedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReconciliationsCompanion.insert({
    required String id,
    required String ownerId,
    required String walletId,
    required int observedMinor,
    required int expectedMinor,
    required int ledgerMarker,
    required int checkedAt,
    required String status,
    this.reason = const Value.absent(),
    this.note = const Value.absent(),
    this.adjustmentTransactionId = const Value.absent(),
    this.adjustedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       walletId = Value(walletId),
       observedMinor = Value(observedMinor),
       expectedMinor = Value(expectedMinor),
       ledgerMarker = Value(ledgerMarker),
       checkedAt = Value(checkedAt),
       status = Value(status);
  static Insertable<ReconciliationRow> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? walletId,
    Expression<int>? observedMinor,
    Expression<int>? expectedMinor,
    Expression<int>? ledgerMarker,
    Expression<int>? checkedAt,
    Expression<String>? status,
    Expression<String>? reason,
    Expression<String>? note,
    Expression<String>? adjustmentTransactionId,
    Expression<int>? adjustedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (walletId != null) 'wallet_id': walletId,
      if (observedMinor != null) 'observed_minor': observedMinor,
      if (expectedMinor != null) 'expected_minor': expectedMinor,
      if (ledgerMarker != null) 'ledger_marker': ledgerMarker,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (status != null) 'status': status,
      if (reason != null) 'reason': reason,
      if (note != null) 'note': note,
      if (adjustmentTransactionId != null)
        'adjustment_transaction_id': adjustmentTransactionId,
      if (adjustedAt != null) 'adjusted_at': adjustedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReconciliationsCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? walletId,
    Value<int>? observedMinor,
    Value<int>? expectedMinor,
    Value<int>? ledgerMarker,
    Value<int>? checkedAt,
    Value<String>? status,
    Value<String?>? reason,
    Value<String?>? note,
    Value<String?>? adjustmentTransactionId,
    Value<int?>? adjustedAt,
    Value<int>? rowid,
  }) {
    return ReconciliationsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      walletId: walletId ?? this.walletId,
      observedMinor: observedMinor ?? this.observedMinor,
      expectedMinor: expectedMinor ?? this.expectedMinor,
      ledgerMarker: ledgerMarker ?? this.ledgerMarker,
      checkedAt: checkedAt ?? this.checkedAt,
      status: status ?? this.status,
      reason: reason ?? this.reason,
      note: note ?? this.note,
      adjustmentTransactionId:
          adjustmentTransactionId ?? this.adjustmentTransactionId,
      adjustedAt: adjustedAt ?? this.adjustedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (walletId.present) {
      map['wallet_id'] = Variable<String>(walletId.value);
    }
    if (observedMinor.present) {
      map['observed_minor'] = Variable<int>(observedMinor.value);
    }
    if (expectedMinor.present) {
      map['expected_minor'] = Variable<int>(expectedMinor.value);
    }
    if (ledgerMarker.present) {
      map['ledger_marker'] = Variable<int>(ledgerMarker.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (adjustmentTransactionId.present) {
      map['adjustment_transaction_id'] = Variable<String>(
        adjustmentTransactionId.value,
      );
    }
    if (adjustedAt.present) {
      map['adjusted_at'] = Variable<int>(adjustedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReconciliationsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('walletId: $walletId, ')
          ..write('observedMinor: $observedMinor, ')
          ..write('expectedMinor: $expectedMinor, ')
          ..write('ledgerMarker: $ledgerMarker, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('status: $status, ')
          ..write('reason: $reason, ')
          ..write('note: $note, ')
          ..write('adjustmentTransactionId: $adjustmentTransactionId, ')
          ..write('adjustedAt: $adjustedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CommandReceipts extends Table
    with TableInfo<CommandReceipts, CommandReceiptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CommandReceipts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES users(id)',
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (length(idempotency_key) BETWEEN 8 AND 128)',
  );
  static const VerificationMeta _commandMeta = const VerificationMeta(
    'command',
  );
  late final GeneratedColumn<String> command = GeneratedColumn<String>(
    'command',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _payloadHashMeta = const VerificationMeta(
    'payloadHash',
  );
  late final GeneratedColumn<String> payloadHash = GeneratedColumn<String>(
    'payload_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(payload_hash) = 64 AND payload_hash NOT GLOB \'*[^0-9a-f]*\')',
  );
  static const VerificationMeta _resultIdMeta = const VerificationMeta(
    'resultId',
  );
  late final GeneratedColumn<String> resultId = GeneratedColumn<String>(
    'result_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  late final GeneratedColumn<int> recordedAt = GeneratedColumn<int>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    ownerId,
    idempotencyKey,
    command,
    payloadHash,
    resultId,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'command_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommandReceiptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('command')) {
      context.handle(
        _commandMeta,
        command.isAcceptableOrUnknown(data['command']!, _commandMeta),
      );
    } else if (isInserting) {
      context.missing(_commandMeta);
    }
    if (data.containsKey('payload_hash')) {
      context.handle(
        _payloadHashMeta,
        payloadHash.isAcceptableOrUnknown(
          data['payload_hash']!,
          _payloadHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadHashMeta);
    }
    if (data.containsKey('result_id')) {
      context.handle(
        _resultIdMeta,
        resultId.isAcceptableOrUnknown(data['result_id']!, _resultIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resultIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ownerId, idempotencyKey};
  @override
  CommandReceiptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommandReceiptRow(
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      command: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command'],
      )!,
      payloadHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_hash'],
      )!,
      resultId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_id'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  CommandReceipts createAlias(String alias) {
    return CommandReceipts(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(owner_id, idempotency_key)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class CommandReceiptRow extends DataClass
    implements Insertable<CommandReceiptRow> {
  final String ownerId;
  final String idempotencyKey;
  final String command;
  final String payloadHash;
  final String resultId;
  final int recordedAt;
  const CommandReceiptRow({
    required this.ownerId,
    required this.idempotencyKey,
    required this.command,
    required this.payloadHash,
    required this.resultId,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner_id'] = Variable<String>(ownerId);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['command'] = Variable<String>(command);
    map['payload_hash'] = Variable<String>(payloadHash);
    map['result_id'] = Variable<String>(resultId);
    map['recorded_at'] = Variable<int>(recordedAt);
    return map;
  }

  CommandReceiptsCompanion toCompanion(bool nullToAbsent) {
    return CommandReceiptsCompanion(
      ownerId: Value(ownerId),
      idempotencyKey: Value(idempotencyKey),
      command: Value(command),
      payloadHash: Value(payloadHash),
      resultId: Value(resultId),
      recordedAt: Value(recordedAt),
    );
  }

  factory CommandReceiptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommandReceiptRow(
      ownerId: serializer.fromJson<String>(json['owner_id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotency_key']),
      command: serializer.fromJson<String>(json['command']),
      payloadHash: serializer.fromJson<String>(json['payload_hash']),
      resultId: serializer.fromJson<String>(json['result_id']),
      recordedAt: serializer.fromJson<int>(json['recorded_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'owner_id': serializer.toJson<String>(ownerId),
      'idempotency_key': serializer.toJson<String>(idempotencyKey),
      'command': serializer.toJson<String>(command),
      'payload_hash': serializer.toJson<String>(payloadHash),
      'result_id': serializer.toJson<String>(resultId),
      'recorded_at': serializer.toJson<int>(recordedAt),
    };
  }

  CommandReceiptRow copyWith({
    String? ownerId,
    String? idempotencyKey,
    String? command,
    String? payloadHash,
    String? resultId,
    int? recordedAt,
  }) => CommandReceiptRow(
    ownerId: ownerId ?? this.ownerId,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    command: command ?? this.command,
    payloadHash: payloadHash ?? this.payloadHash,
    resultId: resultId ?? this.resultId,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  CommandReceiptRow copyWithCompanion(CommandReceiptsCompanion data) {
    return CommandReceiptRow(
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      command: data.command.present ? data.command.value : this.command,
      payloadHash: data.payloadHash.present
          ? data.payloadHash.value
          : this.payloadHash,
      resultId: data.resultId.present ? data.resultId.value : this.resultId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommandReceiptRow(')
          ..write('ownerId: $ownerId, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('command: $command, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('resultId: $resultId, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ownerId,
    idempotencyKey,
    command,
    payloadHash,
    resultId,
    recordedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommandReceiptRow &&
          other.ownerId == this.ownerId &&
          other.idempotencyKey == this.idempotencyKey &&
          other.command == this.command &&
          other.payloadHash == this.payloadHash &&
          other.resultId == this.resultId &&
          other.recordedAt == this.recordedAt);
}

class CommandReceiptsCompanion extends UpdateCompanion<CommandReceiptRow> {
  final Value<String> ownerId;
  final Value<String> idempotencyKey;
  final Value<String> command;
  final Value<String> payloadHash;
  final Value<String> resultId;
  final Value<int> recordedAt;
  final Value<int> rowid;
  const CommandReceiptsCompanion({
    this.ownerId = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.command = const Value.absent(),
    this.payloadHash = const Value.absent(),
    this.resultId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommandReceiptsCompanion.insert({
    required String ownerId,
    required String idempotencyKey,
    required String command,
    required String payloadHash,
    required String resultId,
    required int recordedAt,
    this.rowid = const Value.absent(),
  }) : ownerId = Value(ownerId),
       idempotencyKey = Value(idempotencyKey),
       command = Value(command),
       payloadHash = Value(payloadHash),
       resultId = Value(resultId),
       recordedAt = Value(recordedAt);
  static Insertable<CommandReceiptRow> custom({
    Expression<String>? ownerId,
    Expression<String>? idempotencyKey,
    Expression<String>? command,
    Expression<String>? payloadHash,
    Expression<String>? resultId,
    Expression<int>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ownerId != null) 'owner_id': ownerId,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (command != null) 'command': command,
      if (payloadHash != null) 'payload_hash': payloadHash,
      if (resultId != null) 'result_id': resultId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommandReceiptsCompanion copyWith({
    Value<String>? ownerId,
    Value<String>? idempotencyKey,
    Value<String>? command,
    Value<String>? payloadHash,
    Value<String>? resultId,
    Value<int>? recordedAt,
    Value<int>? rowid,
  }) {
    return CommandReceiptsCompanion(
      ownerId: ownerId ?? this.ownerId,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      command: command ?? this.command,
      payloadHash: payloadHash ?? this.payloadHash,
      resultId: resultId ?? this.resultId,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (command.present) {
      map['command'] = Variable<String>(command.value);
    }
    if (payloadHash.present) {
      map['payload_hash'] = Variable<String>(payloadHash.value);
    }
    if (resultId.present) {
      map['result_id'] = Variable<String>(resultId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<int>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommandReceiptsCompanion(')
          ..write('ownerId: $ownerId, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('command: $command, ')
          ..write('payloadHash: $payloadHash, ')
          ..write('resultId: $resultId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final Users users = Users(this);
  late final TransactionKinds transactionKinds = TransactionKinds(this);
  late final Transactions transactions = Transactions(this);
  late final AllocationPolicies allocationPolicies = AllocationPolicies(this);
  late final BudgetMovements budgetMovements = BudgetMovements(this);
  late final AllocationAlternatives allocationAlternatives =
      AllocationAlternatives(this);
  late final OwnerProfiles ownerProfiles = OwnerProfiles(this);
  late final Trigger trgAlternativesInsert = Trigger(
    'CREATE TRIGGER trg_alternatives_insert BEFORE INSERT ON allocation_alternatives WHEN (SELECT kind FROM budget_movements WHERE id = NEW.movement_id) IS NOT \'REALLOCATION\' OR (SELECT kind FROM budget_movements WHERE id = NEW.income_movement_id) IS NOT \'POLICY_ALLOCATION\' OR EXISTS (SELECT 1 FROM budget_movements WHERE reversal_of = NEW.income_movement_id) BEGIN SELECT RAISE (ABORT, \'ALTERNATIVE_INVALID\');END',
    'trg_alternatives_insert',
  );
  late final Trigger trgAlternativesNoUpdate = Trigger(
    'CREATE TRIGGER trg_alternatives_no_update BEFORE UPDATE ON allocation_alternatives BEGIN SELECT RAISE (ABORT, \'BUDGET_IMMUTABLE\');END',
    'trg_alternatives_no_update',
  );
  late final Trigger trgAlternativesNoDelete = Trigger(
    'CREATE TRIGGER trg_alternatives_no_delete BEFORE DELETE ON allocation_alternatives BEGIN SELECT RAISE (ABORT, \'BUDGET_IMMUTABLE\');END',
    'trg_alternatives_no_delete',
  );
  late final Categories categories = Categories(this);
  late final CategoryEssentials categoryEssentials = CategoryEssentials(this);
  late final CyclePlans cyclePlans = CyclePlans(this);
  late final Envelopes envelopes = Envelopes(this);
  late final CyclePlanLines cyclePlanLines = CyclePlanLines(this);
  late final Index uqPlanLinesEnvelope = Index(
    'uq_plan_lines_envelope',
    'CREATE UNIQUE INDEX uq_plan_lines_envelope ON cycle_plan_lines (plan_id, envelope_id) WHERE category_id IS NULL',
  );
  late final Index uqPlanLinesCategory = Index(
    'uq_plan_lines_category',
    'CREATE UNIQUE INDEX uq_plan_lines_category ON cycle_plan_lines (plan_id, envelope_id, category_id) WHERE category_id IS NOT NULL',
  );
  late final AlertThresholds alertThresholds = AlertThresholds(this);
  late final Trigger trgCategoryEssentialsIdentity = Trigger(
    'CREATE TRIGGER trg_category_essentials_identity BEFORE UPDATE ON category_essentials WHEN NEW.category_id IS NOT OLD.category_id OR NEW.owner_id IS NOT OLD.owner_id BEGIN SELECT RAISE (ABORT, \'CATEGORY_IMMUTABLE\');END',
    'trg_category_essentials_identity',
  );
  late final Trigger trgCategoryEssentialsNoDelete = Trigger(
    'CREATE TRIGGER trg_category_essentials_no_delete BEFORE DELETE ON category_essentials BEGIN SELECT RAISE (ABORT, \'CATEGORY_IMMUTABLE\');END',
    'trg_category_essentials_no_delete',
  );
  late final Trigger trgCyclePlansNoUpdate = Trigger(
    'CREATE TRIGGER trg_cycle_plans_no_update BEFORE UPDATE ON cycle_plans BEGIN SELECT RAISE (ABORT, \'PLAN_IMMUTABLE\');END',
    'trg_cycle_plans_no_update',
  );
  late final Trigger trgCyclePlansNoDelete = Trigger(
    'CREATE TRIGGER trg_cycle_plans_no_delete BEFORE DELETE ON cycle_plans BEGIN SELECT RAISE (ABORT, \'PLAN_IMMUTABLE\');END',
    'trg_cycle_plans_no_delete',
  );
  late final Trigger trgPlanLinesNoUpdate = Trigger(
    'CREATE TRIGGER trg_plan_lines_no_update BEFORE UPDATE ON cycle_plan_lines BEGIN SELECT RAISE (ABORT, \'PLAN_IMMUTABLE\');END',
    'trg_plan_lines_no_update',
  );
  late final Trigger trgPlanLinesNoDelete = Trigger(
    'CREATE TRIGGER trg_plan_lines_no_delete BEFORE DELETE ON cycle_plan_lines BEGIN SELECT RAISE (ABORT, \'PLAN_IMMUTABLE\');END',
    'trg_plan_lines_no_delete',
  );
  late final Trigger trgAlertThresholdsNoUpdate = Trigger(
    'CREATE TRIGGER trg_alert_thresholds_no_update BEFORE UPDATE ON alert_thresholds BEGIN SELECT RAISE (ABORT, \'EVENT_IMMUTABLE\');END',
    'trg_alert_thresholds_no_update',
  );
  late final Trigger trgAlertThresholdsNoDelete = Trigger(
    'CREATE TRIGGER trg_alert_thresholds_no_delete BEFORE DELETE ON alert_thresholds BEGIN SELECT RAISE (ABORT, \'EVENT_IMMUTABLE\');END',
    'trg_alert_thresholds_no_delete',
  );
  late final AccountFunctions accountFunctions = AccountFunctions(this);
  late final Accounts accounts = Accounts(this);
  late final Wallets wallets = Wallets(this);
  late final WalletLabelChanges walletLabelChanges = WalletLabelChanges(this);
  late final Index idxWalletLabelChanges = Index(
    'idx_wallet_label_changes',
    'CREATE INDEX idx_wallet_label_changes ON wallet_label_changes (wallet_id, changed_at)',
  );
  late final BackupEvents backupEvents = BackupEvents(this);
  late final Trigger trgWalletLabelChangesInsert = Trigger(
    'CREATE TRIGGER trg_wallet_label_changes_insert BEFORE INSERT ON wallet_label_changes WHEN NEW.old_label IS NOT (SELECT w.label FROM wallets AS w WHERE w.id = NEW.wallet_id AND w.owner_id = NEW.owner_id) BEGIN SELECT RAISE (ABORT, \'WALLET_LABEL_INVALID\');END',
    'trg_wallet_label_changes_insert',
  );
  late final Trigger trgWalletLabelChangesNoUpdate = Trigger(
    'CREATE TRIGGER trg_wallet_label_changes_no_update BEFORE UPDATE ON wallet_label_changes BEGIN SELECT RAISE (ABORT, \'EVENT_IMMUTABLE\');END',
    'trg_wallet_label_changes_no_update',
  );
  late final Trigger trgWalletLabelChangesNoDelete = Trigger(
    'CREATE TRIGGER trg_wallet_label_changes_no_delete BEFORE DELETE ON wallet_label_changes BEGIN SELECT RAISE (ABORT, \'EVENT_IMMUTABLE\');END',
    'trg_wallet_label_changes_no_delete',
  );
  late final Trigger trgWalletsLabelTracked = Trigger(
    'CREATE TRIGGER trg_wallets_label_tracked BEFORE UPDATE OF label ON wallets WHEN NEW.label IS NOT OLD.label AND NOT EXISTS (SELECT 1 FROM wallet_label_changes AS c WHERE c.wallet_id = NEW.id AND c.old_label = OLD.label AND c.new_label = NEW.label AND c."rowid" = (SELECT max("rowid") FROM wallet_label_changes WHERE wallet_id = NEW.id)) BEGIN SELECT RAISE (ABORT, \'WALLET_LABEL_UNTRACKED\');END',
    'trg_wallets_label_tracked',
  );
  late final Trigger trgBackupEventsNoUpdate = Trigger(
    'CREATE TRIGGER trg_backup_events_no_update BEFORE UPDATE ON backup_events BEGIN SELECT RAISE (ABORT, \'EVENT_IMMUTABLE\');END',
    'trg_backup_events_no_update',
  );
  late final Trigger trgBackupEventsNoDelete = Trigger(
    'CREATE TRIGGER trg_backup_events_no_delete BEFORE DELETE ON backup_events BEGIN SELECT RAISE (ABORT, \'EVENT_IMMUTABLE\');END',
    'trg_backup_events_no_delete',
  );
  late final CycleSettings cycleSettings = CycleSettings(this);
  late final EnvelopeCarryRules envelopeCarryRules = EnvelopeCarryRules(this);
  late final CycleClosures cycleClosures = CycleClosures(this);
  late final CycleClosureLines cycleClosureLines = CycleClosureLines(this);
  late final ClosureMovements closureMovements = ClosureMovements(this);
  late final Derogations derogations = Derogations(this);
  late final Trigger trgCycleSettingsImmutable = Trigger(
    'CREATE TRIGGER trg_cycle_settings_immutable BEFORE UPDATE ON cycle_settings BEGIN SELECT RAISE (ABORT, \'CYCLE_IMMUTABLE\');END',
    'trg_cycle_settings_immutable',
  );
  late final Trigger trgCycleSettingsNoDelete = Trigger(
    'CREATE TRIGGER trg_cycle_settings_no_delete BEFORE DELETE ON cycle_settings BEGIN SELECT RAISE (ABORT, \'CYCLE_IMMUTABLE\');END',
    'trg_cycle_settings_no_delete',
  );
  late final Trigger trgCarryRulesImmutable = Trigger(
    'CREATE TRIGGER trg_carry_rules_immutable BEFORE UPDATE ON envelope_carry_rules BEGIN SELECT RAISE (ABORT, \'CYCLE_IMMUTABLE\');END',
    'trg_carry_rules_immutable',
  );
  late final Trigger trgCarryRulesNoDelete = Trigger(
    'CREATE TRIGGER trg_carry_rules_no_delete BEFORE DELETE ON envelope_carry_rules BEGIN SELECT RAISE (ABORT, \'CYCLE_IMMUTABLE\');END',
    'trg_carry_rules_no_delete',
  );
  late final Trigger trgClosuresImmutable = Trigger(
    'CREATE TRIGGER trg_closures_immutable BEFORE UPDATE ON cycle_closures BEGIN SELECT RAISE (ABORT, \'CLOSURE_IMMUTABLE\');END',
    'trg_closures_immutable',
  );
  late final Trigger trgClosuresNoDelete = Trigger(
    'CREATE TRIGGER trg_closures_no_delete BEFORE DELETE ON cycle_closures BEGIN SELECT RAISE (ABORT, \'CLOSURE_IMMUTABLE\');END',
    'trg_closures_no_delete',
  );
  late final Trigger trgClosuresInOrder = Trigger(
    'CREATE TRIGGER trg_closures_in_order BEFORE INSERT ON cycle_closures BEGIN SELECT RAISE (ABORT, \'CLOSURE_OUT_OF_ORDER\') WHERE EXISTS (SELECT 1 FROM cycle_closures AS c WHERE c.owner_id = NEW.owner_id AND c.cycle_end >= NEW.cycle_start);END',
    'trg_closures_in_order',
  );
  late final Trigger trgClosureLinesImmutable = Trigger(
    'CREATE TRIGGER trg_closure_lines_immutable BEFORE UPDATE ON cycle_closure_lines BEGIN SELECT RAISE (ABORT, \'CLOSURE_IMMUTABLE\');END',
    'trg_closure_lines_immutable',
  );
  late final Trigger trgClosureLinesNoDelete = Trigger(
    'CREATE TRIGGER trg_closure_lines_no_delete BEFORE DELETE ON cycle_closure_lines BEGIN SELECT RAISE (ABORT, \'CLOSURE_IMMUTABLE\');END',
    'trg_closure_lines_no_delete',
  );
  late final Trigger trgClosureMovementsImmutable = Trigger(
    'CREATE TRIGGER trg_closure_movements_immutable BEFORE UPDATE ON closure_movements BEGIN SELECT RAISE (ABORT, \'CLOSURE_IMMUTABLE\');END',
    'trg_closure_movements_immutable',
  );
  late final Trigger trgClosureMovementsNoDelete = Trigger(
    'CREATE TRIGGER trg_closure_movements_no_delete BEFORE DELETE ON closure_movements BEGIN SELECT RAISE (ABORT, \'CLOSURE_IMMUTABLE\');END',
    'trg_closure_movements_no_delete',
  );
  late final Trigger trgDerogationsImmutable = Trigger(
    'CREATE TRIGGER trg_derogations_immutable BEFORE UPDATE ON derogations BEGIN SELECT RAISE (ABORT, \'DEROGATION_IMMUTABLE\');END',
    'trg_derogations_immutable',
  );
  late final Trigger trgDerogationsNoDelete = Trigger(
    'CREATE TRIGGER trg_derogations_no_delete BEFORE DELETE ON derogations BEGIN SELECT RAISE (ABORT, \'DEROGATION_IMMUTABLE\');END',
    'trg_derogations_no_delete',
  );
  late final Index uqEnvelopesMainCode = Index(
    'uq_envelopes_main_code',
    'CREATE UNIQUE INDEX uq_envelopes_main_code ON envelopes (owner_id, code) WHERE code <> \'SAVINGS_SUB\'',
  );
  late final Index uqPoliciesActive = Index(
    'uq_policies_active',
    'CREATE UNIQUE INDEX uq_policies_active ON allocation_policies (owner_id) WHERE superseded_at IS NULL',
  );
  late final AllocationRules allocationRules = AllocationRules(this);
  late final BudgetLines budgetLines = BudgetLines(this);
  late final Index idxBudgetLinesPosition = Index(
    'idx_budget_lines_position',
    'CREATE INDEX idx_budget_lines_position ON budget_lines (owner_id, wallet_id, envelope_id)',
  );
  late final Index idxBudgetLinesEnvelope = Index(
    'idx_budget_lines_envelope',
    'CREATE INDEX idx_budget_lines_envelope ON budget_lines (owner_id, envelope_id)',
  );
  late final AllocationResiduals allocationResiduals = AllocationResiduals(
    this,
  );
  late final Trigger trgEnvelopesParentSavings = Trigger(
    'CREATE TRIGGER trg_envelopes_parent_savings BEFORE INSERT ON envelopes WHEN NEW.parent_id IS NOT NULL BEGIN SELECT RAISE (ABORT, \'ENVELOPE_PARENT_INVALID\') WHERE NOT EXISTS (SELECT 1 FROM envelopes AS p WHERE p.id = NEW.parent_id AND p.owner_id = NEW.owner_id AND p.code = \'SAVINGS\');END',
    'trg_envelopes_parent_savings',
  );
  late final Trigger trgEnvelopesUpdate = Trigger(
    'CREATE TRIGGER trg_envelopes_update BEFORE UPDATE ON envelopes BEGIN SELECT RAISE (ABORT, \'ENVELOPE_IMMUTABLE\') WHERE NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.code IS NOT OLD.code OR NEW.parent_id IS NOT OLD.parent_id OR NEW.created_at IS NOT OLD.created_at OR(OLD.code <> \'SAVINGS_SUB\' AND NEW.archived_at IS NOT NULL);END',
    'trg_envelopes_update',
  );
  late final Trigger trgEnvelopesNoDelete = Trigger(
    'CREATE TRIGGER trg_envelopes_no_delete BEFORE DELETE ON envelopes BEGIN SELECT RAISE (ABORT, \'ENVELOPE_IMMUTABLE\');END',
    'trg_envelopes_no_delete',
  );
  late final Trigger trgPoliciesUpdate = Trigger(
    'CREATE TRIGGER trg_policies_update BEFORE UPDATE ON allocation_policies BEGIN SELECT RAISE (ABORT, \'POLICY_IMMUTABLE\') WHERE NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.version IS NOT OLD.version OR NEW.rounding IS NOT OLD.rounding OR NEW.created_at IS NOT OLD.created_at OR OLD.superseded_at IS NOT NULL;END',
    'trg_policies_update',
  );
  late final Trigger trgPoliciesNoDelete = Trigger(
    'CREATE TRIGGER trg_policies_no_delete BEFORE DELETE ON allocation_policies BEGIN SELECT RAISE (ABORT, \'POLICY_IMMUTABLE\');END',
    'trg_policies_no_delete',
  );
  late final Trigger trgRulesInsert = Trigger(
    'CREATE TRIGGER trg_rules_insert BEFORE INSERT ON allocation_rules BEGIN SELECT RAISE (ABORT, \'POLICY_IMMUTABLE\') WHERE EXISTS (SELECT 1 FROM budget_movements WHERE policy_id = NEW.policy_id);SELECT RAISE (ABORT, \'POLICY_RULE_INVALID\') WHERE NOT EXISTS (SELECT 1 FROM envelopes AS e WHERE e.id = NEW.envelope_id AND e.code <> \'SAVINGS_SUB\');END',
    'trg_rules_insert',
  );
  late final Trigger trgRulesNoUpdate = Trigger(
    'CREATE TRIGGER trg_rules_no_update BEFORE UPDATE ON allocation_rules BEGIN SELECT RAISE (ABORT, \'POLICY_IMMUTABLE\');END',
    'trg_rules_no_update',
  );
  late final Trigger trgRulesNoDelete = Trigger(
    'CREATE TRIGGER trg_rules_no_delete BEFORE DELETE ON allocation_rules BEGIN SELECT RAISE (ABORT, \'POLICY_IMMUTABLE\');END',
    'trg_rules_no_delete',
  );
  late final Trigger trgMovementsPolicyCheck = Trigger(
    'CREATE TRIGGER trg_movements_policy_check BEFORE INSERT ON budget_movements WHEN NEW.policy_id IS NOT NULL BEGIN SELECT RAISE (ABORT, \'POLICY_INCOMPLETE\') WHERE (SELECT coalesce(sum(basis_points), 0) FROM allocation_rules WHERE policy_id = NEW.policy_id) <> 10000;SELECT RAISE (ABORT, \'POLICY_SUPERSEDED\') WHERE EXISTS (SELECT 1 FROM allocation_policies WHERE id = NEW.policy_id AND superseded_at IS NOT NULL);END',
    'trg_movements_policy_check',
  );
  late final Trigger trgMovementsNoUpdate = Trigger(
    'CREATE TRIGGER trg_movements_no_update BEFORE UPDATE ON budget_movements BEGIN SELECT RAISE (ABORT, \'BUDGET_IMMUTABLE\');END',
    'trg_movements_no_update',
  );
  late final Trigger trgMovementsNoDelete = Trigger(
    'CREATE TRIGGER trg_movements_no_delete BEFORE DELETE ON budget_movements BEGIN SELECT RAISE (ABORT, \'BUDGET_IMMUTABLE\');END',
    'trg_movements_no_delete',
  );
  late final Trigger trgLinesNoUpdate = Trigger(
    'CREATE TRIGGER trg_lines_no_update BEFORE UPDATE ON budget_lines BEGIN SELECT RAISE (ABORT, \'BUDGET_IMMUTABLE\');END',
    'trg_lines_no_update',
  );
  late final Trigger trgLinesNoDelete = Trigger(
    'CREATE TRIGGER trg_lines_no_delete BEFORE DELETE ON budget_lines BEGIN SELECT RAISE (ABORT, \'BUDGET_IMMUTABLE\');END',
    'trg_lines_no_delete',
  );
  late final Trigger trgResidualsNoUpdate = Trigger(
    'CREATE TRIGGER trg_residuals_no_update BEFORE UPDATE ON allocation_residuals BEGIN SELECT RAISE (ABORT, \'BUDGET_IMMUTABLE\');END',
    'trg_residuals_no_update',
  );
  late final Trigger trgResidualsNoDelete = Trigger(
    'CREATE TRIGGER trg_residuals_no_delete BEFORE DELETE ON allocation_residuals BEGIN SELECT RAISE (ABORT, \'BUDGET_IMMUTABLE\');END',
    'trg_residuals_no_delete',
  );
  late final AppSettings appSettings = AppSettings(this);
  late final RecoveryKeys recoveryKeys = RecoveryKeys(this);
  late final Index uqRecoveryKeysActive = Index(
    'uq_recovery_keys_active',
    'CREATE UNIQUE INDEX uq_recovery_keys_active ON recovery_keys (retired_at IS NULL) WHERE retired_at IS NULL',
  );
  late final Trigger trgRecoveryKeysUpdate = Trigger(
    'CREATE TRIGGER trg_recovery_keys_update BEFORE UPDATE ON recovery_keys BEGIN SELECT RAISE (ABORT, \'RECOVERY_KEY_IMMUTABLE\') WHERE NEW.id IS NOT OLD.id OR NEW.key_material IS NOT OLD.key_material OR NEW.fingerprint IS NOT OLD.fingerprint OR NEW.created_at IS NOT OLD.created_at OR(OLD.confirmed_at IS NOT NULL AND NEW.confirmed_at IS NOT OLD.confirmed_at)OR(OLD.retired_at IS NOT NULL AND NEW.retired_at IS NOT OLD.retired_at);END',
    'trg_recovery_keys_update',
  );
  late final Trigger trgRecoveryKeysNoDelete = Trigger(
    'CREATE TRIGGER trg_recovery_keys_no_delete BEFORE DELETE ON recovery_keys BEGIN SELECT RAISE (ABORT, \'RECOVERY_KEY_IMMUTABLE\');END',
    'trg_recovery_keys_no_delete',
  );
  late final Index uqCategoriesActiveLabel = Index(
    'uq_categories_active_label',
    'CREATE UNIQUE INDEX uq_categories_active_label ON categories (owner_id, kind, label_search) WHERE archived_at IS NULL',
  );
  late final TransactionCivilDates transactionCivilDates =
      TransactionCivilDates(this);
  late final Index idxCivilDatesOwner = Index(
    'idx_civil_dates_owner',
    'CREATE INDEX idx_civil_dates_owner ON transaction_civil_dates (owner_id, occurred_on)',
  );
  late final TransactionDetails transactionDetails = TransactionDetails(this);
  late final TransactionMetadataChanges transactionMetadataChanges =
      TransactionMetadataChanges(this);
  late final Index idxMetadataChangesTx = Index(
    'idx_metadata_changes_tx',
    'CREATE INDEX idx_metadata_changes_tx ON transaction_metadata_changes (transaction_id, id)',
  );
  late final Index idxDetailsCategory = Index(
    'idx_details_category',
    'CREATE INDEX idx_details_category ON transaction_details (category_id)',
  );
  late final Index idxDetailsRefundOf = Index(
    'idx_details_refund_of',
    'CREATE INDEX idx_details_refund_of ON transaction_details (refund_of)',
  );
  late final Index idxTransactionsHistory = Index(
    'idx_transactions_history',
    'CREATE INDEX idx_transactions_history ON transactions (owner_id, occurred_at DESC, recorded_at DESC, id DESC)',
  );
  late final Trigger trgCategoriesImmutable = Trigger(
    'CREATE TRIGGER trg_categories_immutable BEFORE UPDATE ON categories WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.kind IS NOT OLD.kind OR NEW.is_default IS NOT OLD.is_default OR NEW.created_at IS NOT OLD.created_at BEGIN SELECT RAISE (ABORT, \'CATEGORY_IMMUTABLE\');END',
    'trg_categories_immutable',
  );
  late final Trigger trgCategoriesNoDelete = Trigger(
    'CREATE TRIGGER trg_categories_no_delete BEFORE DELETE ON categories BEGIN SELECT RAISE (ABORT, \'CATEGORY_IMMUTABLE\');END',
    'trg_categories_no_delete',
  );
  late final Trigger trgCivilDatesNoUpdate = Trigger(
    'CREATE TRIGGER trg_civil_dates_no_update BEFORE UPDATE ON transaction_civil_dates BEGIN SELECT RAISE (ABORT, \'CIVIL_DATE_IMMUTABLE\');END',
    'trg_civil_dates_no_update',
  );
  late final Trigger trgCivilDatesNoDelete = Trigger(
    'CREATE TRIGGER trg_civil_dates_no_delete BEFORE DELETE ON transaction_civil_dates WHEN (SELECT status FROM transactions WHERE id = OLD.transaction_id) IS NOT \'DRAFT\' BEGIN SELECT RAISE (ABORT, \'CIVIL_DATE_IMMUTABLE\');END',
    'trg_civil_dates_no_delete',
  );
  late final Trigger trgDetailsUpdateCheck = Trigger(
    'CREATE TRIGGER trg_details_update_check BEFORE UPDATE ON transaction_details WHEN NEW.transaction_id IS NOT OLD.transaction_id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.refund_of IS NOT OLD.refund_of OR NEW.corrects IS NOT OLD.corrects OR (SELECT status FROM transactions WHERE id = OLD.transaction_id) <> \'POSTED\' OR(NEW.category_kind = \'INCOME\' AND (SELECT kind FROM transactions WHERE id = NEW.transaction_id) <> \'INCOME\')OR(NEW.category_kind = \'EXPENSE\' AND (SELECT kind FROM transactions WHERE id = NEW.transaction_id) NOT IN (\'EXPENSE\', \'EXPENSE_REFUND\'))BEGIN SELECT RAISE (ABORT, \'DETAILS_IMMUTABLE\');END',
    'trg_details_update_check',
  );
  late final Trigger trgDetailsAuditCategory = Trigger(
    'CREATE TRIGGER trg_details_audit_category AFTER UPDATE OF category_id ON transaction_details WHEN NEW.category_id IS NOT OLD.category_id BEGIN INSERT INTO transaction_metadata_changes (owner_id, transaction_id, field, old_value, new_value, changed_at) VALUES (NEW.owner_id, NEW.transaction_id, \'CATEGORY\', OLD.category_id, NEW.category_id, unixepoch() * 1000);END',
    'trg_details_audit_category',
  );
  late final Trigger trgDetailsAuditNote = Trigger(
    'CREATE TRIGGER trg_details_audit_note AFTER UPDATE OF note ON transaction_details WHEN NEW.note IS NOT OLD.note BEGIN INSERT INTO transaction_metadata_changes (owner_id, transaction_id, field, old_value, new_value, changed_at) VALUES (NEW.owner_id, NEW.transaction_id, \'NOTE\', OLD.note, NEW.note, unixepoch() * 1000);END',
    'trg_details_audit_note',
  );
  late final Trigger trgMetadataChangesNoUpdate = Trigger(
    'CREATE TRIGGER trg_metadata_changes_no_update BEFORE UPDATE ON transaction_metadata_changes BEGIN SELECT RAISE (ABORT, \'METADATA_HISTORY_IMMUTABLE\');END',
    'trg_metadata_changes_no_update',
  );
  late final Trigger trgMetadataChangesNoDelete = Trigger(
    'CREATE TRIGGER trg_metadata_changes_no_delete BEFORE DELETE ON transaction_metadata_changes BEGIN SELECT RAISE (ABORT, \'METADATA_HISTORY_IMMUTABLE\');END',
    'trg_metadata_changes_no_delete',
  );
  late final Trigger trgDetailsNoDelete = Trigger(
    'CREATE TRIGGER trg_details_no_delete BEFORE DELETE ON transaction_details BEGIN SELECT RAISE (ABORT, \'DETAILS_IMMUTABLE\');END',
    'trg_details_no_delete',
  );
  late final JournalEntries journalEntries = JournalEntries(this);
  late final Postings postings = Postings(this);
  late final Trigger trgDetailsInsertCheck = Trigger(
    'CREATE TRIGGER trg_details_insert_check BEFORE INSERT ON transaction_details BEGIN SELECT RAISE (ABORT, \'DETAILS_INVALID\') WHERE (SELECT status FROM transactions WHERE id = NEW.transaction_id) NOT IN (\'POSTED\') OR(NEW.category_kind = \'INCOME\' AND (SELECT kind FROM transactions WHERE id = NEW.transaction_id) <> \'INCOME\')OR(NEW.category_kind = \'EXPENSE\' AND (SELECT kind FROM transactions WHERE id = NEW.transaction_id) NOT IN (\'EXPENSE\', \'EXPENSE_REFUND\'))OR((NEW.refund_of IS NOT NULL)<>((SELECT kind FROM transactions WHERE id = NEW.transaction_id) = \'EXPENSE_REFUND\'));SELECT RAISE (ABORT, \'REFUND_TARGET_INVALID\') WHERE NEW.refund_of IS NOT NULL AND NOT EXISTS (SELECT 1 FROM transactions AS t WHERE t.id = NEW.refund_of AND t.kind = \'EXPENSE\' AND t.status = \'POSTED\');SELECT RAISE (ABORT, \'REFUND_EXCEEDS_REMAINING\') WHERE NEW.refund_of IS NOT NULL AND((SELECT coalesce(sum(p.amount_minor), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN transactions AS t ON t.id = e.transaction_id JOIN accounts AS a ON a.id = p.account_id WHERE a.function = \'GENERAL_EXPENSE\' AND p.side = \'CREDIT\' AND t.status = \'POSTED\' AND t.kind = \'EXPENSE_REFUND\' AND(t.id = NEW.transaction_id OR t.id IN (SELECT d.transaction_id FROM transaction_details AS d WHERE d.refund_of = NEW.refund_of))) > (SELECT coalesce(sum(p.amount_minor), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.refund_of AND a.function = \'GENERAL_EXPENSE\' AND p.side = \'DEBIT\'));END',
    'trg_details_insert_check',
  );
  late final Trigger trgTransactionsRefundedNotReversible = Trigger(
    'CREATE TRIGGER trg_transactions_refunded_not_reversible BEFORE UPDATE OF status ON transactions WHEN NEW.status = \'REVERSED\' AND OLD.kind = \'EXPENSE\' AND EXISTS (SELECT 1 FROM transaction_details AS d JOIN transactions AS r ON r.id = d.transaction_id WHERE d.refund_of = OLD.id AND r.status = \'POSTED\') BEGIN SELECT RAISE (ABORT, \'HAS_ACTIVE_REFUNDS\');END',
    'trg_transactions_refunded_not_reversible',
  );
  late final Index uqAccountsWalletRef = Index(
    'uq_accounts_wallet_ref',
    'CREATE UNIQUE INDEX uq_accounts_wallet_ref ON accounts (id, owner_id, currency, function)',
  );
  late final Index idxWalletsOwner = Index(
    'idx_wallets_owner',
    'CREATE INDEX idx_wallets_owner ON wallets (owner_id, created_at)',
  );
  late final AccessInstruments accessInstruments = AccessInstruments(this);
  late final Index idxInstrumentsWallet = Index(
    'idx_instruments_wallet',
    'CREATE INDEX idx_instruments_wallet ON access_instruments (wallet_id, status)',
  );
  late final WalletStatusEvents walletStatusEvents = WalletStatusEvents(this);
  late final Index idxWalletEvents = Index(
    'idx_wallet_events',
    'CREATE INDEX idx_wallet_events ON wallet_status_events (wallet_id, occurred_at)',
  );
  late final Reconciliations reconciliations = Reconciliations(this);
  late final Index idxReconciliationsWallet = Index(
    'idx_reconciliations_wallet',
    'CREATE INDEX idx_reconciliations_wallet ON reconciliations (wallet_id, checked_at)',
  );
  late final CommandReceipts commandReceipts = CommandReceipts(this);
  late final Trigger trgPostingsAccountActive = Trigger(
    'CREATE TRIGGER trg_postings_account_active BEFORE INSERT ON postings WHEN (SELECT archived_at FROM accounts WHERE id = NEW.account_id) IS NOT NULL BEGIN SELECT RAISE (ABORT, \'ACCOUNT_ARCHIVED\');END',
    'trg_postings_account_active',
  );
  late final Trigger trgAccountsWalletArchiveZero = Trigger(
    'CREATE TRIGGER trg_accounts_wallet_archive_zero BEFORE UPDATE OF archived_at ON accounts WHEN NEW.archived_at IS NOT NULL AND OLD.archived_at IS NULL AND OLD.function = \'WALLET\' AND (SELECT coalesce(sum(CASE p.side WHEN \'DEBIT\' THEN p.amount_minor END), 0) - coalesce(sum(CASE p.side WHEN \'CREDIT\' THEN p.amount_minor END), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN transactions AS t ON t.id = e.transaction_id WHERE p.account_id = OLD.id AND t.status IN (\'POSTED\', \'REVERSED\')) <> 0 BEGIN SELECT RAISE (ABORT, \'BALANCE_NOT_ZERO\');END',
    'trg_accounts_wallet_archive_zero',
  );
  late final Trigger trgTransactionsOpeningCheck = Trigger(
    'CREATE TRIGGER trg_transactions_opening_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = \'POSTED\' AND OLD.status <> \'POSTED\' AND NEW.kind = \'OPENING_BALANCE\' BEGIN SELECT RAISE (ABORT, \'OPENING_INVALID\') WHERE (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) <> 2 OR NOT EXISTS (SELECT 1 FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.id AND p.side = \'DEBIT\' AND a.function = \'WALLET\') OR NOT EXISTS (SELECT 1 FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.id AND p.side = \'CREDIT\' AND a.function = \'OPENING_EQUITY\');SELECT RAISE (ABORT, \'OPENING_ALREADY_EXISTS\') WHERE EXISTS (SELECT 1 FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id JOIN accounts AS a ON a.id = p.account_id WHERE e.transaction_id = NEW.id AND a.function = \'WALLET\' AND EXISTS (SELECT 1 FROM postings AS p2 JOIN journal_entries AS e2 ON e2.id = p2.entry_id JOIN transactions AS t2 ON t2.id = e2.transaction_id WHERE p2.account_id = p.account_id AND t2.kind = \'OPENING_BALANCE\' AND t2.status = \'POSTED\' AND t2.id <> NEW.id));END',
    'trg_transactions_opening_check',
  );
  late final Trigger trgWalletsStructureImmutable = Trigger(
    'CREATE TRIGGER trg_wallets_structure_immutable BEFORE UPDATE ON wallets WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.account_id IS NOT OLD.account_id OR NEW.currency IS NOT OLD.currency OR NEW.account_function IS NOT OLD.account_function OR NEW.type IS NOT OLD.type OR NEW.balance_policy IS NOT OLD.balance_policy OR NEW.created_at IS NOT OLD.created_at BEGIN SELECT RAISE (ABORT, \'WALLET_IMMUTABLE\');END',
    'trg_wallets_structure_immutable',
  );
  late final Trigger trgWalletsNoDelete = Trigger(
    'CREATE TRIGGER trg_wallets_no_delete BEFORE DELETE ON wallets BEGIN SELECT RAISE (ABORT, \'WALLET_IMMUTABLE\');END',
    'trg_wallets_no_delete',
  );
  late final Trigger trgInstrumentsInsertActive = Trigger(
    'CREATE TRIGGER trg_instruments_insert_active BEFORE INSERT ON access_instruments WHEN NEW.status <> \'ACTIVE\' OR (SELECT a.archived_at FROM wallets AS w JOIN accounts AS a ON a.id = w.account_id WHERE w.id = NEW.wallet_id) IS NOT NULL BEGIN SELECT RAISE (ABORT, \'INSTRUMENT_INVALID\');END',
    'trg_instruments_insert_active',
  );
  late final Trigger trgInstrumentsUpdate = Trigger(
    'CREATE TRIGGER trg_instruments_update BEFORE UPDATE ON access_instruments WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.wallet_id IS NOT OLD.wallet_id OR NEW.kind IS NOT OLD.kind OR NEW.label IS NOT OLD.label OR NEW.created_at IS NOT OLD.created_at OR NOT(OLD.status = \'ACTIVE\' AND NEW.status = \'DEACTIVATED\')BEGIN SELECT RAISE (ABORT, \'INSTRUMENT_IMMUTABLE\');END',
    'trg_instruments_update',
  );
  late final Trigger trgInstrumentsNoDelete = Trigger(
    'CREATE TRIGGER trg_instruments_no_delete BEFORE DELETE ON access_instruments BEGIN SELECT RAISE (ABORT, \'INSTRUMENT_IMMUTABLE\');END',
    'trg_instruments_no_delete',
  );
  late final Trigger trgWalletEventsNoUpdate = Trigger(
    'CREATE TRIGGER trg_wallet_events_no_update BEFORE UPDATE ON wallet_status_events BEGIN SELECT RAISE (ABORT, \'EVENT_IMMUTABLE\');END',
    'trg_wallet_events_no_update',
  );
  late final Trigger trgWalletEventsNoDelete = Trigger(
    'CREATE TRIGGER trg_wallet_events_no_delete BEFORE DELETE ON wallet_status_events BEGIN SELECT RAISE (ABORT, \'EVENT_IMMUTABLE\');END',
    'trg_wallet_events_no_delete',
  );
  late final Trigger trgReconciliationsInsert = Trigger(
    'CREATE TRIGGER trg_reconciliations_insert BEFORE INSERT ON reconciliations WHEN NEW.status = \'ADJUSTED\' BEGIN SELECT RAISE (ABORT, \'RECONCILIATION_INVALID\');END',
    'trg_reconciliations_insert',
  );
  late final Trigger trgReconciliationsUpdate = Trigger(
    'CREATE TRIGGER trg_reconciliations_update BEFORE UPDATE ON reconciliations WHEN NOT(OLD.status = \'DIFFERENCE\' AND NEW.status = \'ADJUSTED\')OR NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.wallet_id IS NOT OLD.wallet_id OR NEW.observed_minor IS NOT OLD.observed_minor OR NEW.expected_minor IS NOT OLD.expected_minor OR NEW.ledger_marker IS NOT OLD.ledger_marker OR NEW.checked_at IS NOT OLD.checked_at OR NOT EXISTS (SELECT 1 FROM transactions AS t WHERE t.id = NEW.adjustment_transaction_id AND t.kind = \'RECONCILIATION_ADJUSTMENT\' AND t.status = \'POSTED\') BEGIN SELECT RAISE (ABORT, \'RECONCILIATION_IMMUTABLE\');END',
    'trg_reconciliations_update',
  );
  late final Trigger trgReconciliationsNoDelete = Trigger(
    'CREATE TRIGGER trg_reconciliations_no_delete BEFORE DELETE ON reconciliations BEGIN SELECT RAISE (ABORT, \'RECONCILIATION_IMMUTABLE\');END',
    'trg_reconciliations_no_delete',
  );
  late final Trigger trgReceiptsNoUpdate = Trigger(
    'CREATE TRIGGER trg_receipts_no_update BEFORE UPDATE ON command_receipts BEGIN SELECT RAISE (ABORT, \'RECEIPT_IMMUTABLE\');END',
    'trg_receipts_no_update',
  );
  late final Trigger trgReceiptsNoDelete = Trigger(
    'CREATE TRIGGER trg_receipts_no_delete BEFORE DELETE ON command_receipts BEGIN SELECT RAISE (ABORT, \'RECEIPT_IMMUTABLE\');END',
    'trg_receipts_no_delete',
  );
  late final Index idxAccountsOwner = Index(
    'idx_accounts_owner',
    'CREATE INDEX idx_accounts_owner ON accounts (owner_id, family, function)',
  );
  late final Index uqAccountsGeneric = Index(
    'uq_accounts_generic',
    'CREATE UNIQUE INDEX uq_accounts_generic ON accounts (owner_id, function, currency) WHERE function IN (\'GENERAL_INCOME\', \'GENERAL_EXPENSE\', \'FEES\', \'OPENING_EQUITY\', \'RECONCILIATION_GAIN\', \'RECONCILIATION_LOSS\')',
  );
  late final Index idxTransactionsOwner = Index(
    'idx_transactions_owner',
    'CREATE INDEX idx_transactions_owner ON transactions (owner_id, status, occurred_at)',
  );
  late final Index idxPostingsAccount = Index(
    'idx_postings_account',
    'CREATE INDEX idx_postings_account ON postings (account_id, entry_id)',
  );
  late final Trigger trgAccountFunctionsNoUpdate = Trigger(
    'CREATE TRIGGER trg_account_functions_no_update BEFORE UPDATE ON account_functions BEGIN SELECT RAISE (ABORT, \'REFERENCE_DATA_IMMUTABLE\');END',
    'trg_account_functions_no_update',
  );
  late final Trigger trgAccountFunctionsNoDelete = Trigger(
    'CREATE TRIGGER trg_account_functions_no_delete BEFORE DELETE ON account_functions BEGIN SELECT RAISE (ABORT, \'REFERENCE_DATA_IMMUTABLE\');END',
    'trg_account_functions_no_delete',
  );
  late final Trigger trgTransactionKindsNoUpdate = Trigger(
    'CREATE TRIGGER trg_transaction_kinds_no_update BEFORE UPDATE ON transaction_kinds BEGIN SELECT RAISE (ABORT, \'REFERENCE_DATA_IMMUTABLE\');END',
    'trg_transaction_kinds_no_update',
  );
  late final Trigger trgTransactionKindsNoDelete = Trigger(
    'CREATE TRIGGER trg_transaction_kinds_no_delete BEFORE DELETE ON transaction_kinds BEGIN SELECT RAISE (ABORT, \'REFERENCE_DATA_IMMUTABLE\');END',
    'trg_transaction_kinds_no_delete',
  );
  late final Trigger trgUsersNoUpdateId = Trigger(
    'CREATE TRIGGER trg_users_no_update_id BEFORE UPDATE OF id ON users BEGIN SELECT RAISE (ABORT, \'USER_ID_IMMUTABLE\');END',
    'trg_users_no_update_id',
  );
  late final Trigger trgAccountsIdentityImmutable = Trigger(
    'CREATE TRIGGER trg_accounts_identity_immutable BEFORE UPDATE OF id, owner_id ON accounts WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id BEGIN SELECT RAISE (ABORT, \'ACCOUNT_IDENTITY_IMMUTABLE\');END',
    'trg_accounts_identity_immutable',
  );
  late final Trigger trgAccountsUsedStructureImmutable = Trigger(
    'CREATE TRIGGER trg_accounts_used_structure_immutable BEFORE UPDATE OF family, function, currency ON accounts WHEN(NEW.family IS NOT OLD.family OR NEW.function IS NOT OLD.function OR NEW.currency IS NOT OLD.currency)AND EXISTS (SELECT 1 FROM postings WHERE account_id = OLD.id) BEGIN SELECT RAISE (ABORT, \'ACCOUNT_IN_USE\');END',
    'trg_accounts_used_structure_immutable',
  );
  late final Trigger trgAccountsUsedNoDelete = Trigger(
    'CREATE TRIGGER trg_accounts_used_no_delete BEFORE DELETE ON accounts WHEN EXISTS (SELECT 1 FROM postings WHERE account_id = OLD.id) BEGIN SELECT RAISE (ABORT, \'ACCOUNT_IN_USE\');END',
    'trg_accounts_used_no_delete',
  );
  late final Trigger trgTransactionsInsertDraft = Trigger(
    'CREATE TRIGGER trg_transactions_insert_draft BEFORE INSERT ON transactions WHEN NEW.status <> \'DRAFT\' BEGIN SELECT RAISE (ABORT, \'TRANSACTION_MUST_START_AS_DRAFT\');END',
    'trg_transactions_insert_draft',
  );
  late final Trigger trgTransactionsImmutableColumns = Trigger(
    'CREATE TRIGGER trg_transactions_immutable_columns BEFORE UPDATE ON transactions WHEN NEW.id IS NOT OLD.id OR NEW.owner_id IS NOT OLD.owner_id OR NEW.kind IS NOT OLD.kind OR NEW.idempotency_key IS NOT OLD.idempotency_key OR NEW.payload_hash IS NOT OLD.payload_hash OR NEW.occurred_at IS NOT OLD.occurred_at OR NEW.recorded_at IS NOT OLD.recorded_at OR NEW.reversal_of IS NOT OLD.reversal_of OR(OLD.posted_at IS NOT NULL AND NEW.posted_at IS NOT OLD.posted_at)BEGIN SELECT RAISE (ABORT, \'TRANSACTION_IMMUTABLE\');END',
    'trg_transactions_immutable_columns',
  );
  late final Trigger trgTransactionsStatusTransition = Trigger(
    'CREATE TRIGGER trg_transactions_status_transition BEFORE UPDATE OF status ON transactions WHEN NEW.status IS NOT OLD.status AND NOT((OLD.status = \'DRAFT\' AND NEW.status IN (\'PENDING_CONFIRMATION\', \'POSTED\', \'CANCELLED\'))OR(OLD.status = \'PENDING_CONFIRMATION\' AND NEW.status IN (\'POSTED\', \'REJECTED\', \'CANCELLED\'))OR(OLD.status = \'POSTED\' AND NEW.status = \'REVERSED\'))BEGIN SELECT RAISE (ABORT, \'INVALID_STATUS_TRANSITION\');END',
    'trg_transactions_status_transition',
  );
  late final Trigger trgTransactionsPostCheck = Trigger(
    'CREATE TRIGGER trg_transactions_post_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = \'POSTED\' AND OLD.status <> \'POSTED\' BEGIN SELECT RAISE (ABORT, \'ENTRY_REQUIRED\') WHERE (SELECT requires_entry FROM transaction_kinds WHERE code = NEW.kind) = 1 AND NOT EXISTS (SELECT 1 FROM journal_entries WHERE transaction_id = NEW.id);SELECT RAISE (ABORT, \'ENTRY_TOO_FEW_POSTINGS\') WHERE EXISTS (SELECT 1 FROM journal_entries WHERE transaction_id = NEW.id) AND (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) < 2;SELECT RAISE (ABORT, \'ENTRY_UNBALANCED\') WHERE (SELECT coalesce(sum(CASE p.side WHEN \'DEBIT\' THEN p.amount_minor ELSE -p.amount_minor END), 0) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) <> 0;END',
    'trg_transactions_post_check',
  );
  late final Trigger trgTransactionsReversalCheck = Trigger(
    'CREATE TRIGGER trg_transactions_reversal_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = \'POSTED\' AND OLD.status <> \'POSTED\' AND NEW.kind = \'REVERSAL\' BEGIN SELECT RAISE (ABORT, \'REVERSAL_TARGET_INVALID\') WHERE NOT EXISTS (SELECT 1 FROM transactions AS o WHERE o.id = NEW.reversal_of AND o.status = \'POSTED\' AND o.kind <> \'REVERSAL\');SELECT RAISE (ABORT, \'REVERSAL_MISMATCH\') WHERE (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.reversal_of) <> (SELECT count(*) FROM postings AS p JOIN journal_entries AS e ON e.id = p.entry_id WHERE e.transaction_id = NEW.id) OR EXISTS (SELECT 1 FROM postings AS op JOIN journal_entries AS oe ON oe.id = op.entry_id WHERE oe.transaction_id = NEW.reversal_of AND NOT EXISTS (SELECT 1 FROM postings AS rp JOIN journal_entries AS re ON re.id = rp.entry_id WHERE re.transaction_id = NEW.id AND rp.line_no = op.line_no AND rp.account_id = op.account_id AND rp.amount_minor = op.amount_minor AND rp.side <> op.side));END',
    'trg_transactions_reversal_check',
  );
  late final Trigger trgTransactionsReversedCheck = Trigger(
    'CREATE TRIGGER trg_transactions_reversed_check BEFORE UPDATE OF status ON transactions WHEN NEW.status = \'REVERSED\' AND OLD.status <> \'REVERSED\' BEGIN SELECT RAISE (ABORT, \'REVERSAL_NOT_POSTED\') WHERE NOT EXISTS (SELECT 1 FROM transactions AS r WHERE r.reversal_of = OLD.id AND r.status = \'POSTED\');END',
    'trg_transactions_reversed_check',
  );
  late final Trigger trgTransactionsNoDelete = Trigger(
    'CREATE TRIGGER trg_transactions_no_delete BEFORE DELETE ON transactions WHEN OLD.status <> \'DRAFT\' BEGIN SELECT RAISE (ABORT, \'TRANSACTION_NOT_DRAFT\');END',
    'trg_transactions_no_delete',
  );
  late final Trigger trgEntriesInsertDraftOnly = Trigger(
    'CREATE TRIGGER trg_entries_insert_draft_only BEFORE INSERT ON journal_entries WHEN (SELECT status FROM transactions WHERE id = NEW.transaction_id) IS NOT \'DRAFT\' BEGIN SELECT RAISE (ABORT, \'TRANSACTION_NOT_DRAFT\');END',
    'trg_entries_insert_draft_only',
  );
  late final Trigger trgEntriesNoUpdate = Trigger(
    'CREATE TRIGGER trg_entries_no_update BEFORE UPDATE ON journal_entries BEGIN SELECT RAISE (ABORT, \'ENTRY_IMMUTABLE\');END',
    'trg_entries_no_update',
  );
  late final Trigger trgEntriesDeleteDraftOnly = Trigger(
    'CREATE TRIGGER trg_entries_delete_draft_only BEFORE DELETE ON journal_entries WHEN (SELECT status FROM transactions WHERE id = OLD.transaction_id) IS NOT \'DRAFT\' BEGIN SELECT RAISE (ABORT, \'TRANSACTION_NOT_DRAFT\');END',
    'trg_entries_delete_draft_only',
  );
  late final Trigger trgPostingsInsertDraftOnly = Trigger(
    'CREATE TRIGGER trg_postings_insert_draft_only BEFORE INSERT ON postings WHEN (SELECT t.status FROM journal_entries AS e JOIN transactions AS t ON t.id = e.transaction_id WHERE e.id = NEW.entry_id) IS NOT \'DRAFT\' BEGIN SELECT RAISE (ABORT, \'TRANSACTION_NOT_DRAFT\');END',
    'trg_postings_insert_draft_only',
  );
  late final Trigger trgPostingsNoUpdate = Trigger(
    'CREATE TRIGGER trg_postings_no_update BEFORE UPDATE ON postings BEGIN SELECT RAISE (ABORT, \'POSTING_IMMUTABLE\');END',
    'trg_postings_no_update',
  );
  late final Trigger trgPostingsDeleteDraftOnly = Trigger(
    'CREATE TRIGGER trg_postings_delete_draft_only BEFORE DELETE ON postings WHEN (SELECT t.status FROM journal_entries AS e JOIN transactions AS t ON t.id = e.transaction_id WHERE e.id = OLD.entry_id) IS NOT \'DRAFT\' BEGIN SELECT RAISE (ABORT, \'TRANSACTION_NOT_DRAFT\');END',
    'trg_postings_delete_draft_only',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    transactionKinds,
    transactions,
    allocationPolicies,
    budgetMovements,
    allocationAlternatives,
    ownerProfiles,
    trgAlternativesInsert,
    trgAlternativesNoUpdate,
    trgAlternativesNoDelete,
    categories,
    categoryEssentials,
    cyclePlans,
    envelopes,
    cyclePlanLines,
    uqPlanLinesEnvelope,
    uqPlanLinesCategory,
    alertThresholds,
    trgCategoryEssentialsIdentity,
    trgCategoryEssentialsNoDelete,
    trgCyclePlansNoUpdate,
    trgCyclePlansNoDelete,
    trgPlanLinesNoUpdate,
    trgPlanLinesNoDelete,
    trgAlertThresholdsNoUpdate,
    trgAlertThresholdsNoDelete,
    accountFunctions,
    accounts,
    wallets,
    walletLabelChanges,
    idxWalletLabelChanges,
    backupEvents,
    trgWalletLabelChangesInsert,
    trgWalletLabelChangesNoUpdate,
    trgWalletLabelChangesNoDelete,
    trgWalletsLabelTracked,
    trgBackupEventsNoUpdate,
    trgBackupEventsNoDelete,
    cycleSettings,
    envelopeCarryRules,
    cycleClosures,
    cycleClosureLines,
    closureMovements,
    derogations,
    trgCycleSettingsImmutable,
    trgCycleSettingsNoDelete,
    trgCarryRulesImmutable,
    trgCarryRulesNoDelete,
    trgClosuresImmutable,
    trgClosuresNoDelete,
    trgClosuresInOrder,
    trgClosureLinesImmutable,
    trgClosureLinesNoDelete,
    trgClosureMovementsImmutable,
    trgClosureMovementsNoDelete,
    trgDerogationsImmutable,
    trgDerogationsNoDelete,
    uqEnvelopesMainCode,
    uqPoliciesActive,
    allocationRules,
    budgetLines,
    idxBudgetLinesPosition,
    idxBudgetLinesEnvelope,
    allocationResiduals,
    trgEnvelopesParentSavings,
    trgEnvelopesUpdate,
    trgEnvelopesNoDelete,
    trgPoliciesUpdate,
    trgPoliciesNoDelete,
    trgRulesInsert,
    trgRulesNoUpdate,
    trgRulesNoDelete,
    trgMovementsPolicyCheck,
    trgMovementsNoUpdate,
    trgMovementsNoDelete,
    trgLinesNoUpdate,
    trgLinesNoDelete,
    trgResidualsNoUpdate,
    trgResidualsNoDelete,
    appSettings,
    recoveryKeys,
    uqRecoveryKeysActive,
    trgRecoveryKeysUpdate,
    trgRecoveryKeysNoDelete,
    uqCategoriesActiveLabel,
    transactionCivilDates,
    idxCivilDatesOwner,
    transactionDetails,
    transactionMetadataChanges,
    idxMetadataChangesTx,
    idxDetailsCategory,
    idxDetailsRefundOf,
    idxTransactionsHistory,
    trgCategoriesImmutable,
    trgCategoriesNoDelete,
    trgCivilDatesNoUpdate,
    trgCivilDatesNoDelete,
    trgDetailsUpdateCheck,
    trgDetailsAuditCategory,
    trgDetailsAuditNote,
    trgMetadataChangesNoUpdate,
    trgMetadataChangesNoDelete,
    trgDetailsNoDelete,
    journalEntries,
    postings,
    trgDetailsInsertCheck,
    trgTransactionsRefundedNotReversible,
    uqAccountsWalletRef,
    idxWalletsOwner,
    accessInstruments,
    idxInstrumentsWallet,
    walletStatusEvents,
    idxWalletEvents,
    reconciliations,
    idxReconciliationsWallet,
    commandReceipts,
    trgPostingsAccountActive,
    trgAccountsWalletArchiveZero,
    trgTransactionsOpeningCheck,
    trgWalletsStructureImmutable,
    trgWalletsNoDelete,
    trgInstrumentsInsertActive,
    trgInstrumentsUpdate,
    trgInstrumentsNoDelete,
    trgWalletEventsNoUpdate,
    trgWalletEventsNoDelete,
    trgReconciliationsInsert,
    trgReconciliationsUpdate,
    trgReconciliationsNoDelete,
    trgReceiptsNoUpdate,
    trgReceiptsNoDelete,
    idxAccountsOwner,
    uqAccountsGeneric,
    idxTransactionsOwner,
    idxPostingsAccount,
    trgAccountFunctionsNoUpdate,
    trgAccountFunctionsNoDelete,
    trgTransactionKindsNoUpdate,
    trgTransactionKindsNoDelete,
    trgUsersNoUpdateId,
    trgAccountsIdentityImmutable,
    trgAccountsUsedStructureImmutable,
    trgAccountsUsedNoDelete,
    trgTransactionsInsertDraft,
    trgTransactionsImmutableColumns,
    trgTransactionsStatusTransition,
    trgTransactionsPostCheck,
    trgTransactionsReversalCheck,
    trgTransactionsReversedCheck,
    trgTransactionsNoDelete,
    trgEntriesInsertDraftOnly,
    trgEntriesNoUpdate,
    trgEntriesDeleteDraftOnly,
    trgPostingsInsertDraftOnly,
    trgPostingsNoUpdate,
    trgPostingsDeleteDraftOnly,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_alternatives',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_alternatives',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_alternatives',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'category_essentials',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'category_essentials',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_plans',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_plan_lines',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_plan_lines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'alert_thresholds',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'alert_thresholds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wallet_label_changes',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wallet_label_changes',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wallet_label_changes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wallets',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'backup_events',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'backup_events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_settings',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_settings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'envelope_carry_rules',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'envelope_carry_rules',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_closures',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_closures',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_closures',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_closure_lines',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycle_closure_lines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'closure_movements',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'closure_movements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'derogations',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'derogations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'envelopes',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'envelopes',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'envelopes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_policies',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_policies',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_rules',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_rules',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_rules',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budget_movements',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budget_movements',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budget_movements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budget_lines',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'budget_lines',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_residuals',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'allocation_residuals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recovery_keys',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recovery_keys',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_civil_dates',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_civil_dates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_details',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_details',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('transaction_metadata_changes', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_details',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [
        TableUpdate('transaction_metadata_changes', kind: UpdateKind.insert),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_metadata_changes',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_metadata_changes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_details',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_details',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'postings',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wallets',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wallets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'access_instruments',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'access_instruments',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'access_instruments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wallet_status_events',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wallet_status_events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reconciliations',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reconciliations',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reconciliations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'command_receipts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'command_receipts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'account_functions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'account_functions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_kinds',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transaction_kinds',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'transactions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journal_entries',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journal_entries',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journal_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'postings',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'postings',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'postings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
  ]);
}

typedef $UsersCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required int createdAt,
  Value<int> rowid,
});
typedef $UsersUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $UsersReferences
    extends BaseReferences<_$AppDatabase, Users, UserRow> {
  $UsersReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Transactions, List<TransactionRow>>
  _transactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: 'users__id__transactions__owner_id',
  );

  $TransactionsProcessedTableManager get transactionsRefs {
    final manager = $TransactionsTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<AllocationPolicies, List<AllocationPolicyRow>>
  _allocationPoliciesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.allocationPolicies,
        aliasName: 'users__id__allocation_policies__owner_id',
      );

  $AllocationPoliciesProcessedTableManager get allocationPoliciesRefs {
    final manager = $AllocationPoliciesTableManager(
      $_db,
      $_db.allocationPolicies,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _allocationPoliciesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<BudgetMovements, List<BudgetMovementRow>>
  _budgetMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.budgetMovements,
    aliasName: 'users__id__budget_movements__owner_id',
  );

  $BudgetMovementsProcessedTableManager get budgetMovementsRefs {
    final manager = $BudgetMovementsTableManager(
      $_db,
      $_db.budgetMovements,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _budgetMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<OwnerProfiles, List<OwnerProfileRow>>
  _ownerProfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ownerProfiles,
    aliasName: 'users__id__owner_profiles__owner_id',
  );

  $OwnerProfilesProcessedTableManager get ownerProfilesRefs {
    final manager = $OwnerProfilesTableManager(
      $_db,
      $_db.ownerProfiles,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ownerProfilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Categories, List<CategoryRow>>
  _categoriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.categories,
    aliasName: 'users__id__categories__owner_id',
  );

  $CategoriesProcessedTableManager get categoriesRefs {
    final manager = $CategoriesTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_categoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CyclePlans, List<CyclePlanRow>>
  _cyclePlansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cyclePlans,
    aliasName: 'users__id__cycle_plans__owner_id',
  );

  $CyclePlansProcessedTableManager get cyclePlansRefs {
    final manager = $CyclePlansTableManager(
      $_db,
      $_db.cyclePlans,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cyclePlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Envelopes, List<EnvelopeRow>> _envelopesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.envelopes,
    aliasName: 'users__id__envelopes__owner_id',
  );

  $EnvelopesProcessedTableManager get envelopesRefs {
    final manager = $EnvelopesTableManager(
      $_db,
      $_db.envelopes,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_envelopesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<AlertThresholds, List<AlertThresholdRow>>
  _alertThresholdsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alertThresholds,
    aliasName: 'users__id__alert_thresholds__owner_id',
  );

  $AlertThresholdsProcessedTableManager get alertThresholdsRefs {
    final manager = $AlertThresholdsTableManager(
      $_db,
      $_db.alertThresholds,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _alertThresholdsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Accounts, List<AccountRow>> _accountsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.accounts,
    aliasName: 'users__id__accounts__owner_id',
  );

  $AccountsProcessedTableManager get accountsRefs {
    final manager = $AccountsTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_accountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Wallets, List<WalletRow>> _walletsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.wallets,
    aliasName: 'users__id__wallets__owner_id',
  );

  $WalletsProcessedTableManager get walletsRefs {
    final manager = $WalletsTableManager(
      $_db,
      $_db.wallets,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_walletsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CycleSettings, List<CycleSettingRow>>
  _cycleSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cycleSettings,
    aliasName: 'users__id__cycle_settings__owner_id',
  );

  $CycleSettingsProcessedTableManager get cycleSettingsRefs {
    final manager = $CycleSettingsTableManager(
      $_db,
      $_db.cycleSettings,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cycleSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CycleClosures, List<CycleClosureRow>>
  _cycleClosuresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cycleClosures,
    aliasName: 'users__id__cycle_closures__owner_id',
  );

  $CycleClosuresProcessedTableManager get cycleClosuresRefs {
    final manager = $CycleClosuresTableManager(
      $_db,
      $_db.cycleClosures,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cycleClosuresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Derogations, List<DerogationRow>>
  _derogationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.derogations,
    aliasName: 'users__id__derogations__owner_id',
  );

  $DerogationsProcessedTableManager get derogationsRefs {
    final manager = $DerogationsTableManager(
      $_db,
      $_db.derogations,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_derogationsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<CommandReceipts, List<CommandReceiptRow>>
  _commandReceiptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.commandReceipts,
    aliasName: 'users__id__command_receipts__owner_id',
  );

  $CommandReceiptsProcessedTableManager get commandReceiptsRefs {
    final manager = $CommandReceiptsTableManager(
      $_db,
      $_db.commandReceipts,
    ).filter((f) => f.ownerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _commandReceiptsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $UsersFilterComposer extends Composer<_$AppDatabase, Users> {
  $UsersFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionsRefs(
    Expression<bool> Function($TransactionsFilterComposer f) f,
  ) {
    final $TransactionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> allocationPoliciesRefs(
    Expression<bool> Function($AllocationPoliciesFilterComposer f) f,
  ) {
    final $AllocationPoliciesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocationPolicies,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AllocationPoliciesFilterComposer(
            $db: $db,
            $table: $db.allocationPolicies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> budgetMovementsRefs(
    Expression<bool> Function($BudgetMovementsFilterComposer f) f,
  ) {
    final $BudgetMovementsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetMovements,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BudgetMovementsFilterComposer(
            $db: $db,
            $table: $db.budgetMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ownerProfilesRefs(
    Expression<bool> Function($OwnerProfilesFilterComposer f) f,
  ) {
    final $OwnerProfilesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownerProfiles,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OwnerProfilesFilterComposer(
            $db: $db,
            $table: $db.ownerProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> categoriesRefs(
    Expression<bool> Function($CategoriesFilterComposer f) f,
  ) {
    final $CategoriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cyclePlansRefs(
    Expression<bool> Function($CyclePlansFilterComposer f) f,
  ) {
    final $CyclePlansFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cyclePlans,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CyclePlansFilterComposer(
            $db: $db,
            $table: $db.cyclePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> envelopesRefs(
    Expression<bool> Function($EnvelopesFilterComposer f) f,
  ) {
    final $EnvelopesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EnvelopesFilterComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alertThresholdsRefs(
    Expression<bool> Function($AlertThresholdsFilterComposer f) f,
  ) {
    final $AlertThresholdsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertThresholds,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AlertThresholdsFilterComposer(
            $db: $db,
            $table: $db.alertThresholds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> accountsRefs(
    Expression<bool> Function($AccountsFilterComposer f) f,
  ) {
    final $AccountsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> walletsRefs(
    Expression<bool> Function($WalletsFilterComposer f) f,
  ) {
    final $WalletsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $WalletsFilterComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cycleSettingsRefs(
    Expression<bool> Function($CycleSettingsFilterComposer f) f,
  ) {
    final $CycleSettingsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleSettings,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CycleSettingsFilterComposer(
            $db: $db,
            $table: $db.cycleSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cycleClosuresRefs(
    Expression<bool> Function($CycleClosuresFilterComposer f) f,
  ) {
    final $CycleClosuresFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleClosures,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CycleClosuresFilterComposer(
            $db: $db,
            $table: $db.cycleClosures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> derogationsRefs(
    Expression<bool> Function($DerogationsFilterComposer f) f,
  ) {
    final $DerogationsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.derogations,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DerogationsFilterComposer(
            $db: $db,
            $table: $db.derogations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> commandReceiptsRefs(
    Expression<bool> Function($CommandReceiptsFilterComposer f) f,
  ) {
    final $CommandReceiptsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CommandReceiptsFilterComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $UsersOrderingComposer extends Composer<_$AppDatabase, Users> {
  $UsersOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $UsersAnnotationComposer extends Composer<_$AppDatabase, Users> {
  $UsersAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($TransactionsAnnotationComposer a) f,
  ) {
    final $TransactionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> allocationPoliciesRefs<T extends Object>(
    Expression<T> Function($AllocationPoliciesAnnotationComposer a) f,
  ) {
    final $AllocationPoliciesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.allocationPolicies,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AllocationPoliciesAnnotationComposer(
            $db: $db,
            $table: $db.allocationPolicies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> budgetMovementsRefs<T extends Object>(
    Expression<T> Function($BudgetMovementsAnnotationComposer a) f,
  ) {
    final $BudgetMovementsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetMovements,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $BudgetMovementsAnnotationComposer(
            $db: $db,
            $table: $db.budgetMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> ownerProfilesRefs<T extends Object>(
    Expression<T> Function($OwnerProfilesAnnotationComposer a) f,
  ) {
    final $OwnerProfilesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ownerProfiles,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OwnerProfilesAnnotationComposer(
            $db: $db,
            $table: $db.ownerProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> categoriesRefs<T extends Object>(
    Expression<T> Function($CategoriesAnnotationComposer a) f,
  ) {
    final $CategoriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cyclePlansRefs<T extends Object>(
    Expression<T> Function($CyclePlansAnnotationComposer a) f,
  ) {
    final $CyclePlansAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cyclePlans,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CyclePlansAnnotationComposer(
            $db: $db,
            $table: $db.cyclePlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> envelopesRefs<T extends Object>(
    Expression<T> Function($EnvelopesAnnotationComposer a) f,
  ) {
    final $EnvelopesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.envelopes,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $EnvelopesAnnotationComposer(
            $db: $db,
            $table: $db.envelopes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alertThresholdsRefs<T extends Object>(
    Expression<T> Function($AlertThresholdsAnnotationComposer a) f,
  ) {
    final $AlertThresholdsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertThresholds,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AlertThresholdsAnnotationComposer(
            $db: $db,
            $table: $db.alertThresholds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> accountsRefs<T extends Object>(
    Expression<T> Function($AccountsAnnotationComposer a) f,
  ) {
    final $AccountsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $AccountsAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> walletsRefs<T extends Object>(
    Expression<T> Function($WalletsAnnotationComposer a) f,
  ) {
    final $WalletsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wallets,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $WalletsAnnotationComposer(
            $db: $db,
            $table: $db.wallets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cycleSettingsRefs<T extends Object>(
    Expression<T> Function($CycleSettingsAnnotationComposer a) f,
  ) {
    final $CycleSettingsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleSettings,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CycleSettingsAnnotationComposer(
            $db: $db,
            $table: $db.cycleSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cycleClosuresRefs<T extends Object>(
    Expression<T> Function($CycleClosuresAnnotationComposer a) f,
  ) {
    final $CycleClosuresAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleClosures,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CycleClosuresAnnotationComposer(
            $db: $db,
            $table: $db.cycleClosures,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> derogationsRefs<T extends Object>(
    Expression<T> Function($DerogationsAnnotationComposer a) f,
  ) {
    final $DerogationsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.derogations,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $DerogationsAnnotationComposer(
            $db: $db,
            $table: $db.derogations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> commandReceiptsRefs<T extends Object>(
    Expression<T> Function($CommandReceiptsAnnotationComposer a) f,
  ) {
    final $CommandReceiptsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.ownerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CommandReceiptsAnnotationComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $UsersTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Users,
          UserRow,
          $UsersFilterComposer,
          $UsersOrderingComposer,
          $UsersAnnotationComposer,
          $UsersCreateCompanionBuilder,
          $UsersUpdateCompanionBuilder,
          (UserRow, $UsersReferences),
          UserRow,
          PrefetchHooks Function({
            bool transactionsRefs,
            bool allocationPoliciesRefs,
            bool budgetMovementsRefs,
            bool ownerProfilesRefs,
            bool categoriesRefs,
            bool cyclePlansRefs,
            bool envelopesRefs,
            bool alertThresholdsRefs,
            bool accountsRefs,
            bool walletsRefs,
            bool cycleSettingsRefs,
            bool cycleClosuresRefs,
            bool derogationsRefs,
            bool commandReceiptsRefs,
          })
        > {
  $UsersTableManager(_$AppDatabase db, Users table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UsersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UsersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UsersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => UsersCompanion(id: id, createdAt: createdAt, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Users, UserRow>(table),
                  $UsersReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                transactionsRefs = false,
                allocationPoliciesRefs = false,
                budgetMovementsRefs = false,
                ownerProfilesRefs = false,
                categoriesRefs = false,
                cyclePlansRefs = false,
                envelopesRefs = false,
                alertThresholdsRefs = false,
                accountsRefs = false,
                walletsRefs = false,
                cycleSettingsRefs = false,
                cycleClosuresRefs = false,
                derogationsRefs = false,
                commandReceiptsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionsRefs) db.transactions,
                    if (allocationPoliciesRefs) db.allocationPolicies,
                    if (budgetMovementsRefs) db.budgetMovements,
                    if (ownerProfilesRefs) db.ownerProfiles,
                    if (categoriesRefs) db.categories,
                    if (cyclePlansRefs) db.cyclePlans,
                    if (envelopesRefs) db.envelopes,
                    if (alertThresholdsRefs) db.alertThresholds,
                    if (accountsRefs) db.accounts,
                    if (walletsRefs) db.wallets,
                    if (cycleSettingsRefs) db.cycleSettings,
                    if (cycleClosuresRefs) db.cycleClosures,
                    if (derogationsRefs) db.derogations,
                    if (commandReceiptsRefs) db.commandReceipts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          TransactionRow,
                          Transactions
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).transactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (allocationPoliciesRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          AllocationPolicyRow,
                          AllocationPolicies
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._allocationPoliciesRefsTable(db),
                          managerFromTypedResult: (p0) => $UsersReferences(
                            db,
                            table,
                            p0,
                          ).allocationPoliciesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (budgetMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          BudgetMovementRow,
                          BudgetMovements
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._budgetMovementsRefsTable(db),
                          managerFromTypedResult: (p0) => $UsersReferences(
                            db,
                            table,
                            p0,
                          ).budgetMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (ownerProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          OwnerProfileRow,
                          OwnerProfiles
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._ownerProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).ownerProfilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (categoriesRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          CategoryRow,
                          Categories
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._categoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).categoriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (cyclePlansRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          CyclePlanRow,
                          CyclePlans
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._cyclePlansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).cyclePlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (envelopesRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          EnvelopeRow,
                          Envelopes
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences._envelopesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).envelopesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (alertThresholdsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          AlertThresholdRow,
                          AlertThresholds
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._alertThresholdsRefsTable(db),
                          managerFromTypedResult: (p0) => $UsersReferences(
                            db,
                            table,
                            p0,
                          ).alertThresholdsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (accountsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          AccountRow,
                          Accounts
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences._accountsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).accountsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (walletsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          WalletRow,
                          Wallets
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences._walletsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).walletsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (cycleSettingsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          CycleSettingRow,
                          CycleSettings
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._cycleSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).cycleSettingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (cycleClosuresRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          CycleClosureRow,
                          CycleClosures
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._cycleClosuresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).cycleClosuresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (derogationsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          DerogationRow,
                          Derogations
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._derogationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $UsersReferences(db, table, p0).derogationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                      if (commandReceiptsRefs)
                        await $_getPrefetchedDataByColumns<
                          UserRow,
                          Users,
                          CommandReceiptRow,
                          CommandReceipts
                        >(
                          currentTable: table,
                          referencedTable: $UsersReferences
                              ._commandReceiptsRefsTable(db),
                          managerFromTypedResult: (p0) => $UsersReferences(
                            db,
                            table,
                            p0,
                          ).commandReceiptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'owner_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $UsersProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Users,
      UserRow,
      $UsersFilterComposer,
      $UsersOrderingComposer,
      $UsersAnnotationComposer,
      $UsersCreateCompanionBuilder,
      $UsersUpdateCompanionBuilder,
      (UserRow, $UsersReferences),
      UserRow,
      PrefetchHooks Function({
        bool transactionsRefs,
        bool allocationPoliciesRefs,
        bool budgetMovementsRefs,
        bool ownerProfilesRefs,
        bool categoriesRefs,
        bool cyclePlansRefs,
        bool envelopesRefs,
        bool alertThresholdsRefs,
        bool accountsRefs,
        bool walletsRefs,
        bool cycleSettingsRefs,
        bool cycleClosuresRefs,
        bool derogationsRefs,
        bool commandReceiptsRefs,
      })
    >;
typedef $TransactionKindsCreateCompanionBuilder =
    TransactionKindsCompanion Function({
      required String code,
      required int requiresEntry,
      Value<int> rowid,
    });
typedef $TransactionKindsUpdateCompanionBuilder =
    TransactionKindsCompanion Function({
      Value<String> code,
      Value<int> requiresEntry,
      Value<int> rowid,
    });

final class $TransactionKindsReferences
    extends
        BaseReferences<_$AppDatabase, TransactionKinds, TransactionKindRow> {
  $TransactionKindsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Transactions, List<TransactionRow>>
  _transactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: 'transaction_kinds__code__transactions__kind',
  );

  $TransactionsProcessedTableManager get transactionsRefs {
    final manager = $TransactionsTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.kind.code.sqlEquals($_itemColumn<String>('code')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $TransactionKindsFilterComposer
    extends Composer<_$AppDatabase, TransactionKinds> {
  $TransactionKindsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requiresEntry => $composableBuilder(
    column: $table.requiresEntry,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionsRefs(
    Expression<bool> Function($TransactionsFilterComposer f) f,
  ) {
    final $TransactionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.kind,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TransactionKindsOrderingComposer
    extends Composer<_$AppDatabase, TransactionKinds> {
  $TransactionKindsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requiresEntry => $composableBuilder(
    column: $table.requiresEntry,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TransactionKindsAnnotationComposer
    extends Composer<_$AppDatabase, TransactionKinds> {
  $TransactionKindsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get requiresEntry => $composableBuilder(
    column: $table.requiresEntry,
    builder: (column) => column,
  );

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($TransactionsAnnotationComposer a) f,
  ) {
    final $TransactionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.code,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.kind,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionsAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $TransactionKindsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TransactionKinds,
          TransactionKindRow,
          $TransactionKindsFilterComposer,
          $TransactionKindsOrderingComposer,
          $TransactionKindsAnnotationComposer,
          $TransactionKindsCreateCompanionBuilder,
          $TransactionKindsUpdateCompanionBuilder,
          (TransactionKindRow, $TransactionKindsReferences),
          TransactionKindRow,
          PrefetchHooks Function({bool transactionsRefs})
        > {
  $TransactionKindsTableManager(_$AppDatabase db, TransactionKinds table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionKindsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionKindsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransactionKindsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<int> requiresEntry = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionKindsCompanion(
                code: code,
                requiresEntry: requiresEntry,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required int requiresEntry,
                Value<int> rowid = const Value.absent(),
              }) => TransactionKindsCompanion.insert(
                code: code,
                requiresEntry: requiresEntry,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TransactionKinds, TransactionKindRow>(table),
                  $TransactionKindsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (transactionsRefs) db.transactions],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionsRefs)
                    await $_getPrefetchedDataByColumns<
                      TransactionKindRow,
                      TransactionKinds,
                      TransactionRow,
                      Transactions
                    >(
                      currentTable: table,
                      referencedTable: $TransactionKindsReferences
                          ._transactionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $TransactionKindsReferences(
                            db,
                            table,
                            p0,
                          ).transactionsRefs,
                      currentColumn: 'code',
                      referencedColumn: 'kind',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $TransactionKindsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      TransactionKinds,
      TransactionKindRow,
      $TransactionKindsFilterComposer,
      $TransactionKindsOrderingComposer,
      $TransactionKindsAnnotationComposer,
      $TransactionKindsCreateCompanionBuilder,
      $TransactionKindsUpdateCompanionBuilder,
      (TransactionKindRow, $TransactionKindsReferences),
      TransactionKindRow,
      PrefetchHooks Function({bool transactionsRefs})
    >;
typedef $TransactionsCreateCompanionBuilder = TransactionsCompanion Function({
  required String id,
  required String ownerId,
  required String kind,
  required String status,
  required String idempotencyKey,
  required String payloadHash,
  required int occurredAt,
  required int recordedAt,
  Value<int?> postedAt,
  Value<int?> reversedAt,
  Value<String?> reversalOf,
  Value<int> rowid,
});
typedef $TransactionsUpdateCompanionBuilder = TransactionsCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> kind,
  Value<String> status,
  Value<String> idempotencyKey,
  Value<String> payloadHash,
  Value<int> occurredAt,
  Value<int> recordedAt,
  Value<int?> postedAt,
  Value<int?> reversedAt,
  Value<String?> reversalOf,
  Value<int> rowid,
});

final class $TransactionsReferences
    extends BaseReferences<_$AppDatabase, Transactions, TransactionRow> {
  $TransactionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('transactions__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static TransactionKinds _kindTable(_$AppDatabase db) => db.transactionKinds
      .createAlias('transactions__kind__transaction_kinds__code');

  $TransactionKindsProcessedTableManager get kind {
    final $_column = $_itemColumn<String>('kind')!;

    final manager = $TransactionKindsTableManager(
      $_db,
      $_db.transactionKinds,
    ).filter((f) => f.code.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_kindTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $TransactionsFilterComposer
    extends Composer<_$AppDatabase, Transactions> {
  $TransactionsFilterComposer({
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

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get postedAt => $composableBuilder(
    column: $table.postedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversalOf => $composableBuilder(
    column: $table.reversalOf,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TransactionKindsFilterComposer get kind {
    final $TransactionKindsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kind,
      referencedTable: $db.transactionKinds,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionKindsFilterComposer(
            $db: $db,
            $table: $db.transactionKinds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionsOrderingComposer
    extends Composer<_$AppDatabase, Transactions> {
  $TransactionsOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get postedAt => $composableBuilder(
    column: $table.postedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversalOf => $composableBuilder(
    column: $table.reversalOf,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TransactionKindsOrderingComposer get kind {
    final $TransactionKindsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kind,
      referencedTable: $db.transactionKinds,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionKindsOrderingComposer(
            $db: $db,
            $table: $db.transactionKinds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionsAnnotationComposer
    extends Composer<_$AppDatabase, Transactions> {
  $TransactionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get postedAt =>
      $composableBuilder(column: $table.postedAt, builder: (column) => column);

  GeneratedColumn<int> get reversedAt => $composableBuilder(
    column: $table.reversedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reversalOf => $composableBuilder(
    column: $table.reversalOf,
    builder: (column) => column,
  );

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $TransactionKindsAnnotationComposer get kind {
    final $TransactionKindsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kind,
      referencedTable: $db.transactionKinds,
      getReferencedColumn: (t) => t.code,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $TransactionKindsAnnotationComposer(
            $db: $db,
            $table: $db.transactionKinds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $TransactionsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Transactions,
          TransactionRow,
          $TransactionsFilterComposer,
          $TransactionsOrderingComposer,
          $TransactionsAnnotationComposer,
          $TransactionsCreateCompanionBuilder,
          $TransactionsUpdateCompanionBuilder,
          (TransactionRow, $TransactionsReferences),
          TransactionRow,
          PrefetchHooks Function({bool ownerId, bool kind})
        > {
  $TransactionsTableManager(_$AppDatabase db, Transactions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransactionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> payloadHash = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> recordedAt = const Value.absent(),
                Value<int?> postedAt = const Value.absent(),
                Value<int?> reversedAt = const Value.absent(),
                Value<String?> reversalOf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                ownerId: ownerId,
                kind: kind,
                status: status,
                idempotencyKey: idempotencyKey,
                payloadHash: payloadHash,
                occurredAt: occurredAt,
                recordedAt: recordedAt,
                postedAt: postedAt,
                reversedAt: reversedAt,
                reversalOf: reversalOf,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String kind,
                required String status,
                required String idempotencyKey,
                required String payloadHash,
                required int occurredAt,
                required int recordedAt,
                Value<int?> postedAt = const Value.absent(),
                Value<int?> reversedAt = const Value.absent(),
                Value<String?> reversalOf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                ownerId: ownerId,
                kind: kind,
                status: status,
                idempotencyKey: idempotencyKey,
                payloadHash: payloadHash,
                occurredAt: occurredAt,
                recordedAt: recordedAt,
                postedAt: postedAt,
                reversedAt: reversedAt,
                reversalOf: reversalOf,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Transactions, TransactionRow>(table),
                  $TransactionsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false, kind = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $TransactionsReferences._ownerIdTable(
                          db,
                        ),
                        referencedColumn: $TransactionsReferences
                            ._ownerIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (kind) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.kind,
                        referencedTable: $TransactionsReferences._kindTable(db),
                        referencedColumn: $TransactionsReferences
                            ._kindTable(db)
                            .code,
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

typedef $TransactionsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Transactions,
      TransactionRow,
      $TransactionsFilterComposer,
      $TransactionsOrderingComposer,
      $TransactionsAnnotationComposer,
      $TransactionsCreateCompanionBuilder,
      $TransactionsUpdateCompanionBuilder,
      (TransactionRow, $TransactionsReferences),
      TransactionRow,
      PrefetchHooks Function({bool ownerId, bool kind})
    >;
typedef $AllocationPoliciesCreateCompanionBuilder =
    AllocationPoliciesCompanion Function({
      required String id,
      required String ownerId,
      required int version,
      required String rounding,
      required int createdAt,
      Value<int?> supersededAt,
      Value<int> rowid,
    });
typedef $AllocationPoliciesUpdateCompanionBuilder =
    AllocationPoliciesCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<int> version,
      Value<String> rounding,
      Value<int> createdAt,
      Value<int?> supersededAt,
      Value<int> rowid,
    });

final class $AllocationPoliciesReferences
    extends
        BaseReferences<_$AppDatabase, AllocationPolicies, AllocationPolicyRow> {
  $AllocationPoliciesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('allocation_policies__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AllocationPoliciesFilterComposer
    extends Composer<_$AppDatabase, AllocationPolicies> {
  $AllocationPoliciesFilterComposer({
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

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rounding => $composableBuilder(
    column: $table.rounding,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get supersededAt => $composableBuilder(
    column: $table.supersededAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AllocationPoliciesOrderingComposer
    extends Composer<_$AppDatabase, AllocationPolicies> {
  $AllocationPoliciesOrderingComposer({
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

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rounding => $composableBuilder(
    column: $table.rounding,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get supersededAt => $composableBuilder(
    column: $table.supersededAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AllocationPoliciesAnnotationComposer
    extends Composer<_$AppDatabase, AllocationPolicies> {
  $AllocationPoliciesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get rounding =>
      $composableBuilder(column: $table.rounding, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get supersededAt => $composableBuilder(
    column: $table.supersededAt,
    builder: (column) => column,
  );

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AllocationPoliciesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AllocationPolicies,
          AllocationPolicyRow,
          $AllocationPoliciesFilterComposer,
          $AllocationPoliciesOrderingComposer,
          $AllocationPoliciesAnnotationComposer,
          $AllocationPoliciesCreateCompanionBuilder,
          $AllocationPoliciesUpdateCompanionBuilder,
          (AllocationPolicyRow, $AllocationPoliciesReferences),
          AllocationPolicyRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $AllocationPoliciesTableManager(_$AppDatabase db, AllocationPolicies table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AllocationPoliciesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AllocationPoliciesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AllocationPoliciesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String> rounding = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> supersededAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationPoliciesCompanion(
                id: id,
                ownerId: ownerId,
                version: version,
                rounding: rounding,
                createdAt: createdAt,
                supersededAt: supersededAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required int version,
                required String rounding,
                required int createdAt,
                Value<int?> supersededAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationPoliciesCompanion.insert(
                id: id,
                ownerId: ownerId,
                version: version,
                rounding: rounding,
                createdAt: createdAt,
                supersededAt: supersededAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AllocationPolicies, AllocationPolicyRow>(table),
                  $AllocationPoliciesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $AllocationPoliciesReferences
                            ._ownerIdTable(db),
                        referencedColumn: $AllocationPoliciesReferences
                            ._ownerIdTable(db)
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

typedef $AllocationPoliciesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AllocationPolicies,
      AllocationPolicyRow,
      $AllocationPoliciesFilterComposer,
      $AllocationPoliciesOrderingComposer,
      $AllocationPoliciesAnnotationComposer,
      $AllocationPoliciesCreateCompanionBuilder,
      $AllocationPoliciesUpdateCompanionBuilder,
      (AllocationPolicyRow, $AllocationPoliciesReferences),
      AllocationPolicyRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $BudgetMovementsCreateCompanionBuilder =
    BudgetMovementsCompanion Function({
      required String id,
      required String ownerId,
      Value<String?> transactionId,
      required String kind,
      Value<String?> policyId,
      Value<String?> reversalOf,
      Value<String?> note,
      required int createdAt,
      Value<int> rowid,
    });
typedef $BudgetMovementsUpdateCompanionBuilder =
    BudgetMovementsCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String?> transactionId,
      Value<String> kind,
      Value<String?> policyId,
      Value<String?> reversalOf,
      Value<String?> note,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $BudgetMovementsReferences
    extends BaseReferences<_$AppDatabase, BudgetMovements, BudgetMovementRow> {
  $BudgetMovementsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('budget_movements__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $BudgetMovementsFilterComposer
    extends Composer<_$AppDatabase, BudgetMovements> {
  $BudgetMovementsFilterComposer({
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

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get policyId => $composableBuilder(
    column: $table.policyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversalOf => $composableBuilder(
    column: $table.reversalOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BudgetMovementsOrderingComposer
    extends Composer<_$AppDatabase, BudgetMovements> {
  $BudgetMovementsOrderingComposer({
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

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get policyId => $composableBuilder(
    column: $table.policyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversalOf => $composableBuilder(
    column: $table.reversalOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BudgetMovementsAnnotationComposer
    extends Composer<_$AppDatabase, BudgetMovements> {
  $BudgetMovementsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get policyId =>
      $composableBuilder(column: $table.policyId, builder: (column) => column);

  GeneratedColumn<String> get reversalOf => $composableBuilder(
    column: $table.reversalOf,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $BudgetMovementsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          BudgetMovements,
          BudgetMovementRow,
          $BudgetMovementsFilterComposer,
          $BudgetMovementsOrderingComposer,
          $BudgetMovementsAnnotationComposer,
          $BudgetMovementsCreateCompanionBuilder,
          $BudgetMovementsUpdateCompanionBuilder,
          (BudgetMovementRow, $BudgetMovementsReferences),
          BudgetMovementRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $BudgetMovementsTableManager(_$AppDatabase db, BudgetMovements table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BudgetMovementsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BudgetMovementsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BudgetMovementsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String?> transactionId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> policyId = const Value.absent(),
                Value<String?> reversalOf = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetMovementsCompanion(
                id: id,
                ownerId: ownerId,
                transactionId: transactionId,
                kind: kind,
                policyId: policyId,
                reversalOf: reversalOf,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                Value<String?> transactionId = const Value.absent(),
                required String kind,
                Value<String?> policyId = const Value.absent(),
                Value<String?> reversalOf = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => BudgetMovementsCompanion.insert(
                id: id,
                ownerId: ownerId,
                transactionId: transactionId,
                kind: kind,
                policyId: policyId,
                reversalOf: reversalOf,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<BudgetMovements, BudgetMovementRow>(table),
                  $BudgetMovementsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $BudgetMovementsReferences
                            ._ownerIdTable(db),
                        referencedColumn: $BudgetMovementsReferences
                            ._ownerIdTable(db)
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

typedef $BudgetMovementsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      BudgetMovements,
      BudgetMovementRow,
      $BudgetMovementsFilterComposer,
      $BudgetMovementsOrderingComposer,
      $BudgetMovementsAnnotationComposer,
      $BudgetMovementsCreateCompanionBuilder,
      $BudgetMovementsUpdateCompanionBuilder,
      (BudgetMovementRow, $BudgetMovementsReferences),
      BudgetMovementRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $AllocationAlternativesCreateCompanionBuilder =
    AllocationAlternativesCompanion Function({
      required String movementId,
      required String ownerId,
      required String incomeMovementId,
      Value<int> rowid,
    });
typedef $AllocationAlternativesUpdateCompanionBuilder =
    AllocationAlternativesCompanion Function({
      Value<String> movementId,
      Value<String> ownerId,
      Value<String> incomeMovementId,
      Value<int> rowid,
    });

class $AllocationAlternativesFilterComposer
    extends Composer<_$AppDatabase, AllocationAlternatives> {
  $AllocationAlternativesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incomeMovementId => $composableBuilder(
    column: $table.incomeMovementId,
    builder: (column) => ColumnFilters(column),
  );
}

class $AllocationAlternativesOrderingComposer
    extends Composer<_$AppDatabase, AllocationAlternatives> {
  $AllocationAlternativesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeMovementId => $composableBuilder(
    column: $table.incomeMovementId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AllocationAlternativesAnnotationComposer
    extends Composer<_$AppDatabase, AllocationAlternatives> {
  $AllocationAlternativesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get incomeMovementId => $composableBuilder(
    column: $table.incomeMovementId,
    builder: (column) => column,
  );
}

class $AllocationAlternativesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AllocationAlternatives,
          AllocationAlternativeRow,
          $AllocationAlternativesFilterComposer,
          $AllocationAlternativesOrderingComposer,
          $AllocationAlternativesAnnotationComposer,
          $AllocationAlternativesCreateCompanionBuilder,
          $AllocationAlternativesUpdateCompanionBuilder,
          (
            AllocationAlternativeRow,
            BaseReferences<
              _$AppDatabase,
              AllocationAlternatives,
              AllocationAlternativeRow
            >,
          ),
          AllocationAlternativeRow,
          PrefetchHooks Function()
        > {
  $AllocationAlternativesTableManager(
    _$AppDatabase db,
    AllocationAlternatives table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AllocationAlternativesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AllocationAlternativesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AllocationAlternativesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> movementId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> incomeMovementId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationAlternativesCompanion(
                movementId: movementId,
                ownerId: ownerId,
                incomeMovementId: incomeMovementId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String movementId,
                required String ownerId,
                required String incomeMovementId,
                Value<int> rowid = const Value.absent(),
              }) => AllocationAlternativesCompanion.insert(
                movementId: movementId,
                ownerId: ownerId,
                incomeMovementId: incomeMovementId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AllocationAlternatives, AllocationAlternativeRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    AllocationAlternatives,
                    AllocationAlternativeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AllocationAlternativesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AllocationAlternatives,
      AllocationAlternativeRow,
      $AllocationAlternativesFilterComposer,
      $AllocationAlternativesOrderingComposer,
      $AllocationAlternativesAnnotationComposer,
      $AllocationAlternativesCreateCompanionBuilder,
      $AllocationAlternativesUpdateCompanionBuilder,
      (
        AllocationAlternativeRow,
        BaseReferences<
          _$AppDatabase,
          AllocationAlternatives,
          AllocationAlternativeRow
        >,
      ),
      AllocationAlternativeRow,
      PrefetchHooks Function()
    >;
typedef $OwnerProfilesCreateCompanionBuilder = OwnerProfilesCompanion Function({
  required String ownerId,
  required String displayName,
  required String currency,
  required int updatedAt,
  Value<int> rowid,
});
typedef $OwnerProfilesUpdateCompanionBuilder = OwnerProfilesCompanion Function({
  Value<String> ownerId,
  Value<String> displayName,
  Value<String> currency,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $OwnerProfilesReferences
    extends BaseReferences<_$AppDatabase, OwnerProfiles, OwnerProfileRow> {
  $OwnerProfilesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('owner_profiles__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $OwnerProfilesFilterComposer
    extends Composer<_$AppDatabase, OwnerProfiles> {
  $OwnerProfilesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OwnerProfilesOrderingComposer
    extends Composer<_$AppDatabase, OwnerProfiles> {
  $OwnerProfilesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OwnerProfilesAnnotationComposer
    extends Composer<_$AppDatabase, OwnerProfiles> {
  $OwnerProfilesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OwnerProfilesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          OwnerProfiles,
          OwnerProfileRow,
          $OwnerProfilesFilterComposer,
          $OwnerProfilesOrderingComposer,
          $OwnerProfilesAnnotationComposer,
          $OwnerProfilesCreateCompanionBuilder,
          $OwnerProfilesUpdateCompanionBuilder,
          (OwnerProfileRow, $OwnerProfilesReferences),
          OwnerProfileRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $OwnerProfilesTableManager(_$AppDatabase db, OwnerProfiles table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OwnerProfilesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OwnerProfilesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OwnerProfilesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnerProfilesCompanion(
                ownerId: ownerId,
                displayName: displayName,
                currency: currency,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String displayName,
                required String currency,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OwnerProfilesCompanion.insert(
                ownerId: ownerId,
                displayName: displayName,
                currency: currency,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<OwnerProfiles, OwnerProfileRow>(table),
                  $OwnerProfilesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $OwnerProfilesReferences._ownerIdTable(
                          db,
                        ),
                        referencedColumn: $OwnerProfilesReferences
                            ._ownerIdTable(db)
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

typedef $OwnerProfilesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      OwnerProfiles,
      OwnerProfileRow,
      $OwnerProfilesFilterComposer,
      $OwnerProfilesOrderingComposer,
      $OwnerProfilesAnnotationComposer,
      $OwnerProfilesCreateCompanionBuilder,
      $OwnerProfilesUpdateCompanionBuilder,
      (OwnerProfileRow, $OwnerProfilesReferences),
      OwnerProfileRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $CategoriesCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String ownerId,
  required String kind,
  required String label,
  required String labelSearch,
  required int isDefault,
  required int createdAt,
  Value<int?> archivedAt,
  Value<int> rowid,
});
typedef $CategoriesUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> kind,
  Value<String> label,
  Value<String> labelSearch,
  Value<int> isDefault,
  Value<int> createdAt,
  Value<int?> archivedAt,
  Value<int> rowid,
});

final class $CategoriesReferences
    extends BaseReferences<_$AppDatabase, Categories, CategoryRow> {
  $CategoriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('categories__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CategoriesFilterComposer extends Composer<_$AppDatabase, Categories> {
  $CategoriesFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelSearch => $composableBuilder(
    column: $table.labelSearch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CategoriesOrderingComposer extends Composer<_$AppDatabase, Categories> {
  $CategoriesOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelSearch => $composableBuilder(
    column: $table.labelSearch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CategoriesAnnotationComposer
    extends Composer<_$AppDatabase, Categories> {
  $CategoriesAnnotationComposer({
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

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get labelSearch => $composableBuilder(
    column: $table.labelSearch,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CategoriesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Categories,
          CategoryRow,
          $CategoriesFilterComposer,
          $CategoriesOrderingComposer,
          $CategoriesAnnotationComposer,
          $CategoriesCreateCompanionBuilder,
          $CategoriesUpdateCompanionBuilder,
          (CategoryRow, $CategoriesReferences),
          CategoryRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $CategoriesTableManager(_$AppDatabase db, Categories table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CategoriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CategoriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CategoriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> labelSearch = const Value.absent(),
                Value<int> isDefault = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                ownerId: ownerId,
                kind: kind,
                label: label,
                labelSearch: labelSearch,
                isDefault: isDefault,
                createdAt: createdAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String kind,
                required String label,
                required String labelSearch,
                required int isDefault,
                required int createdAt,
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                ownerId: ownerId,
                kind: kind,
                label: label,
                labelSearch: labelSearch,
                isDefault: isDefault,
                createdAt: createdAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Categories, CategoryRow>(table),
                  $CategoriesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $CategoriesReferences._ownerIdTable(
                          db,
                        ),
                        referencedColumn: $CategoriesReferences
                            ._ownerIdTable(db)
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

typedef $CategoriesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Categories,
      CategoryRow,
      $CategoriesFilterComposer,
      $CategoriesOrderingComposer,
      $CategoriesAnnotationComposer,
      $CategoriesCreateCompanionBuilder,
      $CategoriesUpdateCompanionBuilder,
      (CategoryRow, $CategoriesReferences),
      CategoryRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $CategoryEssentialsCreateCompanionBuilder =
    CategoryEssentialsCompanion Function({
      required String categoryId,
      required String ownerId,
      required String categoryKind,
      required int essential,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $CategoryEssentialsUpdateCompanionBuilder =
    CategoryEssentialsCompanion Function({
      Value<String> categoryId,
      Value<String> ownerId,
      Value<String> categoryKind,
      Value<int> essential,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $CategoryEssentialsFilterComposer
    extends Composer<_$AppDatabase, CategoryEssentials> {
  $CategoryEssentialsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get essential => $composableBuilder(
    column: $table.essential,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $CategoryEssentialsOrderingComposer
    extends Composer<_$AppDatabase, CategoryEssentials> {
  $CategoryEssentialsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get essential => $composableBuilder(
    column: $table.essential,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CategoryEssentialsAnnotationComposer
    extends Composer<_$AppDatabase, CategoryEssentials> {
  $CategoryEssentialsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get essential =>
      $composableBuilder(column: $table.essential, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $CategoryEssentialsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          CategoryEssentials,
          CategoryEssentialRow,
          $CategoryEssentialsFilterComposer,
          $CategoryEssentialsOrderingComposer,
          $CategoryEssentialsAnnotationComposer,
          $CategoryEssentialsCreateCompanionBuilder,
          $CategoryEssentialsUpdateCompanionBuilder,
          (
            CategoryEssentialRow,
            BaseReferences<
              _$AppDatabase,
              CategoryEssentials,
              CategoryEssentialRow
            >,
          ),
          CategoryEssentialRow,
          PrefetchHooks Function()
        > {
  $CategoryEssentialsTableManager(_$AppDatabase db, CategoryEssentials table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CategoryEssentialsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CategoryEssentialsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CategoryEssentialsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> categoryId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> categoryKind = const Value.absent(),
                Value<int> essential = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryEssentialsCompanion(
                categoryId: categoryId,
                ownerId: ownerId,
                categoryKind: categoryKind,
                essential: essential,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String categoryId,
                required String ownerId,
                required String categoryKind,
                required int essential,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoryEssentialsCompanion.insert(
                categoryId: categoryId,
                ownerId: ownerId,
                categoryKind: categoryKind,
                essential: essential,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CategoryEssentials, CategoryEssentialRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    CategoryEssentials,
                    CategoryEssentialRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CategoryEssentialsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      CategoryEssentials,
      CategoryEssentialRow,
      $CategoryEssentialsFilterComposer,
      $CategoryEssentialsOrderingComposer,
      $CategoryEssentialsAnnotationComposer,
      $CategoryEssentialsCreateCompanionBuilder,
      $CategoryEssentialsUpdateCompanionBuilder,
      (
        CategoryEssentialRow,
        BaseReferences<_$AppDatabase, CategoryEssentials, CategoryEssentialRow>,
      ),
      CategoryEssentialRow,
      PrefetchHooks Function()
    >;
typedef $CyclePlansCreateCompanionBuilder = CyclePlansCompanion Function({
  required String id,
  required String ownerId,
  required String cycleStart,
  required int version,
  required int createdAt,
  Value<int> rowid,
});
typedef $CyclePlansUpdateCompanionBuilder = CyclePlansCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> cycleStart,
  Value<int> version,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $CyclePlansReferences
    extends BaseReferences<_$AppDatabase, CyclePlans, CyclePlanRow> {
  $CyclePlansReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('cycle_plans__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CyclePlansFilterComposer extends Composer<_$AppDatabase, CyclePlans> {
  $CyclePlansFilterComposer({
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

  ColumnFilters<String> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CyclePlansOrderingComposer extends Composer<_$AppDatabase, CyclePlans> {
  $CyclePlansOrderingComposer({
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

  ColumnOrderings<String> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CyclePlansAnnotationComposer
    extends Composer<_$AppDatabase, CyclePlans> {
  $CyclePlansAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CyclePlansTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          CyclePlans,
          CyclePlanRow,
          $CyclePlansFilterComposer,
          $CyclePlansOrderingComposer,
          $CyclePlansAnnotationComposer,
          $CyclePlansCreateCompanionBuilder,
          $CyclePlansUpdateCompanionBuilder,
          (CyclePlanRow, $CyclePlansReferences),
          CyclePlanRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $CyclePlansTableManager(_$AppDatabase db, CyclePlans table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CyclePlansFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CyclePlansOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CyclePlansAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> cycleStart = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CyclePlansCompanion(
                id: id,
                ownerId: ownerId,
                cycleStart: cycleStart,
                version: version,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String cycleStart,
                required int version,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CyclePlansCompanion.insert(
                id: id,
                ownerId: ownerId,
                cycleStart: cycleStart,
                version: version,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CyclePlans, CyclePlanRow>(table),
                  $CyclePlansReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $CyclePlansReferences._ownerIdTable(
                          db,
                        ),
                        referencedColumn: $CyclePlansReferences
                            ._ownerIdTable(db)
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

typedef $CyclePlansProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      CyclePlans,
      CyclePlanRow,
      $CyclePlansFilterComposer,
      $CyclePlansOrderingComposer,
      $CyclePlansAnnotationComposer,
      $CyclePlansCreateCompanionBuilder,
      $CyclePlansUpdateCompanionBuilder,
      (CyclePlanRow, $CyclePlansReferences),
      CyclePlanRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $EnvelopesCreateCompanionBuilder = EnvelopesCompanion Function({
  required String id,
  required String ownerId,
  required String code,
  Value<String?> parentId,
  required String label,
  required int sortOrder,
  required int createdAt,
  Value<int?> archivedAt,
  Value<int> rowid,
});
typedef $EnvelopesUpdateCompanionBuilder = EnvelopesCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> code,
  Value<String?> parentId,
  Value<String> label,
  Value<int> sortOrder,
  Value<int> createdAt,
  Value<int?> archivedAt,
  Value<int> rowid,
});

final class $EnvelopesReferences
    extends BaseReferences<_$AppDatabase, Envelopes, EnvelopeRow> {
  $EnvelopesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('envelopes__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $EnvelopesFilterComposer extends Composer<_$AppDatabase, Envelopes> {
  $EnvelopesFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EnvelopesOrderingComposer extends Composer<_$AppDatabase, Envelopes> {
  $EnvelopesOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EnvelopesAnnotationComposer extends Composer<_$AppDatabase, Envelopes> {
  $EnvelopesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $EnvelopesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Envelopes,
          EnvelopeRow,
          $EnvelopesFilterComposer,
          $EnvelopesOrderingComposer,
          $EnvelopesAnnotationComposer,
          $EnvelopesCreateCompanionBuilder,
          $EnvelopesUpdateCompanionBuilder,
          (EnvelopeRow, $EnvelopesReferences),
          EnvelopeRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $EnvelopesTableManager(_$AppDatabase db, Envelopes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EnvelopesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EnvelopesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EnvelopesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvelopesCompanion(
                id: id,
                ownerId: ownerId,
                code: code,
                parentId: parentId,
                label: label,
                sortOrder: sortOrder,
                createdAt: createdAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String code,
                Value<String?> parentId = const Value.absent(),
                required String label,
                required int sortOrder,
                required int createdAt,
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvelopesCompanion.insert(
                id: id,
                ownerId: ownerId,
                code: code,
                parentId: parentId,
                label: label,
                sortOrder: sortOrder,
                createdAt: createdAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Envelopes, EnvelopeRow>(table),
                  $EnvelopesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $EnvelopesReferences._ownerIdTable(db),
                        referencedColumn: $EnvelopesReferences
                            ._ownerIdTable(db)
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

typedef $EnvelopesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Envelopes,
      EnvelopeRow,
      $EnvelopesFilterComposer,
      $EnvelopesOrderingComposer,
      $EnvelopesAnnotationComposer,
      $EnvelopesCreateCompanionBuilder,
      $EnvelopesUpdateCompanionBuilder,
      (EnvelopeRow, $EnvelopesReferences),
      EnvelopeRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $CyclePlanLinesCreateCompanionBuilder =
    CyclePlanLinesCompanion Function({
      required String planId,
      required int lineNo,
      required String ownerId,
      required String envelopeId,
      Value<String?> categoryId,
      Value<String?> categoryKind,
      required int plannedMinor,
      Value<int?> capMinor,
      Value<int> rowid,
    });
typedef $CyclePlanLinesUpdateCompanionBuilder =
    CyclePlanLinesCompanion Function({
      Value<String> planId,
      Value<int> lineNo,
      Value<String> ownerId,
      Value<String> envelopeId,
      Value<String?> categoryId,
      Value<String?> categoryKind,
      Value<int> plannedMinor,
      Value<int?> capMinor,
      Value<int> rowid,
    });

class $CyclePlanLinesFilterComposer
    extends Composer<_$AppDatabase, CyclePlanLines> {
  $CyclePlanLinesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plannedMinor => $composableBuilder(
    column: $table.plannedMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capMinor => $composableBuilder(
    column: $table.capMinor,
    builder: (column) => ColumnFilters(column),
  );
}

class $CyclePlanLinesOrderingComposer
    extends Composer<_$AppDatabase, CyclePlanLines> {
  $CyclePlanLinesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plannedMinor => $composableBuilder(
    column: $table.plannedMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capMinor => $composableBuilder(
    column: $table.capMinor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CyclePlanLinesAnnotationComposer
    extends Composer<_$AppDatabase, CyclePlanLines> {
  $CyclePlanLinesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get planId =>
      $composableBuilder(column: $table.planId, builder: (column) => column);

  GeneratedColumn<int> get lineNo =>
      $composableBuilder(column: $table.lineNo, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plannedMinor => $composableBuilder(
    column: $table.plannedMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get capMinor =>
      $composableBuilder(column: $table.capMinor, builder: (column) => column);
}

class $CyclePlanLinesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          CyclePlanLines,
          CyclePlanLineRow,
          $CyclePlanLinesFilterComposer,
          $CyclePlanLinesOrderingComposer,
          $CyclePlanLinesAnnotationComposer,
          $CyclePlanLinesCreateCompanionBuilder,
          $CyclePlanLinesUpdateCompanionBuilder,
          (
            CyclePlanLineRow,
            BaseReferences<_$AppDatabase, CyclePlanLines, CyclePlanLineRow>,
          ),
          CyclePlanLineRow,
          PrefetchHooks Function()
        > {
  $CyclePlanLinesTableManager(_$AppDatabase db, CyclePlanLines table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CyclePlanLinesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CyclePlanLinesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CyclePlanLinesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> planId = const Value.absent(),
                Value<int> lineNo = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> envelopeId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> categoryKind = const Value.absent(),
                Value<int> plannedMinor = const Value.absent(),
                Value<int?> capMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CyclePlanLinesCompanion(
                planId: planId,
                lineNo: lineNo,
                ownerId: ownerId,
                envelopeId: envelopeId,
                categoryId: categoryId,
                categoryKind: categoryKind,
                plannedMinor: plannedMinor,
                capMinor: capMinor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String planId,
                required int lineNo,
                required String ownerId,
                required String envelopeId,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> categoryKind = const Value.absent(),
                required int plannedMinor,
                Value<int?> capMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CyclePlanLinesCompanion.insert(
                planId: planId,
                lineNo: lineNo,
                ownerId: ownerId,
                envelopeId: envelopeId,
                categoryId: categoryId,
                categoryKind: categoryKind,
                plannedMinor: plannedMinor,
                capMinor: capMinor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CyclePlanLines, CyclePlanLineRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    CyclePlanLines,
                    CyclePlanLineRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CyclePlanLinesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      CyclePlanLines,
      CyclePlanLineRow,
      $CyclePlanLinesFilterComposer,
      $CyclePlanLinesOrderingComposer,
      $CyclePlanLinesAnnotationComposer,
      $CyclePlanLinesCreateCompanionBuilder,
      $CyclePlanLinesUpdateCompanionBuilder,
      (
        CyclePlanLineRow,
        BaseReferences<_$AppDatabase, CyclePlanLines, CyclePlanLineRow>,
      ),
      CyclePlanLineRow,
      PrefetchHooks Function()
    >;
typedef $AlertThresholdsCreateCompanionBuilder =
    AlertThresholdsCompanion Function({
      Value<int> id,
      required String ownerId,
      required int warningPercent,
      required int limitPercent,
      required int createdAt,
    });
typedef $AlertThresholdsUpdateCompanionBuilder =
    AlertThresholdsCompanion Function({
      Value<int> id,
      Value<String> ownerId,
      Value<int> warningPercent,
      Value<int> limitPercent,
      Value<int> createdAt,
    });

final class $AlertThresholdsReferences
    extends BaseReferences<_$AppDatabase, AlertThresholds, AlertThresholdRow> {
  $AlertThresholdsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('alert_thresholds__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AlertThresholdsFilterComposer
    extends Composer<_$AppDatabase, AlertThresholds> {
  $AlertThresholdsFilterComposer({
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

  ColumnFilters<int> get warningPercent => $composableBuilder(
    column: $table.warningPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitPercent => $composableBuilder(
    column: $table.limitPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AlertThresholdsOrderingComposer
    extends Composer<_$AppDatabase, AlertThresholds> {
  $AlertThresholdsOrderingComposer({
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

  ColumnOrderings<int> get warningPercent => $composableBuilder(
    column: $table.warningPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitPercent => $composableBuilder(
    column: $table.limitPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AlertThresholdsAnnotationComposer
    extends Composer<_$AppDatabase, AlertThresholds> {
  $AlertThresholdsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get warningPercent => $composableBuilder(
    column: $table.warningPercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get limitPercent => $composableBuilder(
    column: $table.limitPercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AlertThresholdsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AlertThresholds,
          AlertThresholdRow,
          $AlertThresholdsFilterComposer,
          $AlertThresholdsOrderingComposer,
          $AlertThresholdsAnnotationComposer,
          $AlertThresholdsCreateCompanionBuilder,
          $AlertThresholdsUpdateCompanionBuilder,
          (AlertThresholdRow, $AlertThresholdsReferences),
          AlertThresholdRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $AlertThresholdsTableManager(_$AppDatabase db, AlertThresholds table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AlertThresholdsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AlertThresholdsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AlertThresholdsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<int> warningPercent = const Value.absent(),
                Value<int> limitPercent = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => AlertThresholdsCompanion(
                id: id,
                ownerId: ownerId,
                warningPercent: warningPercent,
                limitPercent: limitPercent,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ownerId,
                required int warningPercent,
                required int limitPercent,
                required int createdAt,
              }) => AlertThresholdsCompanion.insert(
                id: id,
                ownerId: ownerId,
                warningPercent: warningPercent,
                limitPercent: limitPercent,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AlertThresholds, AlertThresholdRow>(table),
                  $AlertThresholdsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $AlertThresholdsReferences
                            ._ownerIdTable(db),
                        referencedColumn: $AlertThresholdsReferences
                            ._ownerIdTable(db)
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

typedef $AlertThresholdsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AlertThresholds,
      AlertThresholdRow,
      $AlertThresholdsFilterComposer,
      $AlertThresholdsOrderingComposer,
      $AlertThresholdsAnnotationComposer,
      $AlertThresholdsCreateCompanionBuilder,
      $AlertThresholdsUpdateCompanionBuilder,
      (AlertThresholdRow, $AlertThresholdsReferences),
      AlertThresholdRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $AccountFunctionsCreateCompanionBuilder =
    AccountFunctionsCompanion Function({
      required String code,
      required String family,
      required int isSingleton,
      required int isBounded,
      Value<int> rowid,
    });
typedef $AccountFunctionsUpdateCompanionBuilder =
    AccountFunctionsCompanion Function({
      Value<String> code,
      Value<String> family,
      Value<int> isSingleton,
      Value<int> isBounded,
      Value<int> rowid,
    });

class $AccountFunctionsFilterComposer
    extends Composer<_$AppDatabase, AccountFunctions> {
  $AccountFunctionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isSingleton => $composableBuilder(
    column: $table.isSingleton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isBounded => $composableBuilder(
    column: $table.isBounded,
    builder: (column) => ColumnFilters(column),
  );
}

class $AccountFunctionsOrderingComposer
    extends Composer<_$AppDatabase, AccountFunctions> {
  $AccountFunctionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isSingleton => $composableBuilder(
    column: $table.isSingleton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isBounded => $composableBuilder(
    column: $table.isBounded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AccountFunctionsAnnotationComposer
    extends Composer<_$AppDatabase, AccountFunctions> {
  $AccountFunctionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);

  GeneratedColumn<int> get isSingleton => $composableBuilder(
    column: $table.isSingleton,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isBounded =>
      $composableBuilder(column: $table.isBounded, builder: (column) => column);
}

class $AccountFunctionsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AccountFunctions,
          AccountFunctionRow,
          $AccountFunctionsFilterComposer,
          $AccountFunctionsOrderingComposer,
          $AccountFunctionsAnnotationComposer,
          $AccountFunctionsCreateCompanionBuilder,
          $AccountFunctionsUpdateCompanionBuilder,
          (
            AccountFunctionRow,
            BaseReferences<_$AppDatabase, AccountFunctions, AccountFunctionRow>,
          ),
          AccountFunctionRow,
          PrefetchHooks Function()
        > {
  $AccountFunctionsTableManager(_$AppDatabase db, AccountFunctions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AccountFunctionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AccountFunctionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AccountFunctionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> family = const Value.absent(),
                Value<int> isSingleton = const Value.absent(),
                Value<int> isBounded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountFunctionsCompanion(
                code: code,
                family: family,
                isSingleton: isSingleton,
                isBounded: isBounded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String family,
                required int isSingleton,
                required int isBounded,
                Value<int> rowid = const Value.absent(),
              }) => AccountFunctionsCompanion.insert(
                code: code,
                family: family,
                isSingleton: isSingleton,
                isBounded: isBounded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AccountFunctions, AccountFunctionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    AccountFunctions,
                    AccountFunctionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AccountFunctionsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AccountFunctions,
      AccountFunctionRow,
      $AccountFunctionsFilterComposer,
      $AccountFunctionsOrderingComposer,
      $AccountFunctionsAnnotationComposer,
      $AccountFunctionsCreateCompanionBuilder,
      $AccountFunctionsUpdateCompanionBuilder,
      (
        AccountFunctionRow,
        BaseReferences<_$AppDatabase, AccountFunctions, AccountFunctionRow>,
      ),
      AccountFunctionRow,
      PrefetchHooks Function()
    >;
typedef $AccountsCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required String ownerId,
  required String family,
  required String function,
  required String currency,
  required int createdAt,
  Value<int?> archivedAt,
  Value<int> rowid,
});
typedef $AccountsUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> family,
  Value<String> function,
  Value<String> currency,
  Value<int> createdAt,
  Value<int?> archivedAt,
  Value<int> rowid,
});

final class $AccountsReferences
    extends BaseReferences<_$AppDatabase, Accounts, AccountRow> {
  $AccountsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('accounts__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $AccountsFilterComposer extends Composer<_$AppDatabase, Accounts> {
  $AccountsFilterComposer({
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

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get function => $composableBuilder(
    column: $table.function,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AccountsOrderingComposer extends Composer<_$AppDatabase, Accounts> {
  $AccountsOrderingComposer({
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

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get function => $composableBuilder(
    column: $table.function,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AccountsAnnotationComposer extends Composer<_$AppDatabase, Accounts> {
  $AccountsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);

  GeneratedColumn<String> get function =>
      $composableBuilder(column: $table.function, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $AccountsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Accounts,
          AccountRow,
          $AccountsFilterComposer,
          $AccountsOrderingComposer,
          $AccountsAnnotationComposer,
          $AccountsCreateCompanionBuilder,
          $AccountsUpdateCompanionBuilder,
          (AccountRow, $AccountsReferences),
          AccountRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $AccountsTableManager(_$AppDatabase db, Accounts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AccountsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AccountsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AccountsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> family = const Value.absent(),
                Value<String> function = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                ownerId: ownerId,
                family: family,
                function: function,
                currency: currency,
                createdAt: createdAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String family,
                required String function,
                required String currency,
                required int createdAt,
                Value<int?> archivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                ownerId: ownerId,
                family: family,
                function: function,
                currency: currency,
                createdAt: createdAt,
                archivedAt: archivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Accounts, AccountRow>(table),
                  $AccountsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $AccountsReferences._ownerIdTable(db),
                        referencedColumn: $AccountsReferences
                            ._ownerIdTable(db)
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

typedef $AccountsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Accounts,
      AccountRow,
      $AccountsFilterComposer,
      $AccountsOrderingComposer,
      $AccountsAnnotationComposer,
      $AccountsCreateCompanionBuilder,
      $AccountsUpdateCompanionBuilder,
      (AccountRow, $AccountsReferences),
      AccountRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $WalletsCreateCompanionBuilder = WalletsCompanion Function({
  required String id,
  required String ownerId,
  required String accountId,
  required String currency,
  required String accountFunction,
  required String type,
  required String balancePolicy,
  required String label,
  required int createdAt,
  Value<int> rowid,
});
typedef $WalletsUpdateCompanionBuilder = WalletsCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> accountId,
  Value<String> currency,
  Value<String> accountFunction,
  Value<String> type,
  Value<String> balancePolicy,
  Value<String> label,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $WalletsReferences
    extends BaseReferences<_$AppDatabase, Wallets, WalletRow> {
  $WalletsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('wallets__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $WalletsFilterComposer extends Composer<_$AppDatabase, Wallets> {
  $WalletsFilterComposer({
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

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountFunction => $composableBuilder(
    column: $table.accountFunction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get balancePolicy => $composableBuilder(
    column: $table.balancePolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $WalletsOrderingComposer extends Composer<_$AppDatabase, Wallets> {
  $WalletsOrderingComposer({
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

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountFunction => $composableBuilder(
    column: $table.accountFunction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get balancePolicy => $composableBuilder(
    column: $table.balancePolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $WalletsAnnotationComposer extends Composer<_$AppDatabase, Wallets> {
  $WalletsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get accountFunction => $composableBuilder(
    column: $table.accountFunction,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get balancePolicy => $composableBuilder(
    column: $table.balancePolicy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $WalletsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Wallets,
          WalletRow,
          $WalletsFilterComposer,
          $WalletsOrderingComposer,
          $WalletsAnnotationComposer,
          $WalletsCreateCompanionBuilder,
          $WalletsUpdateCompanionBuilder,
          (WalletRow, $WalletsReferences),
          WalletRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $WalletsTableManager(_$AppDatabase db, Wallets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $WalletsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $WalletsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $WalletsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> accountFunction = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> balancePolicy = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WalletsCompanion(
                id: id,
                ownerId: ownerId,
                accountId: accountId,
                currency: currency,
                accountFunction: accountFunction,
                type: type,
                balancePolicy: balancePolicy,
                label: label,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String accountId,
                required String currency,
                required String accountFunction,
                required String type,
                required String balancePolicy,
                required String label,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WalletsCompanion.insert(
                id: id,
                ownerId: ownerId,
                accountId: accountId,
                currency: currency,
                accountFunction: accountFunction,
                type: type,
                balancePolicy: balancePolicy,
                label: label,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Wallets, WalletRow>(table),
                  $WalletsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $WalletsReferences._ownerIdTable(db),
                        referencedColumn: $WalletsReferences
                            ._ownerIdTable(db)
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

typedef $WalletsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Wallets,
      WalletRow,
      $WalletsFilterComposer,
      $WalletsOrderingComposer,
      $WalletsAnnotationComposer,
      $WalletsCreateCompanionBuilder,
      $WalletsUpdateCompanionBuilder,
      (WalletRow, $WalletsReferences),
      WalletRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $WalletLabelChangesCreateCompanionBuilder =
    WalletLabelChangesCompanion Function({
      required String id,
      required String ownerId,
      required String walletId,
      required String oldLabel,
      required String newLabel,
      required int changedAt,
      Value<int> rowid,
    });
typedef $WalletLabelChangesUpdateCompanionBuilder =
    WalletLabelChangesCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String> walletId,
      Value<String> oldLabel,
      Value<String> newLabel,
      Value<int> changedAt,
      Value<int> rowid,
    });

class $WalletLabelChangesFilterComposer
    extends Composer<_$AppDatabase, WalletLabelChanges> {
  $WalletLabelChangesFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oldLabel => $composableBuilder(
    column: $table.oldLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newLabel => $composableBuilder(
    column: $table.newLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $WalletLabelChangesOrderingComposer
    extends Composer<_$AppDatabase, WalletLabelChanges> {
  $WalletLabelChangesOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oldLabel => $composableBuilder(
    column: $table.oldLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newLabel => $composableBuilder(
    column: $table.newLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $WalletLabelChangesAnnotationComposer
    extends Composer<_$AppDatabase, WalletLabelChanges> {
  $WalletLabelChangesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get walletId =>
      $composableBuilder(column: $table.walletId, builder: (column) => column);

  GeneratedColumn<String> get oldLabel =>
      $composableBuilder(column: $table.oldLabel, builder: (column) => column);

  GeneratedColumn<String> get newLabel =>
      $composableBuilder(column: $table.newLabel, builder: (column) => column);

  GeneratedColumn<int> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);
}

class $WalletLabelChangesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          WalletLabelChanges,
          WalletLabelChangeRow,
          $WalletLabelChangesFilterComposer,
          $WalletLabelChangesOrderingComposer,
          $WalletLabelChangesAnnotationComposer,
          $WalletLabelChangesCreateCompanionBuilder,
          $WalletLabelChangesUpdateCompanionBuilder,
          (
            WalletLabelChangeRow,
            BaseReferences<
              _$AppDatabase,
              WalletLabelChanges,
              WalletLabelChangeRow
            >,
          ),
          WalletLabelChangeRow,
          PrefetchHooks Function()
        > {
  $WalletLabelChangesTableManager(_$AppDatabase db, WalletLabelChanges table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $WalletLabelChangesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $WalletLabelChangesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $WalletLabelChangesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> walletId = const Value.absent(),
                Value<String> oldLabel = const Value.absent(),
                Value<String> newLabel = const Value.absent(),
                Value<int> changedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WalletLabelChangesCompanion(
                id: id,
                ownerId: ownerId,
                walletId: walletId,
                oldLabel: oldLabel,
                newLabel: newLabel,
                changedAt: changedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String walletId,
                required String oldLabel,
                required String newLabel,
                required int changedAt,
                Value<int> rowid = const Value.absent(),
              }) => WalletLabelChangesCompanion.insert(
                id: id,
                ownerId: ownerId,
                walletId: walletId,
                oldLabel: oldLabel,
                newLabel: newLabel,
                changedAt: changedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<WalletLabelChanges, WalletLabelChangeRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    WalletLabelChanges,
                    WalletLabelChangeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $WalletLabelChangesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      WalletLabelChanges,
      WalletLabelChangeRow,
      $WalletLabelChangesFilterComposer,
      $WalletLabelChangesOrderingComposer,
      $WalletLabelChangesAnnotationComposer,
      $WalletLabelChangesCreateCompanionBuilder,
      $WalletLabelChangesUpdateCompanionBuilder,
      (
        WalletLabelChangeRow,
        BaseReferences<_$AppDatabase, WalletLabelChanges, WalletLabelChangeRow>,
      ),
      WalletLabelChangeRow,
      PrefetchHooks Function()
    >;
typedef $BackupEventsCreateCompanionBuilder = BackupEventsCompanion Function({
  required String id,
  required int createdAt,
  required int schemaVersion,
  Value<int> rowid,
});
typedef $BackupEventsUpdateCompanionBuilder = BackupEventsCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> schemaVersion,
  Value<int> rowid,
});

class $BackupEventsFilterComposer
    extends Composer<_$AppDatabase, BackupEvents> {
  $BackupEventsFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $BackupEventsOrderingComposer
    extends Composer<_$AppDatabase, BackupEvents> {
  $BackupEventsOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $BackupEventsAnnotationComposer
    extends Composer<_$AppDatabase, BackupEvents> {
  $BackupEventsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );
}

class $BackupEventsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          BackupEvents,
          BackupEventRow,
          $BackupEventsFilterComposer,
          $BackupEventsOrderingComposer,
          $BackupEventsAnnotationComposer,
          $BackupEventsCreateCompanionBuilder,
          $BackupEventsUpdateCompanionBuilder,
          (
            BackupEventRow,
            BaseReferences<_$AppDatabase, BackupEvents, BackupEventRow>,
          ),
          BackupEventRow,
          PrefetchHooks Function()
        > {
  $BackupEventsTableManager(_$AppDatabase db, BackupEvents table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BackupEventsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BackupEventsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BackupEventsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BackupEventsCompanion(
                id: id,
                createdAt: createdAt,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int schemaVersion,
                Value<int> rowid = const Value.absent(),
              }) => BackupEventsCompanion.insert(
                id: id,
                createdAt: createdAt,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<BackupEvents, BackupEventRow>(table),
                  BaseReferences<_$AppDatabase, BackupEvents, BackupEventRow>(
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

typedef $BackupEventsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      BackupEvents,
      BackupEventRow,
      $BackupEventsFilterComposer,
      $BackupEventsOrderingComposer,
      $BackupEventsAnnotationComposer,
      $BackupEventsCreateCompanionBuilder,
      $BackupEventsUpdateCompanionBuilder,
      (
        BackupEventRow,
        BaseReferences<_$AppDatabase, BackupEvents, BackupEventRow>,
      ),
      BackupEventRow,
      PrefetchHooks Function()
    >;
typedef $CycleSettingsCreateCompanionBuilder = CycleSettingsCompanion Function({
  required String id,
  required String ownerId,
  required int startDay,
  required String effectiveFrom,
  required int createdAt,
  Value<int> rowid,
});
typedef $CycleSettingsUpdateCompanionBuilder = CycleSettingsCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<int> startDay,
  Value<String> effectiveFrom,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $CycleSettingsReferences
    extends BaseReferences<_$AppDatabase, CycleSettings, CycleSettingRow> {
  $CycleSettingsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('cycle_settings__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CycleSettingsFilterComposer
    extends Composer<_$AppDatabase, CycleSettings> {
  $CycleSettingsFilterComposer({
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

  ColumnFilters<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CycleSettingsOrderingComposer
    extends Composer<_$AppDatabase, CycleSettings> {
  $CycleSettingsOrderingComposer({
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

  ColumnOrderings<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CycleSettingsAnnotationComposer
    extends Composer<_$AppDatabase, CycleSettings> {
  $CycleSettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CycleSettingsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          CycleSettings,
          CycleSettingRow,
          $CycleSettingsFilterComposer,
          $CycleSettingsOrderingComposer,
          $CycleSettingsAnnotationComposer,
          $CycleSettingsCreateCompanionBuilder,
          $CycleSettingsUpdateCompanionBuilder,
          (CycleSettingRow, $CycleSettingsReferences),
          CycleSettingRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $CycleSettingsTableManager(_$AppDatabase db, CycleSettings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CycleSettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CycleSettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CycleSettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<int> startDay = const Value.absent(),
                Value<String> effectiveFrom = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleSettingsCompanion(
                id: id,
                ownerId: ownerId,
                startDay: startDay,
                effectiveFrom: effectiveFrom,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required int startDay,
                required String effectiveFrom,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CycleSettingsCompanion.insert(
                id: id,
                ownerId: ownerId,
                startDay: startDay,
                effectiveFrom: effectiveFrom,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CycleSettings, CycleSettingRow>(table),
                  $CycleSettingsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $CycleSettingsReferences._ownerIdTable(
                          db,
                        ),
                        referencedColumn: $CycleSettingsReferences
                            ._ownerIdTable(db)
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

typedef $CycleSettingsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      CycleSettings,
      CycleSettingRow,
      $CycleSettingsFilterComposer,
      $CycleSettingsOrderingComposer,
      $CycleSettingsAnnotationComposer,
      $CycleSettingsCreateCompanionBuilder,
      $CycleSettingsUpdateCompanionBuilder,
      (CycleSettingRow, $CycleSettingsReferences),
      CycleSettingRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $EnvelopeCarryRulesCreateCompanionBuilder =
    EnvelopeCarryRulesCompanion Function({
      required String envelopeId,
      required String ownerId,
      required String rule,
      Value<int> rowid,
    });
typedef $EnvelopeCarryRulesUpdateCompanionBuilder =
    EnvelopeCarryRulesCompanion Function({
      Value<String> envelopeId,
      Value<String> ownerId,
      Value<String> rule,
      Value<int> rowid,
    });

class $EnvelopeCarryRulesFilterComposer
    extends Composer<_$AppDatabase, EnvelopeCarryRules> {
  $EnvelopeCarryRulesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnFilters(column),
  );
}

class $EnvelopeCarryRulesOrderingComposer
    extends Composer<_$AppDatabase, EnvelopeCarryRules> {
  $EnvelopeCarryRulesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnOrderings(column),
  );
}

class $EnvelopeCarryRulesAnnotationComposer
    extends Composer<_$AppDatabase, EnvelopeCarryRules> {
  $EnvelopeCarryRulesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get rule =>
      $composableBuilder(column: $table.rule, builder: (column) => column);
}

class $EnvelopeCarryRulesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          EnvelopeCarryRules,
          EnvelopeCarryRuleRow,
          $EnvelopeCarryRulesFilterComposer,
          $EnvelopeCarryRulesOrderingComposer,
          $EnvelopeCarryRulesAnnotationComposer,
          $EnvelopeCarryRulesCreateCompanionBuilder,
          $EnvelopeCarryRulesUpdateCompanionBuilder,
          (
            EnvelopeCarryRuleRow,
            BaseReferences<
              _$AppDatabase,
              EnvelopeCarryRules,
              EnvelopeCarryRuleRow
            >,
          ),
          EnvelopeCarryRuleRow,
          PrefetchHooks Function()
        > {
  $EnvelopeCarryRulesTableManager(_$AppDatabase db, EnvelopeCarryRules table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EnvelopeCarryRulesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EnvelopeCarryRulesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EnvelopeCarryRulesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> envelopeId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> rule = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EnvelopeCarryRulesCompanion(
                envelopeId: envelopeId,
                ownerId: ownerId,
                rule: rule,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String envelopeId,
                required String ownerId,
                required String rule,
                Value<int> rowid = const Value.absent(),
              }) => EnvelopeCarryRulesCompanion.insert(
                envelopeId: envelopeId,
                ownerId: ownerId,
                rule: rule,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<EnvelopeCarryRules, EnvelopeCarryRuleRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    EnvelopeCarryRules,
                    EnvelopeCarryRuleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $EnvelopeCarryRulesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      EnvelopeCarryRules,
      EnvelopeCarryRuleRow,
      $EnvelopeCarryRulesFilterComposer,
      $EnvelopeCarryRulesOrderingComposer,
      $EnvelopeCarryRulesAnnotationComposer,
      $EnvelopeCarryRulesCreateCompanionBuilder,
      $EnvelopeCarryRulesUpdateCompanionBuilder,
      (
        EnvelopeCarryRuleRow,
        BaseReferences<_$AppDatabase, EnvelopeCarryRules, EnvelopeCarryRuleRow>,
      ),
      EnvelopeCarryRuleRow,
      PrefetchHooks Function()
    >;
typedef $CycleClosuresCreateCompanionBuilder = CycleClosuresCompanion Function({
  required String id,
  required String ownerId,
  required String cycleStart,
  required String cycleEnd,
  required int closedAt,
  Value<int> rowid,
});
typedef $CycleClosuresUpdateCompanionBuilder = CycleClosuresCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> cycleStart,
  Value<String> cycleEnd,
  Value<int> closedAt,
  Value<int> rowid,
});

final class $CycleClosuresReferences
    extends BaseReferences<_$AppDatabase, CycleClosures, CycleClosureRow> {
  $CycleClosuresReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('cycle_closures__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CycleClosuresFilterComposer
    extends Composer<_$AppDatabase, CycleClosures> {
  $CycleClosuresFilterComposer({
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

  ColumnFilters<String> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cycleEnd => $composableBuilder(
    column: $table.cycleEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CycleClosuresOrderingComposer
    extends Composer<_$AppDatabase, CycleClosures> {
  $CycleClosuresOrderingComposer({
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

  ColumnOrderings<String> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycleEnd => $composableBuilder(
    column: $table.cycleEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CycleClosuresAnnotationComposer
    extends Composer<_$AppDatabase, CycleClosures> {
  $CycleClosuresAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cycleStart => $composableBuilder(
    column: $table.cycleStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cycleEnd =>
      $composableBuilder(column: $table.cycleEnd, builder: (column) => column);

  GeneratedColumn<int> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CycleClosuresTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          CycleClosures,
          CycleClosureRow,
          $CycleClosuresFilterComposer,
          $CycleClosuresOrderingComposer,
          $CycleClosuresAnnotationComposer,
          $CycleClosuresCreateCompanionBuilder,
          $CycleClosuresUpdateCompanionBuilder,
          (CycleClosureRow, $CycleClosuresReferences),
          CycleClosureRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $CycleClosuresTableManager(_$AppDatabase db, CycleClosures table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CycleClosuresFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CycleClosuresOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CycleClosuresAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> cycleStart = const Value.absent(),
                Value<String> cycleEnd = const Value.absent(),
                Value<int> closedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleClosuresCompanion(
                id: id,
                ownerId: ownerId,
                cycleStart: cycleStart,
                cycleEnd: cycleEnd,
                closedAt: closedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String cycleStart,
                required String cycleEnd,
                required int closedAt,
                Value<int> rowid = const Value.absent(),
              }) => CycleClosuresCompanion.insert(
                id: id,
                ownerId: ownerId,
                cycleStart: cycleStart,
                cycleEnd: cycleEnd,
                closedAt: closedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CycleClosures, CycleClosureRow>(table),
                  $CycleClosuresReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $CycleClosuresReferences._ownerIdTable(
                          db,
                        ),
                        referencedColumn: $CycleClosuresReferences
                            ._ownerIdTable(db)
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

typedef $CycleClosuresProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      CycleClosures,
      CycleClosureRow,
      $CycleClosuresFilterComposer,
      $CycleClosuresOrderingComposer,
      $CycleClosuresAnnotationComposer,
      $CycleClosuresCreateCompanionBuilder,
      $CycleClosuresUpdateCompanionBuilder,
      (CycleClosureRow, $CycleClosuresReferences),
      CycleClosureRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $CycleClosureLinesCreateCompanionBuilder =
    CycleClosureLinesCompanion Function({
      required String closureId,
      required int lineNo,
      required String ownerId,
      Value<String?> envelopeId,
      required String opening,
      required String inflows,
      required String outflows,
      required String closing,
      required String toSavings,
      required String retained,
      Value<String?> overrunCause,
      Value<int> rowid,
    });
typedef $CycleClosureLinesUpdateCompanionBuilder =
    CycleClosureLinesCompanion Function({
      Value<String> closureId,
      Value<int> lineNo,
      Value<String> ownerId,
      Value<String?> envelopeId,
      Value<String> opening,
      Value<String> inflows,
      Value<String> outflows,
      Value<String> closing,
      Value<String> toSavings,
      Value<String> retained,
      Value<String?> overrunCause,
      Value<int> rowid,
    });

class $CycleClosureLinesFilterComposer
    extends Composer<_$AppDatabase, CycleClosureLines> {
  $CycleClosureLinesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get closureId => $composableBuilder(
    column: $table.closureId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inflows => $composableBuilder(
    column: $table.inflows,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outflows => $composableBuilder(
    column: $table.outflows,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get closing => $composableBuilder(
    column: $table.closing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toSavings => $composableBuilder(
    column: $table.toSavings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get retained => $composableBuilder(
    column: $table.retained,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overrunCause => $composableBuilder(
    column: $table.overrunCause,
    builder: (column) => ColumnFilters(column),
  );
}

class $CycleClosureLinesOrderingComposer
    extends Composer<_$AppDatabase, CycleClosureLines> {
  $CycleClosureLinesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get closureId => $composableBuilder(
    column: $table.closureId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opening => $composableBuilder(
    column: $table.opening,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inflows => $composableBuilder(
    column: $table.inflows,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outflows => $composableBuilder(
    column: $table.outflows,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get closing => $composableBuilder(
    column: $table.closing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toSavings => $composableBuilder(
    column: $table.toSavings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get retained => $composableBuilder(
    column: $table.retained,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overrunCause => $composableBuilder(
    column: $table.overrunCause,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CycleClosureLinesAnnotationComposer
    extends Composer<_$AppDatabase, CycleClosureLines> {
  $CycleClosureLinesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get closureId =>
      $composableBuilder(column: $table.closureId, builder: (column) => column);

  GeneratedColumn<int> get lineNo =>
      $composableBuilder(column: $table.lineNo, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get opening =>
      $composableBuilder(column: $table.opening, builder: (column) => column);

  GeneratedColumn<String> get inflows =>
      $composableBuilder(column: $table.inflows, builder: (column) => column);

  GeneratedColumn<String> get outflows =>
      $composableBuilder(column: $table.outflows, builder: (column) => column);

  GeneratedColumn<String> get closing =>
      $composableBuilder(column: $table.closing, builder: (column) => column);

  GeneratedColumn<String> get toSavings =>
      $composableBuilder(column: $table.toSavings, builder: (column) => column);

  GeneratedColumn<String> get retained =>
      $composableBuilder(column: $table.retained, builder: (column) => column);

  GeneratedColumn<String> get overrunCause => $composableBuilder(
    column: $table.overrunCause,
    builder: (column) => column,
  );
}

class $CycleClosureLinesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          CycleClosureLines,
          CycleClosureLineRow,
          $CycleClosureLinesFilterComposer,
          $CycleClosureLinesOrderingComposer,
          $CycleClosureLinesAnnotationComposer,
          $CycleClosureLinesCreateCompanionBuilder,
          $CycleClosureLinesUpdateCompanionBuilder,
          (
            CycleClosureLineRow,
            BaseReferences<
              _$AppDatabase,
              CycleClosureLines,
              CycleClosureLineRow
            >,
          ),
          CycleClosureLineRow,
          PrefetchHooks Function()
        > {
  $CycleClosureLinesTableManager(_$AppDatabase db, CycleClosureLines table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CycleClosureLinesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CycleClosureLinesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CycleClosureLinesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> closureId = const Value.absent(),
                Value<int> lineNo = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String?> envelopeId = const Value.absent(),
                Value<String> opening = const Value.absent(),
                Value<String> inflows = const Value.absent(),
                Value<String> outflows = const Value.absent(),
                Value<String> closing = const Value.absent(),
                Value<String> toSavings = const Value.absent(),
                Value<String> retained = const Value.absent(),
                Value<String?> overrunCause = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleClosureLinesCompanion(
                closureId: closureId,
                lineNo: lineNo,
                ownerId: ownerId,
                envelopeId: envelopeId,
                opening: opening,
                inflows: inflows,
                outflows: outflows,
                closing: closing,
                toSavings: toSavings,
                retained: retained,
                overrunCause: overrunCause,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String closureId,
                required int lineNo,
                required String ownerId,
                Value<String?> envelopeId = const Value.absent(),
                required String opening,
                required String inflows,
                required String outflows,
                required String closing,
                required String toSavings,
                required String retained,
                Value<String?> overrunCause = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleClosureLinesCompanion.insert(
                closureId: closureId,
                lineNo: lineNo,
                ownerId: ownerId,
                envelopeId: envelopeId,
                opening: opening,
                inflows: inflows,
                outflows: outflows,
                closing: closing,
                toSavings: toSavings,
                retained: retained,
                overrunCause: overrunCause,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CycleClosureLines, CycleClosureLineRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    CycleClosureLines,
                    CycleClosureLineRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $CycleClosureLinesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      CycleClosureLines,
      CycleClosureLineRow,
      $CycleClosureLinesFilterComposer,
      $CycleClosureLinesOrderingComposer,
      $CycleClosureLinesAnnotationComposer,
      $CycleClosureLinesCreateCompanionBuilder,
      $CycleClosureLinesUpdateCompanionBuilder,
      (
        CycleClosureLineRow,
        BaseReferences<_$AppDatabase, CycleClosureLines, CycleClosureLineRow>,
      ),
      CycleClosureLineRow,
      PrefetchHooks Function()
    >;
typedef $ClosureMovementsCreateCompanionBuilder =
    ClosureMovementsCompanion Function({
      required String closureId,
      required String movementId,
      required String ownerId,
      Value<int> rowid,
    });
typedef $ClosureMovementsUpdateCompanionBuilder =
    ClosureMovementsCompanion Function({
      Value<String> closureId,
      Value<String> movementId,
      Value<String> ownerId,
      Value<int> rowid,
    });

class $ClosureMovementsFilterComposer
    extends Composer<_$AppDatabase, ClosureMovements> {
  $ClosureMovementsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get closureId => $composableBuilder(
    column: $table.closureId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );
}

class $ClosureMovementsOrderingComposer
    extends Composer<_$AppDatabase, ClosureMovements> {
  $ClosureMovementsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get closureId => $composableBuilder(
    column: $table.closureId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ClosureMovementsAnnotationComposer
    extends Composer<_$AppDatabase, ClosureMovements> {
  $ClosureMovementsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get closureId =>
      $composableBuilder(column: $table.closureId, builder: (column) => column);

  GeneratedColumn<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);
}

class $ClosureMovementsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          ClosureMovements,
          ClosureMovementRow,
          $ClosureMovementsFilterComposer,
          $ClosureMovementsOrderingComposer,
          $ClosureMovementsAnnotationComposer,
          $ClosureMovementsCreateCompanionBuilder,
          $ClosureMovementsUpdateCompanionBuilder,
          (
            ClosureMovementRow,
            BaseReferences<_$AppDatabase, ClosureMovements, ClosureMovementRow>,
          ),
          ClosureMovementRow,
          PrefetchHooks Function()
        > {
  $ClosureMovementsTableManager(_$AppDatabase db, ClosureMovements table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ClosureMovementsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ClosureMovementsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ClosureMovementsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> closureId = const Value.absent(),
                Value<String> movementId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClosureMovementsCompanion(
                closureId: closureId,
                movementId: movementId,
                ownerId: ownerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String closureId,
                required String movementId,
                required String ownerId,
                Value<int> rowid = const Value.absent(),
              }) => ClosureMovementsCompanion.insert(
                closureId: closureId,
                movementId: movementId,
                ownerId: ownerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ClosureMovements, ClosureMovementRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    ClosureMovements,
                    ClosureMovementRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ClosureMovementsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      ClosureMovements,
      ClosureMovementRow,
      $ClosureMovementsFilterComposer,
      $ClosureMovementsOrderingComposer,
      $ClosureMovementsAnnotationComposer,
      $ClosureMovementsCreateCompanionBuilder,
      $ClosureMovementsUpdateCompanionBuilder,
      (
        ClosureMovementRow,
        BaseReferences<_$AppDatabase, ClosureMovements, ClosureMovementRow>,
      ),
      ClosureMovementRow,
      PrefetchHooks Function()
    >;
typedef $DerogationsCreateCompanionBuilder = DerogationsCompanion Function({
  required String id,
  required String ownerId,
  required String movementId,
  required int amountMinor,
  required String reason,
  required int createdAt,
  Value<int> rowid,
});
typedef $DerogationsUpdateCompanionBuilder = DerogationsCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> movementId,
  Value<int> amountMinor,
  Value<String> reason,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $DerogationsReferences
    extends BaseReferences<_$AppDatabase, Derogations, DerogationRow> {
  $DerogationsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('derogations__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $DerogationsFilterComposer extends Composer<_$AppDatabase, Derogations> {
  $DerogationsFilterComposer({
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

  ColumnFilters<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DerogationsOrderingComposer
    extends Composer<_$AppDatabase, Derogations> {
  $DerogationsOrderingComposer({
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

  ColumnOrderings<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DerogationsAnnotationComposer
    extends Composer<_$AppDatabase, Derogations> {
  $DerogationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $DerogationsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Derogations,
          DerogationRow,
          $DerogationsFilterComposer,
          $DerogationsOrderingComposer,
          $DerogationsAnnotationComposer,
          $DerogationsCreateCompanionBuilder,
          $DerogationsUpdateCompanionBuilder,
          (DerogationRow, $DerogationsReferences),
          DerogationRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $DerogationsTableManager(_$AppDatabase db, Derogations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DerogationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DerogationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DerogationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> movementId = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DerogationsCompanion(
                id: id,
                ownerId: ownerId,
                movementId: movementId,
                amountMinor: amountMinor,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String movementId,
                required int amountMinor,
                required String reason,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DerogationsCompanion.insert(
                id: id,
                ownerId: ownerId,
                movementId: movementId,
                amountMinor: amountMinor,
                reason: reason,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Derogations, DerogationRow>(table),
                  $DerogationsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $DerogationsReferences._ownerIdTable(
                          db,
                        ),
                        referencedColumn: $DerogationsReferences
                            ._ownerIdTable(db)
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

typedef $DerogationsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Derogations,
      DerogationRow,
      $DerogationsFilterComposer,
      $DerogationsOrderingComposer,
      $DerogationsAnnotationComposer,
      $DerogationsCreateCompanionBuilder,
      $DerogationsUpdateCompanionBuilder,
      (DerogationRow, $DerogationsReferences),
      DerogationRow,
      PrefetchHooks Function({bool ownerId})
    >;
typedef $AllocationRulesCreateCompanionBuilder =
    AllocationRulesCompanion Function({
      required String policyId,
      required String ownerId,
      required String envelopeId,
      required int sortRank,
      required int basisPoints,
      Value<int> rowid,
    });
typedef $AllocationRulesUpdateCompanionBuilder =
    AllocationRulesCompanion Function({
      Value<String> policyId,
      Value<String> ownerId,
      Value<String> envelopeId,
      Value<int> sortRank,
      Value<int> basisPoints,
      Value<int> rowid,
    });

class $AllocationRulesFilterComposer
    extends Composer<_$AppDatabase, AllocationRules> {
  $AllocationRulesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get policyId => $composableBuilder(
    column: $table.policyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortRank => $composableBuilder(
    column: $table.sortRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get basisPoints => $composableBuilder(
    column: $table.basisPoints,
    builder: (column) => ColumnFilters(column),
  );
}

class $AllocationRulesOrderingComposer
    extends Composer<_$AppDatabase, AllocationRules> {
  $AllocationRulesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get policyId => $composableBuilder(
    column: $table.policyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortRank => $composableBuilder(
    column: $table.sortRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get basisPoints => $composableBuilder(
    column: $table.basisPoints,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AllocationRulesAnnotationComposer
    extends Composer<_$AppDatabase, AllocationRules> {
  $AllocationRulesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get policyId =>
      $composableBuilder(column: $table.policyId, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortRank =>
      $composableBuilder(column: $table.sortRank, builder: (column) => column);

  GeneratedColumn<int> get basisPoints => $composableBuilder(
    column: $table.basisPoints,
    builder: (column) => column,
  );
}

class $AllocationRulesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AllocationRules,
          AllocationRuleRow,
          $AllocationRulesFilterComposer,
          $AllocationRulesOrderingComposer,
          $AllocationRulesAnnotationComposer,
          $AllocationRulesCreateCompanionBuilder,
          $AllocationRulesUpdateCompanionBuilder,
          (
            AllocationRuleRow,
            BaseReferences<_$AppDatabase, AllocationRules, AllocationRuleRow>,
          ),
          AllocationRuleRow,
          PrefetchHooks Function()
        > {
  $AllocationRulesTableManager(_$AppDatabase db, AllocationRules table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AllocationRulesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AllocationRulesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AllocationRulesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> policyId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> envelopeId = const Value.absent(),
                Value<int> sortRank = const Value.absent(),
                Value<int> basisPoints = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationRulesCompanion(
                policyId: policyId,
                ownerId: ownerId,
                envelopeId: envelopeId,
                sortRank: sortRank,
                basisPoints: basisPoints,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String policyId,
                required String ownerId,
                required String envelopeId,
                required int sortRank,
                required int basisPoints,
                Value<int> rowid = const Value.absent(),
              }) => AllocationRulesCompanion.insert(
                policyId: policyId,
                ownerId: ownerId,
                envelopeId: envelopeId,
                sortRank: sortRank,
                basisPoints: basisPoints,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AllocationRules, AllocationRuleRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    AllocationRules,
                    AllocationRuleRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AllocationRulesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AllocationRules,
      AllocationRuleRow,
      $AllocationRulesFilterComposer,
      $AllocationRulesOrderingComposer,
      $AllocationRulesAnnotationComposer,
      $AllocationRulesCreateCompanionBuilder,
      $AllocationRulesUpdateCompanionBuilder,
      (
        AllocationRuleRow,
        BaseReferences<_$AppDatabase, AllocationRules, AllocationRuleRow>,
      ),
      AllocationRuleRow,
      PrefetchHooks Function()
    >;
typedef $BudgetLinesCreateCompanionBuilder = BudgetLinesCompanion Function({
  required String movementId,
  required int lineNo,
  required String ownerId,
  required String walletId,
  Value<String?> envelopeId,
  required int amountMinor,
  Value<int> rowid,
});
typedef $BudgetLinesUpdateCompanionBuilder = BudgetLinesCompanion Function({
  Value<String> movementId,
  Value<int> lineNo,
  Value<String> ownerId,
  Value<String> walletId,
  Value<String?> envelopeId,
  Value<int> amountMinor,
  Value<int> rowid,
});

class $BudgetLinesFilterComposer extends Composer<_$AppDatabase, BudgetLines> {
  $BudgetLinesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );
}

class $BudgetLinesOrderingComposer
    extends Composer<_$AppDatabase, BudgetLines> {
  $BudgetLinesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $BudgetLinesAnnotationComposer
    extends Composer<_$AppDatabase, BudgetLines> {
  $BudgetLinesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lineNo =>
      $composableBuilder(column: $table.lineNo, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get walletId =>
      $composableBuilder(column: $table.walletId, builder: (column) => column);

  GeneratedColumn<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );
}

class $BudgetLinesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          BudgetLines,
          BudgetLineRow,
          $BudgetLinesFilterComposer,
          $BudgetLinesOrderingComposer,
          $BudgetLinesAnnotationComposer,
          $BudgetLinesCreateCompanionBuilder,
          $BudgetLinesUpdateCompanionBuilder,
          (
            BudgetLineRow,
            BaseReferences<_$AppDatabase, BudgetLines, BudgetLineRow>,
          ),
          BudgetLineRow,
          PrefetchHooks Function()
        > {
  $BudgetLinesTableManager(_$AppDatabase db, BudgetLines table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BudgetLinesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BudgetLinesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BudgetLinesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> movementId = const Value.absent(),
                Value<int> lineNo = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> walletId = const Value.absent(),
                Value<String?> envelopeId = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetLinesCompanion(
                movementId: movementId,
                lineNo: lineNo,
                ownerId: ownerId,
                walletId: walletId,
                envelopeId: envelopeId,
                amountMinor: amountMinor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String movementId,
                required int lineNo,
                required String ownerId,
                required String walletId,
                Value<String?> envelopeId = const Value.absent(),
                required int amountMinor,
                Value<int> rowid = const Value.absent(),
              }) => BudgetLinesCompanion.insert(
                movementId: movementId,
                lineNo: lineNo,
                ownerId: ownerId,
                walletId: walletId,
                envelopeId: envelopeId,
                amountMinor: amountMinor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<BudgetLines, BudgetLineRow>(table),
                  BaseReferences<_$AppDatabase, BudgetLines, BudgetLineRow>(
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

typedef $BudgetLinesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      BudgetLines,
      BudgetLineRow,
      $BudgetLinesFilterComposer,
      $BudgetLinesOrderingComposer,
      $BudgetLinesAnnotationComposer,
      $BudgetLinesCreateCompanionBuilder,
      $BudgetLinesUpdateCompanionBuilder,
      (
        BudgetLineRow,
        BaseReferences<_$AppDatabase, BudgetLines, BudgetLineRow>,
      ),
      BudgetLineRow,
      PrefetchHooks Function()
    >;
typedef $AllocationResidualsCreateCompanionBuilder =
    AllocationResidualsCompanion Function({
      required String movementId,
      required String ownerId,
      required String envelopeId,
      required int residual,
      Value<int> rowid,
    });
typedef $AllocationResidualsUpdateCompanionBuilder =
    AllocationResidualsCompanion Function({
      Value<String> movementId,
      Value<String> ownerId,
      Value<String> envelopeId,
      Value<int> residual,
      Value<int> rowid,
    });

class $AllocationResidualsFilterComposer
    extends Composer<_$AppDatabase, AllocationResiduals> {
  $AllocationResidualsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get residual => $composableBuilder(
    column: $table.residual,
    builder: (column) => ColumnFilters(column),
  );
}

class $AllocationResidualsOrderingComposer
    extends Composer<_$AppDatabase, AllocationResiduals> {
  $AllocationResidualsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get residual => $composableBuilder(
    column: $table.residual,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AllocationResidualsAnnotationComposer
    extends Composer<_$AppDatabase, AllocationResiduals> {
  $AllocationResidualsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get movementId => $composableBuilder(
    column: $table.movementId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get envelopeId => $composableBuilder(
    column: $table.envelopeId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get residual =>
      $composableBuilder(column: $table.residual, builder: (column) => column);
}

class $AllocationResidualsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AllocationResiduals,
          AllocationResidualRow,
          $AllocationResidualsFilterComposer,
          $AllocationResidualsOrderingComposer,
          $AllocationResidualsAnnotationComposer,
          $AllocationResidualsCreateCompanionBuilder,
          $AllocationResidualsUpdateCompanionBuilder,
          (
            AllocationResidualRow,
            BaseReferences<
              _$AppDatabase,
              AllocationResiduals,
              AllocationResidualRow
            >,
          ),
          AllocationResidualRow,
          PrefetchHooks Function()
        > {
  $AllocationResidualsTableManager(_$AppDatabase db, AllocationResiduals table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AllocationResidualsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AllocationResidualsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AllocationResidualsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> movementId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> envelopeId = const Value.absent(),
                Value<int> residual = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllocationResidualsCompanion(
                movementId: movementId,
                ownerId: ownerId,
                envelopeId: envelopeId,
                residual: residual,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String movementId,
                required String ownerId,
                required String envelopeId,
                required int residual,
                Value<int> rowid = const Value.absent(),
              }) => AllocationResidualsCompanion.insert(
                movementId: movementId,
                ownerId: ownerId,
                envelopeId: envelopeId,
                residual: residual,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AllocationResiduals, AllocationResidualRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    AllocationResiduals,
                    AllocationResidualRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AllocationResidualsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AllocationResiduals,
      AllocationResidualRow,
      $AllocationResidualsFilterComposer,
      $AllocationResidualsOrderingComposer,
      $AllocationResidualsAnnotationComposer,
      $AllocationResidualsCreateCompanionBuilder,
      $AllocationResidualsUpdateCompanionBuilder,
      (
        AllocationResidualRow,
        BaseReferences<
          _$AppDatabase,
          AllocationResiduals,
          AllocationResidualRow
        >,
      ),
      AllocationResidualRow,
      PrefetchHooks Function()
    >;
typedef $AppSettingsCreateCompanionBuilder = AppSettingsCompanion Function({
  required String name,
  required String value,
  required int updatedAt,
  Value<int> rowid,
});
typedef $AppSettingsUpdateCompanionBuilder = AppSettingsCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $AppSettingsFilterComposer extends Composer<_$AppDatabase, AppSettings> {
  $AppSettingsFilterComposer({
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

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AppSettingsOrderingComposer
    extends Composer<_$AppDatabase, AppSettings> {
  $AppSettingsOrderingComposer({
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

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AppSettingsAnnotationComposer
    extends Composer<_$AppDatabase, AppSettings> {
  $AppSettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $AppSettingsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AppSettings,
          AppSettingRow,
          $AppSettingsFilterComposer,
          $AppSettingsOrderingComposer,
          $AppSettingsAnnotationComposer,
          $AppSettingsCreateCompanionBuilder,
          $AppSettingsUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, AppSettings, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $AppSettingsTableManager(_$AppDatabase db, AppSettings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AppSettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AppSettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AppSettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                name: name,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                name: name,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AppSettings, AppSettingRow>(table),
                  BaseReferences<_$AppDatabase, AppSettings, AppSettingRow>(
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

typedef $AppSettingsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AppSettings,
      AppSettingRow,
      $AppSettingsFilterComposer,
      $AppSettingsOrderingComposer,
      $AppSettingsAnnotationComposer,
      $AppSettingsCreateCompanionBuilder,
      $AppSettingsUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, AppSettings, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $RecoveryKeysCreateCompanionBuilder = RecoveryKeysCompanion Function({
  required String id,
  required Uint8List keyMaterial,
  required String fingerprint,
  required int createdAt,
  Value<int?> confirmedAt,
  Value<int?> retiredAt,
  Value<int> rowid,
});
typedef $RecoveryKeysUpdateCompanionBuilder = RecoveryKeysCompanion Function({
  Value<String> id,
  Value<Uint8List> keyMaterial,
  Value<String> fingerprint,
  Value<int> createdAt,
  Value<int?> confirmedAt,
  Value<int?> retiredAt,
  Value<int> rowid,
});

class $RecoveryKeysFilterComposer
    extends Composer<_$AppDatabase, RecoveryKeys> {
  $RecoveryKeysFilterComposer({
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

  ColumnFilters<Uint8List> get keyMaterial => $composableBuilder(
    column: $table.keyMaterial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retiredAt => $composableBuilder(
    column: $table.retiredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $RecoveryKeysOrderingComposer
    extends Composer<_$AppDatabase, RecoveryKeys> {
  $RecoveryKeysOrderingComposer({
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

  ColumnOrderings<Uint8List> get keyMaterial => $composableBuilder(
    column: $table.keyMaterial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retiredAt => $composableBuilder(
    column: $table.retiredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $RecoveryKeysAnnotationComposer
    extends Composer<_$AppDatabase, RecoveryKeys> {
  $RecoveryKeysAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get keyMaterial => $composableBuilder(
    column: $table.keyMaterial,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get confirmedAt => $composableBuilder(
    column: $table.confirmedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retiredAt =>
      $composableBuilder(column: $table.retiredAt, builder: (column) => column);
}

class $RecoveryKeysTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          RecoveryKeys,
          RecoveryKeyRow,
          $RecoveryKeysFilterComposer,
          $RecoveryKeysOrderingComposer,
          $RecoveryKeysAnnotationComposer,
          $RecoveryKeysCreateCompanionBuilder,
          $RecoveryKeysUpdateCompanionBuilder,
          (
            RecoveryKeyRow,
            BaseReferences<_$AppDatabase, RecoveryKeys, RecoveryKeyRow>,
          ),
          RecoveryKeyRow,
          PrefetchHooks Function()
        > {
  $RecoveryKeysTableManager(_$AppDatabase db, RecoveryKeys table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RecoveryKeysFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RecoveryKeysOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RecoveryKeysAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> keyMaterial = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> confirmedAt = const Value.absent(),
                Value<int?> retiredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecoveryKeysCompanion(
                id: id,
                keyMaterial: keyMaterial,
                fingerprint: fingerprint,
                createdAt: createdAt,
                confirmedAt: confirmedAt,
                retiredAt: retiredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List keyMaterial,
                required String fingerprint,
                required int createdAt,
                Value<int?> confirmedAt = const Value.absent(),
                Value<int?> retiredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecoveryKeysCompanion.insert(
                id: id,
                keyMaterial: keyMaterial,
                fingerprint: fingerprint,
                createdAt: createdAt,
                confirmedAt: confirmedAt,
                retiredAt: retiredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<RecoveryKeys, RecoveryKeyRow>(table),
                  BaseReferences<_$AppDatabase, RecoveryKeys, RecoveryKeyRow>(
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

typedef $RecoveryKeysProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      RecoveryKeys,
      RecoveryKeyRow,
      $RecoveryKeysFilterComposer,
      $RecoveryKeysOrderingComposer,
      $RecoveryKeysAnnotationComposer,
      $RecoveryKeysCreateCompanionBuilder,
      $RecoveryKeysUpdateCompanionBuilder,
      (
        RecoveryKeyRow,
        BaseReferences<_$AppDatabase, RecoveryKeys, RecoveryKeyRow>,
      ),
      RecoveryKeyRow,
      PrefetchHooks Function()
    >;
typedef $TransactionCivilDatesCreateCompanionBuilder =
    TransactionCivilDatesCompanion Function({
      required String transactionId,
      required String ownerId,
      required String occurredOn,
      required String timeZone,
      required String source,
      Value<int> rowid,
    });
typedef $TransactionCivilDatesUpdateCompanionBuilder =
    TransactionCivilDatesCompanion Function({
      Value<String> transactionId,
      Value<String> ownerId,
      Value<String> occurredOn,
      Value<String> timeZone,
      Value<String> source,
      Value<int> rowid,
    });

class $TransactionCivilDatesFilterComposer
    extends Composer<_$AppDatabase, TransactionCivilDates> {
  $TransactionCivilDatesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $TransactionCivilDatesOrderingComposer
    extends Composer<_$AppDatabase, TransactionCivilDates> {
  $TransactionCivilDatesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TransactionCivilDatesAnnotationComposer
    extends Composer<_$AppDatabase, TransactionCivilDates> {
  $TransactionCivilDatesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get occurredOn => $composableBuilder(
    column: $table.occurredOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $TransactionCivilDatesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TransactionCivilDates,
          TransactionCivilDateRow,
          $TransactionCivilDatesFilterComposer,
          $TransactionCivilDatesOrderingComposer,
          $TransactionCivilDatesAnnotationComposer,
          $TransactionCivilDatesCreateCompanionBuilder,
          $TransactionCivilDatesUpdateCompanionBuilder,
          (
            TransactionCivilDateRow,
            BaseReferences<
              _$AppDatabase,
              TransactionCivilDates,
              TransactionCivilDateRow
            >,
          ),
          TransactionCivilDateRow,
          PrefetchHooks Function()
        > {
  $TransactionCivilDatesTableManager(
    _$AppDatabase db,
    TransactionCivilDates table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionCivilDatesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionCivilDatesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransactionCivilDatesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> transactionId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> occurredOn = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionCivilDatesCompanion(
                transactionId: transactionId,
                ownerId: ownerId,
                occurredOn: occurredOn,
                timeZone: timeZone,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String transactionId,
                required String ownerId,
                required String occurredOn,
                required String timeZone,
                required String source,
                Value<int> rowid = const Value.absent(),
              }) => TransactionCivilDatesCompanion.insert(
                transactionId: transactionId,
                ownerId: ownerId,
                occurredOn: occurredOn,
                timeZone: timeZone,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TransactionCivilDates, TransactionCivilDateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    TransactionCivilDates,
                    TransactionCivilDateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TransactionCivilDatesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      TransactionCivilDates,
      TransactionCivilDateRow,
      $TransactionCivilDatesFilterComposer,
      $TransactionCivilDatesOrderingComposer,
      $TransactionCivilDatesAnnotationComposer,
      $TransactionCivilDatesCreateCompanionBuilder,
      $TransactionCivilDatesUpdateCompanionBuilder,
      (
        TransactionCivilDateRow,
        BaseReferences<
          _$AppDatabase,
          TransactionCivilDates,
          TransactionCivilDateRow
        >,
      ),
      TransactionCivilDateRow,
      PrefetchHooks Function()
    >;
typedef $TransactionDetailsCreateCompanionBuilder =
    TransactionDetailsCompanion Function({
      required String transactionId,
      required String ownerId,
      Value<String?> categoryId,
      Value<String?> categoryKind,
      Value<String?> note,
      Value<String?> noteSearch,
      Value<String?> refundOf,
      Value<String?> corrects,
      Value<int> rowid,
    });
typedef $TransactionDetailsUpdateCompanionBuilder =
    TransactionDetailsCompanion Function({
      Value<String> transactionId,
      Value<String> ownerId,
      Value<String?> categoryId,
      Value<String?> categoryKind,
      Value<String?> note,
      Value<String?> noteSearch,
      Value<String?> refundOf,
      Value<String?> corrects,
      Value<int> rowid,
    });

class $TransactionDetailsFilterComposer
    extends Composer<_$AppDatabase, TransactionDetails> {
  $TransactionDetailsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noteSearch => $composableBuilder(
    column: $table.noteSearch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refundOf => $composableBuilder(
    column: $table.refundOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corrects => $composableBuilder(
    column: $table.corrects,
    builder: (column) => ColumnFilters(column),
  );
}

class $TransactionDetailsOrderingComposer
    extends Composer<_$AppDatabase, TransactionDetails> {
  $TransactionDetailsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noteSearch => $composableBuilder(
    column: $table.noteSearch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refundOf => $composableBuilder(
    column: $table.refundOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corrects => $composableBuilder(
    column: $table.corrects,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TransactionDetailsAnnotationComposer
    extends Composer<_$AppDatabase, TransactionDetails> {
  $TransactionDetailsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryKind => $composableBuilder(
    column: $table.categoryKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get noteSearch => $composableBuilder(
    column: $table.noteSearch,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refundOf =>
      $composableBuilder(column: $table.refundOf, builder: (column) => column);

  GeneratedColumn<String> get corrects =>
      $composableBuilder(column: $table.corrects, builder: (column) => column);
}

class $TransactionDetailsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TransactionDetails,
          TransactionDetailRow,
          $TransactionDetailsFilterComposer,
          $TransactionDetailsOrderingComposer,
          $TransactionDetailsAnnotationComposer,
          $TransactionDetailsCreateCompanionBuilder,
          $TransactionDetailsUpdateCompanionBuilder,
          (
            TransactionDetailRow,
            BaseReferences<
              _$AppDatabase,
              TransactionDetails,
              TransactionDetailRow
            >,
          ),
          TransactionDetailRow,
          PrefetchHooks Function()
        > {
  $TransactionDetailsTableManager(_$AppDatabase db, TransactionDetails table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionDetailsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionDetailsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransactionDetailsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> transactionId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> categoryKind = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> noteSearch = const Value.absent(),
                Value<String?> refundOf = const Value.absent(),
                Value<String?> corrects = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionDetailsCompanion(
                transactionId: transactionId,
                ownerId: ownerId,
                categoryId: categoryId,
                categoryKind: categoryKind,
                note: note,
                noteSearch: noteSearch,
                refundOf: refundOf,
                corrects: corrects,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String transactionId,
                required String ownerId,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> categoryKind = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> noteSearch = const Value.absent(),
                Value<String?> refundOf = const Value.absent(),
                Value<String?> corrects = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionDetailsCompanion.insert(
                transactionId: transactionId,
                ownerId: ownerId,
                categoryId: categoryId,
                categoryKind: categoryKind,
                note: note,
                noteSearch: noteSearch,
                refundOf: refundOf,
                corrects: corrects,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TransactionDetails, TransactionDetailRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    TransactionDetails,
                    TransactionDetailRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TransactionDetailsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      TransactionDetails,
      TransactionDetailRow,
      $TransactionDetailsFilterComposer,
      $TransactionDetailsOrderingComposer,
      $TransactionDetailsAnnotationComposer,
      $TransactionDetailsCreateCompanionBuilder,
      $TransactionDetailsUpdateCompanionBuilder,
      (
        TransactionDetailRow,
        BaseReferences<_$AppDatabase, TransactionDetails, TransactionDetailRow>,
      ),
      TransactionDetailRow,
      PrefetchHooks Function()
    >;
typedef $TransactionMetadataChangesCreateCompanionBuilder =
    TransactionMetadataChangesCompanion Function({
      Value<int> id,
      required String ownerId,
      required String transactionId,
      required String field,
      Value<String?> oldValue,
      Value<String?> newValue,
      required int changedAt,
    });
typedef $TransactionMetadataChangesUpdateCompanionBuilder =
    TransactionMetadataChangesCompanion Function({
      Value<int> id,
      Value<String> ownerId,
      Value<String> transactionId,
      Value<String> field,
      Value<String?> oldValue,
      Value<String?> newValue,
      Value<int> changedAt,
    });

class $TransactionMetadataChangesFilterComposer
    extends Composer<_$AppDatabase, TransactionMetadataChanges> {
  $TransactionMetadataChangesFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oldValue => $composableBuilder(
    column: $table.oldValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $TransactionMetadataChangesOrderingComposer
    extends Composer<_$AppDatabase, TransactionMetadataChanges> {
  $TransactionMetadataChangesOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get field => $composableBuilder(
    column: $table.field,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oldValue => $composableBuilder(
    column: $table.oldValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TransactionMetadataChangesAnnotationComposer
    extends Composer<_$AppDatabase, TransactionMetadataChanges> {
  $TransactionMetadataChangesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get field =>
      $composableBuilder(column: $table.field, builder: (column) => column);

  GeneratedColumn<String> get oldValue =>
      $composableBuilder(column: $table.oldValue, builder: (column) => column);

  GeneratedColumn<String> get newValue =>
      $composableBuilder(column: $table.newValue, builder: (column) => column);

  GeneratedColumn<int> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);
}

class $TransactionMetadataChangesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          TransactionMetadataChanges,
          TransactionMetadataChangeRow,
          $TransactionMetadataChangesFilterComposer,
          $TransactionMetadataChangesOrderingComposer,
          $TransactionMetadataChangesAnnotationComposer,
          $TransactionMetadataChangesCreateCompanionBuilder,
          $TransactionMetadataChangesUpdateCompanionBuilder,
          (
            TransactionMetadataChangeRow,
            BaseReferences<
              _$AppDatabase,
              TransactionMetadataChanges,
              TransactionMetadataChangeRow
            >,
          ),
          TransactionMetadataChangeRow,
          PrefetchHooks Function()
        > {
  $TransactionMetadataChangesTableManager(
    _$AppDatabase db,
    TransactionMetadataChanges table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransactionMetadataChangesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransactionMetadataChangesOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $TransactionMetadataChangesAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> field = const Value.absent(),
                Value<String?> oldValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                Value<int> changedAt = const Value.absent(),
              }) => TransactionMetadataChangesCompanion(
                id: id,
                ownerId: ownerId,
                transactionId: transactionId,
                field: field,
                oldValue: oldValue,
                newValue: newValue,
                changedAt: changedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String ownerId,
                required String transactionId,
                required String field,
                Value<String?> oldValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                required int changedAt,
              }) => TransactionMetadataChangesCompanion.insert(
                id: id,
                ownerId: ownerId,
                transactionId: transactionId,
                field: field,
                oldValue: oldValue,
                newValue: newValue,
                changedAt: changedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    TransactionMetadataChanges,
                    TransactionMetadataChangeRow
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    TransactionMetadataChanges,
                    TransactionMetadataChangeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TransactionMetadataChangesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      TransactionMetadataChanges,
      TransactionMetadataChangeRow,
      $TransactionMetadataChangesFilterComposer,
      $TransactionMetadataChangesOrderingComposer,
      $TransactionMetadataChangesAnnotationComposer,
      $TransactionMetadataChangesCreateCompanionBuilder,
      $TransactionMetadataChangesUpdateCompanionBuilder,
      (
        TransactionMetadataChangeRow,
        BaseReferences<
          _$AppDatabase,
          TransactionMetadataChanges,
          TransactionMetadataChangeRow
        >,
      ),
      TransactionMetadataChangeRow,
      PrefetchHooks Function()
    >;
typedef $JournalEntriesCreateCompanionBuilder =
    JournalEntriesCompanion Function({
      required String id,
      required String transactionId,
      required String ownerId,
      required String currency,
      Value<int> rowid,
    });
typedef $JournalEntriesUpdateCompanionBuilder =
    JournalEntriesCompanion Function({
      Value<String> id,
      Value<String> transactionId,
      Value<String> ownerId,
      Value<String> currency,
      Value<int> rowid,
    });

class $JournalEntriesFilterComposer
    extends Composer<_$AppDatabase, JournalEntries> {
  $JournalEntriesFilterComposer({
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

  ColumnFilters<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );
}

class $JournalEntriesOrderingComposer
    extends Composer<_$AppDatabase, JournalEntries> {
  $JournalEntriesOrderingComposer({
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

  ColumnOrderings<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );
}

class $JournalEntriesAnnotationComposer
    extends Composer<_$AppDatabase, JournalEntries> {
  $JournalEntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);
}

class $JournalEntriesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          JournalEntries,
          JournalEntryRow,
          $JournalEntriesFilterComposer,
          $JournalEntriesOrderingComposer,
          $JournalEntriesAnnotationComposer,
          $JournalEntriesCreateCompanionBuilder,
          $JournalEntriesUpdateCompanionBuilder,
          (
            JournalEntryRow,
            BaseReferences<_$AppDatabase, JournalEntries, JournalEntryRow>,
          ),
          JournalEntryRow,
          PrefetchHooks Function()
        > {
  $JournalEntriesTableManager(_$AppDatabase db, JournalEntries table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $JournalEntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $JournalEntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $JournalEntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalEntriesCompanion(
                id: id,
                transactionId: transactionId,
                ownerId: ownerId,
                currency: currency,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String transactionId,
                required String ownerId,
                required String currency,
                Value<int> rowid = const Value.absent(),
              }) => JournalEntriesCompanion.insert(
                id: id,
                transactionId: transactionId,
                ownerId: ownerId,
                currency: currency,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<JournalEntries, JournalEntryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    JournalEntries,
                    JournalEntryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $JournalEntriesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      JournalEntries,
      JournalEntryRow,
      $JournalEntriesFilterComposer,
      $JournalEntriesOrderingComposer,
      $JournalEntriesAnnotationComposer,
      $JournalEntriesCreateCompanionBuilder,
      $JournalEntriesUpdateCompanionBuilder,
      (
        JournalEntryRow,
        BaseReferences<_$AppDatabase, JournalEntries, JournalEntryRow>,
      ),
      JournalEntryRow,
      PrefetchHooks Function()
    >;
typedef $PostingsCreateCompanionBuilder = PostingsCompanion Function({
  required String id,
  required String entryId,
  required String ownerId,
  required String currency,
  required String accountId,
  required int lineNo,
  required String side,
  required int amountMinor,
  Value<int> rowid,
});
typedef $PostingsUpdateCompanionBuilder = PostingsCompanion Function({
  Value<String> id,
  Value<String> entryId,
  Value<String> ownerId,
  Value<String> currency,
  Value<String> accountId,
  Value<int> lineNo,
  Value<String> side,
  Value<int> amountMinor,
  Value<int> rowid,
});

class $PostingsFilterComposer extends Composer<_$AppDatabase, Postings> {
  $PostingsFilterComposer({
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

  ColumnFilters<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );
}

class $PostingsOrderingComposer extends Composer<_$AppDatabase, Postings> {
  $PostingsOrderingComposer({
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

  ColumnOrderings<String> get entryId => $composableBuilder(
    column: $table.entryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lineNo => $composableBuilder(
    column: $table.lineNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get side => $composableBuilder(
    column: $table.side,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PostingsAnnotationComposer extends Composer<_$AppDatabase, Postings> {
  $PostingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryId =>
      $composableBuilder(column: $table.entryId, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get lineNo =>
      $composableBuilder(column: $table.lineNo, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );
}

class $PostingsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Postings,
          PostingRow,
          $PostingsFilterComposer,
          $PostingsOrderingComposer,
          $PostingsAnnotationComposer,
          $PostingsCreateCompanionBuilder,
          $PostingsUpdateCompanionBuilder,
          (PostingRow, BaseReferences<_$AppDatabase, Postings, PostingRow>),
          PostingRow,
          PrefetchHooks Function()
        > {
  $PostingsTableManager(_$AppDatabase db, Postings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PostingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PostingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PostingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> lineNo = const Value.absent(),
                Value<String> side = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PostingsCompanion(
                id: id,
                entryId: entryId,
                ownerId: ownerId,
                currency: currency,
                accountId: accountId,
                lineNo: lineNo,
                side: side,
                amountMinor: amountMinor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String entryId,
                required String ownerId,
                required String currency,
                required String accountId,
                required int lineNo,
                required String side,
                required int amountMinor,
                Value<int> rowid = const Value.absent(),
              }) => PostingsCompanion.insert(
                id: id,
                entryId: entryId,
                ownerId: ownerId,
                currency: currency,
                accountId: accountId,
                lineNo: lineNo,
                side: side,
                amountMinor: amountMinor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Postings, PostingRow>(table),
                  BaseReferences<_$AppDatabase, Postings, PostingRow>(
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

typedef $PostingsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Postings,
      PostingRow,
      $PostingsFilterComposer,
      $PostingsOrderingComposer,
      $PostingsAnnotationComposer,
      $PostingsCreateCompanionBuilder,
      $PostingsUpdateCompanionBuilder,
      (PostingRow, BaseReferences<_$AppDatabase, Postings, PostingRow>),
      PostingRow,
      PrefetchHooks Function()
    >;
typedef $AccessInstrumentsCreateCompanionBuilder =
    AccessInstrumentsCompanion Function({
      required String id,
      required String ownerId,
      required String walletId,
      required String kind,
      required String label,
      required String status,
      required int createdAt,
      Value<int?> deactivatedAt,
      Value<int> rowid,
    });
typedef $AccessInstrumentsUpdateCompanionBuilder =
    AccessInstrumentsCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String> walletId,
      Value<String> kind,
      Value<String> label,
      Value<String> status,
      Value<int> createdAt,
      Value<int?> deactivatedAt,
      Value<int> rowid,
    });

class $AccessInstrumentsFilterComposer
    extends Composer<_$AppDatabase, AccessInstruments> {
  $AccessInstrumentsFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deactivatedAt => $composableBuilder(
    column: $table.deactivatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $AccessInstrumentsOrderingComposer
    extends Composer<_$AppDatabase, AccessInstruments> {
  $AccessInstrumentsOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deactivatedAt => $composableBuilder(
    column: $table.deactivatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AccessInstrumentsAnnotationComposer
    extends Composer<_$AppDatabase, AccessInstruments> {
  $AccessInstrumentsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get walletId =>
      $composableBuilder(column: $table.walletId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get deactivatedAt => $composableBuilder(
    column: $table.deactivatedAt,
    builder: (column) => column,
  );
}

class $AccessInstrumentsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AccessInstruments,
          AccessInstrumentRow,
          $AccessInstrumentsFilterComposer,
          $AccessInstrumentsOrderingComposer,
          $AccessInstrumentsAnnotationComposer,
          $AccessInstrumentsCreateCompanionBuilder,
          $AccessInstrumentsUpdateCompanionBuilder,
          (
            AccessInstrumentRow,
            BaseReferences<
              _$AppDatabase,
              AccessInstruments,
              AccessInstrumentRow
            >,
          ),
          AccessInstrumentRow,
          PrefetchHooks Function()
        > {
  $AccessInstrumentsTableManager(_$AppDatabase db, AccessInstruments table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AccessInstrumentsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AccessInstrumentsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AccessInstrumentsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> walletId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> deactivatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccessInstrumentsCompanion(
                id: id,
                ownerId: ownerId,
                walletId: walletId,
                kind: kind,
                label: label,
                status: status,
                createdAt: createdAt,
                deactivatedAt: deactivatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String walletId,
                required String kind,
                required String label,
                required String status,
                required int createdAt,
                Value<int?> deactivatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccessInstrumentsCompanion.insert(
                id: id,
                ownerId: ownerId,
                walletId: walletId,
                kind: kind,
                label: label,
                status: status,
                createdAt: createdAt,
                deactivatedAt: deactivatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AccessInstruments, AccessInstrumentRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    AccessInstruments,
                    AccessInstrumentRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AccessInstrumentsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AccessInstruments,
      AccessInstrumentRow,
      $AccessInstrumentsFilterComposer,
      $AccessInstrumentsOrderingComposer,
      $AccessInstrumentsAnnotationComposer,
      $AccessInstrumentsCreateCompanionBuilder,
      $AccessInstrumentsUpdateCompanionBuilder,
      (
        AccessInstrumentRow,
        BaseReferences<_$AppDatabase, AccessInstruments, AccessInstrumentRow>,
      ),
      AccessInstrumentRow,
      PrefetchHooks Function()
    >;
typedef $WalletStatusEventsCreateCompanionBuilder =
    WalletStatusEventsCompanion Function({
      required String id,
      required String ownerId,
      required String walletId,
      required String event,
      required int occurredAt,
      Value<int> rowid,
    });
typedef $WalletStatusEventsUpdateCompanionBuilder =
    WalletStatusEventsCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String> walletId,
      Value<String> event,
      Value<int> occurredAt,
      Value<int> rowid,
    });

class $WalletStatusEventsFilterComposer
    extends Composer<_$AppDatabase, WalletStatusEvents> {
  $WalletStatusEventsFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $WalletStatusEventsOrderingComposer
    extends Composer<_$AppDatabase, WalletStatusEvents> {
  $WalletStatusEventsOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $WalletStatusEventsAnnotationComposer
    extends Composer<_$AppDatabase, WalletStatusEvents> {
  $WalletStatusEventsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get walletId =>
      $composableBuilder(column: $table.walletId, builder: (column) => column);

  GeneratedColumn<String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );
}

class $WalletStatusEventsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          WalletStatusEvents,
          WalletStatusEventRow,
          $WalletStatusEventsFilterComposer,
          $WalletStatusEventsOrderingComposer,
          $WalletStatusEventsAnnotationComposer,
          $WalletStatusEventsCreateCompanionBuilder,
          $WalletStatusEventsUpdateCompanionBuilder,
          (
            WalletStatusEventRow,
            BaseReferences<
              _$AppDatabase,
              WalletStatusEvents,
              WalletStatusEventRow
            >,
          ),
          WalletStatusEventRow,
          PrefetchHooks Function()
        > {
  $WalletStatusEventsTableManager(_$AppDatabase db, WalletStatusEvents table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $WalletStatusEventsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $WalletStatusEventsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $WalletStatusEventsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> walletId = const Value.absent(),
                Value<String> event = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WalletStatusEventsCompanion(
                id: id,
                ownerId: ownerId,
                walletId: walletId,
                event: event,
                occurredAt: occurredAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String walletId,
                required String event,
                required int occurredAt,
                Value<int> rowid = const Value.absent(),
              }) => WalletStatusEventsCompanion.insert(
                id: id,
                ownerId: ownerId,
                walletId: walletId,
                event: event,
                occurredAt: occurredAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<WalletStatusEvents, WalletStatusEventRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    WalletStatusEvents,
                    WalletStatusEventRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $WalletStatusEventsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      WalletStatusEvents,
      WalletStatusEventRow,
      $WalletStatusEventsFilterComposer,
      $WalletStatusEventsOrderingComposer,
      $WalletStatusEventsAnnotationComposer,
      $WalletStatusEventsCreateCompanionBuilder,
      $WalletStatusEventsUpdateCompanionBuilder,
      (
        WalletStatusEventRow,
        BaseReferences<_$AppDatabase, WalletStatusEvents, WalletStatusEventRow>,
      ),
      WalletStatusEventRow,
      PrefetchHooks Function()
    >;
typedef $ReconciliationsCreateCompanionBuilder =
    ReconciliationsCompanion Function({
      required String id,
      required String ownerId,
      required String walletId,
      required int observedMinor,
      required int expectedMinor,
      required int ledgerMarker,
      required int checkedAt,
      required String status,
      Value<String?> reason,
      Value<String?> note,
      Value<String?> adjustmentTransactionId,
      Value<int?> adjustedAt,
      Value<int> rowid,
    });
typedef $ReconciliationsUpdateCompanionBuilder =
    ReconciliationsCompanion Function({
      Value<String> id,
      Value<String> ownerId,
      Value<String> walletId,
      Value<int> observedMinor,
      Value<int> expectedMinor,
      Value<int> ledgerMarker,
      Value<int> checkedAt,
      Value<String> status,
      Value<String?> reason,
      Value<String?> note,
      Value<String?> adjustmentTransactionId,
      Value<int?> adjustedAt,
      Value<int> rowid,
    });

class $ReconciliationsFilterComposer
    extends Composer<_$AppDatabase, Reconciliations> {
  $ReconciliationsFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get observedMinor => $composableBuilder(
    column: $table.observedMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedMinor => $composableBuilder(
    column: $table.expectedMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ledgerMarker => $composableBuilder(
    column: $table.ledgerMarker,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adjustmentTransactionId => $composableBuilder(
    column: $table.adjustmentTransactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get adjustedAt => $composableBuilder(
    column: $table.adjustedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $ReconciliationsOrderingComposer
    extends Composer<_$AppDatabase, Reconciliations> {
  $ReconciliationsOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get walletId => $composableBuilder(
    column: $table.walletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get observedMinor => $composableBuilder(
    column: $table.observedMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedMinor => $composableBuilder(
    column: $table.expectedMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ledgerMarker => $composableBuilder(
    column: $table.ledgerMarker,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adjustmentTransactionId => $composableBuilder(
    column: $table.adjustmentTransactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get adjustedAt => $composableBuilder(
    column: $table.adjustedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ReconciliationsAnnotationComposer
    extends Composer<_$AppDatabase, Reconciliations> {
  $ReconciliationsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get walletId =>
      $composableBuilder(column: $table.walletId, builder: (column) => column);

  GeneratedColumn<int> get observedMinor => $composableBuilder(
    column: $table.observedMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedMinor => $composableBuilder(
    column: $table.expectedMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ledgerMarker => $composableBuilder(
    column: $table.ledgerMarker,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get adjustmentTransactionId => $composableBuilder(
    column: $table.adjustmentTransactionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get adjustedAt => $composableBuilder(
    column: $table.adjustedAt,
    builder: (column) => column,
  );
}

class $ReconciliationsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Reconciliations,
          ReconciliationRow,
          $ReconciliationsFilterComposer,
          $ReconciliationsOrderingComposer,
          $ReconciliationsAnnotationComposer,
          $ReconciliationsCreateCompanionBuilder,
          $ReconciliationsUpdateCompanionBuilder,
          (
            ReconciliationRow,
            BaseReferences<_$AppDatabase, Reconciliations, ReconciliationRow>,
          ),
          ReconciliationRow,
          PrefetchHooks Function()
        > {
  $ReconciliationsTableManager(_$AppDatabase db, Reconciliations table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReconciliationsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReconciliationsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReconciliationsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> walletId = const Value.absent(),
                Value<int> observedMinor = const Value.absent(),
                Value<int> expectedMinor = const Value.absent(),
                Value<int> ledgerMarker = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> adjustmentTransactionId = const Value.absent(),
                Value<int?> adjustedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReconciliationsCompanion(
                id: id,
                ownerId: ownerId,
                walletId: walletId,
                observedMinor: observedMinor,
                expectedMinor: expectedMinor,
                ledgerMarker: ledgerMarker,
                checkedAt: checkedAt,
                status: status,
                reason: reason,
                note: note,
                adjustmentTransactionId: adjustmentTransactionId,
                adjustedAt: adjustedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String walletId,
                required int observedMinor,
                required int expectedMinor,
                required int ledgerMarker,
                required int checkedAt,
                required String status,
                Value<String?> reason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> adjustmentTransactionId = const Value.absent(),
                Value<int?> adjustedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReconciliationsCompanion.insert(
                id: id,
                ownerId: ownerId,
                walletId: walletId,
                observedMinor: observedMinor,
                expectedMinor: expectedMinor,
                ledgerMarker: ledgerMarker,
                checkedAt: checkedAt,
                status: status,
                reason: reason,
                note: note,
                adjustmentTransactionId: adjustmentTransactionId,
                adjustedAt: adjustedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Reconciliations, ReconciliationRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    Reconciliations,
                    ReconciliationRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $ReconciliationsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Reconciliations,
      ReconciliationRow,
      $ReconciliationsFilterComposer,
      $ReconciliationsOrderingComposer,
      $ReconciliationsAnnotationComposer,
      $ReconciliationsCreateCompanionBuilder,
      $ReconciliationsUpdateCompanionBuilder,
      (
        ReconciliationRow,
        BaseReferences<_$AppDatabase, Reconciliations, ReconciliationRow>,
      ),
      ReconciliationRow,
      PrefetchHooks Function()
    >;
typedef $CommandReceiptsCreateCompanionBuilder =
    CommandReceiptsCompanion Function({
      required String ownerId,
      required String idempotencyKey,
      required String command,
      required String payloadHash,
      required String resultId,
      required int recordedAt,
      Value<int> rowid,
    });
typedef $CommandReceiptsUpdateCompanionBuilder =
    CommandReceiptsCompanion Function({
      Value<String> ownerId,
      Value<String> idempotencyKey,
      Value<String> command,
      Value<String> payloadHash,
      Value<String> resultId,
      Value<int> recordedAt,
      Value<int> rowid,
    });

final class $CommandReceiptsReferences
    extends BaseReferences<_$AppDatabase, CommandReceipts, CommandReceiptRow> {
  $CommandReceiptsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Users _ownerIdTable(_$AppDatabase db) =>
      db.users.createAlias('command_receipts__owner_id__users__id');

  $UsersProcessedTableManager get ownerId {
    final $_column = $_itemColumn<String>('owner_id')!;

    final manager = $UsersTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ownerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CommandReceiptsFilterComposer
    extends Composer<_$AppDatabase, CommandReceipts> {
  $CommandReceiptsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get command => $composableBuilder(
    column: $table.command,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultId => $composableBuilder(
    column: $table.resultId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $UsersFilterComposer get ownerId {
    final $UsersFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CommandReceiptsOrderingComposer
    extends Composer<_$AppDatabase, CommandReceipts> {
  $CommandReceiptsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get command => $composableBuilder(
    column: $table.command,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultId => $composableBuilder(
    column: $table.resultId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $UsersOrderingComposer get ownerId {
    final $UsersOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CommandReceiptsAnnotationComposer
    extends Composer<_$AppDatabase, CommandReceipts> {
  $CommandReceiptsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get command =>
      $composableBuilder(column: $table.command, builder: (column) => column);

  GeneratedColumn<String> get payloadHash => $composableBuilder(
    column: $table.payloadHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultId =>
      $composableBuilder(column: $table.resultId, builder: (column) => column);

  GeneratedColumn<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $UsersAnnotationComposer get ownerId {
    final $UsersAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ownerId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $UsersAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CommandReceiptsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          CommandReceipts,
          CommandReceiptRow,
          $CommandReceiptsFilterComposer,
          $CommandReceiptsOrderingComposer,
          $CommandReceiptsAnnotationComposer,
          $CommandReceiptsCreateCompanionBuilder,
          $CommandReceiptsUpdateCompanionBuilder,
          (CommandReceiptRow, $CommandReceiptsReferences),
          CommandReceiptRow,
          PrefetchHooks Function({bool ownerId})
        > {
  $CommandReceiptsTableManager(_$AppDatabase db, CommandReceipts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CommandReceiptsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CommandReceiptsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CommandReceiptsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ownerId = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> command = const Value.absent(),
                Value<String> payloadHash = const Value.absent(),
                Value<String> resultId = const Value.absent(),
                Value<int> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommandReceiptsCompanion(
                ownerId: ownerId,
                idempotencyKey: idempotencyKey,
                command: command,
                payloadHash: payloadHash,
                resultId: resultId,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ownerId,
                required String idempotencyKey,
                required String command,
                required String payloadHash,
                required String resultId,
                required int recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => CommandReceiptsCompanion.insert(
                ownerId: ownerId,
                idempotencyKey: idempotencyKey,
                command: command,
                payloadHash: payloadHash,
                resultId: resultId,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CommandReceipts, CommandReceiptRow>(table),
                  $CommandReceiptsReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ownerId = false}) {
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
                    if (ownerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.ownerId,
                        referencedTable: $CommandReceiptsReferences
                            ._ownerIdTable(db),
                        referencedColumn: $CommandReceiptsReferences
                            ._ownerIdTable(db)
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

typedef $CommandReceiptsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      CommandReceipts,
      CommandReceiptRow,
      $CommandReceiptsFilterComposer,
      $CommandReceiptsOrderingComposer,
      $CommandReceiptsAnnotationComposer,
      $CommandReceiptsCreateCompanionBuilder,
      $CommandReceiptsUpdateCompanionBuilder,
      (CommandReceiptRow, $CommandReceiptsReferences),
      CommandReceiptRow,
      PrefetchHooks Function({bool ownerId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $UsersTableManager get users => $UsersTableManager(_db, _db.users);
  $TransactionKindsTableManager get transactionKinds =>
      $TransactionKindsTableManager(_db, _db.transactionKinds);
  $TransactionsTableManager get transactions =>
      $TransactionsTableManager(_db, _db.transactions);
  $AllocationPoliciesTableManager get allocationPolicies =>
      $AllocationPoliciesTableManager(_db, _db.allocationPolicies);
  $BudgetMovementsTableManager get budgetMovements =>
      $BudgetMovementsTableManager(_db, _db.budgetMovements);
  $AllocationAlternativesTableManager get allocationAlternatives =>
      $AllocationAlternativesTableManager(_db, _db.allocationAlternatives);
  $OwnerProfilesTableManager get ownerProfiles =>
      $OwnerProfilesTableManager(_db, _db.ownerProfiles);
  $CategoriesTableManager get categories =>
      $CategoriesTableManager(_db, _db.categories);
  $CategoryEssentialsTableManager get categoryEssentials =>
      $CategoryEssentialsTableManager(_db, _db.categoryEssentials);
  $CyclePlansTableManager get cyclePlans =>
      $CyclePlansTableManager(_db, _db.cyclePlans);
  $EnvelopesTableManager get envelopes =>
      $EnvelopesTableManager(_db, _db.envelopes);
  $CyclePlanLinesTableManager get cyclePlanLines =>
      $CyclePlanLinesTableManager(_db, _db.cyclePlanLines);
  $AlertThresholdsTableManager get alertThresholds =>
      $AlertThresholdsTableManager(_db, _db.alertThresholds);
  $AccountFunctionsTableManager get accountFunctions =>
      $AccountFunctionsTableManager(_db, _db.accountFunctions);
  $AccountsTableManager get accounts =>
      $AccountsTableManager(_db, _db.accounts);
  $WalletsTableManager get wallets => $WalletsTableManager(_db, _db.wallets);
  $WalletLabelChangesTableManager get walletLabelChanges =>
      $WalletLabelChangesTableManager(_db, _db.walletLabelChanges);
  $BackupEventsTableManager get backupEvents =>
      $BackupEventsTableManager(_db, _db.backupEvents);
  $CycleSettingsTableManager get cycleSettings =>
      $CycleSettingsTableManager(_db, _db.cycleSettings);
  $EnvelopeCarryRulesTableManager get envelopeCarryRules =>
      $EnvelopeCarryRulesTableManager(_db, _db.envelopeCarryRules);
  $CycleClosuresTableManager get cycleClosures =>
      $CycleClosuresTableManager(_db, _db.cycleClosures);
  $CycleClosureLinesTableManager get cycleClosureLines =>
      $CycleClosureLinesTableManager(_db, _db.cycleClosureLines);
  $ClosureMovementsTableManager get closureMovements =>
      $ClosureMovementsTableManager(_db, _db.closureMovements);
  $DerogationsTableManager get derogations =>
      $DerogationsTableManager(_db, _db.derogations);
  $AllocationRulesTableManager get allocationRules =>
      $AllocationRulesTableManager(_db, _db.allocationRules);
  $BudgetLinesTableManager get budgetLines =>
      $BudgetLinesTableManager(_db, _db.budgetLines);
  $AllocationResidualsTableManager get allocationResiduals =>
      $AllocationResidualsTableManager(_db, _db.allocationResiduals);
  $AppSettingsTableManager get appSettings =>
      $AppSettingsTableManager(_db, _db.appSettings);
  $RecoveryKeysTableManager get recoveryKeys =>
      $RecoveryKeysTableManager(_db, _db.recoveryKeys);
  $TransactionCivilDatesTableManager get transactionCivilDates =>
      $TransactionCivilDatesTableManager(_db, _db.transactionCivilDates);
  $TransactionDetailsTableManager get transactionDetails =>
      $TransactionDetailsTableManager(_db, _db.transactionDetails);
  $TransactionMetadataChangesTableManager get transactionMetadataChanges =>
      $TransactionMetadataChangesTableManager(
        _db,
        _db.transactionMetadataChanges,
      );
  $JournalEntriesTableManager get journalEntries =>
      $JournalEntriesTableManager(_db, _db.journalEntries);
  $PostingsTableManager get postings =>
      $PostingsTableManager(_db, _db.postings);
  $AccessInstrumentsTableManager get accessInstruments =>
      $AccessInstrumentsTableManager(_db, _db.accessInstruments);
  $WalletStatusEventsTableManager get walletStatusEvents =>
      $WalletStatusEventsTableManager(_db, _db.walletStatusEvents);
  $ReconciliationsTableManager get reconciliations =>
      $ReconciliationsTableManager(_db, _db.reconciliations);
  $CommandReceiptsTableManager get commandReceipts =>
      $CommandReceiptsTableManager(_db, _db.commandReceipts);
}
