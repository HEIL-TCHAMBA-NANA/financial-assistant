// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final AccountFunctions accountFunctions = AccountFunctions(this);
  late final TransactionKinds transactionKinds = TransactionKinds(this);
  late final Users users = Users(this);
  late final Accounts accounts = Accounts(this);
  late final Index idxAccountsOwner = Index(
    'idx_accounts_owner',
    'CREATE INDEX idx_accounts_owner ON accounts (owner_id, family, function)',
  );
  late final Index uqAccountsGeneric = Index(
    'uq_accounts_generic',
    'CREATE UNIQUE INDEX uq_accounts_generic ON accounts (owner_id, function, currency) WHERE function IN (\'GENERAL_INCOME\', \'GENERAL_EXPENSE\', \'FEES\', \'OPENING_EQUITY\', \'RECONCILIATION_GAIN\', \'RECONCILIATION_LOSS\')',
  );
  late final Transactions transactions = Transactions(this);
  late final Index idxTransactionsOwner = Index(
    'idx_transactions_owner',
    'CREATE INDEX idx_transactions_owner ON transactions (owner_id, status, occurred_at)',
  );
  late final JournalEntries journalEntries = JournalEntries(this);
  late final Postings postings = Postings(this);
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
    accountFunctions,
    transactionKinds,
    users,
    accounts,
    idxAccountsOwner,
    uqAccountsGeneric,
    transactions,
    idxTransactionsOwner,
    journalEntries,
    postings,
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
          PrefetchHooks Function({bool accountsRefs, bool transactionsRefs})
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
              ({accountsRefs = false, transactionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (accountsRefs) db.accounts,
                    if (transactionsRefs) db.transactions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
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
      PrefetchHooks Function({bool accountsRefs, bool transactionsRefs})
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $AccountFunctionsTableManager get accountFunctions =>
      $AccountFunctionsTableManager(_db, _db.accountFunctions);
  $TransactionKindsTableManager get transactionKinds =>
      $TransactionKindsTableManager(_db, _db.transactionKinds);
  $UsersTableManager get users => $UsersTableManager(_db, _db.users);
  $AccountsTableManager get accounts =>
      $AccountsTableManager(_db, _db.accounts);
  $TransactionsTableManager get transactions =>
      $TransactionsTableManager(_db, _db.transactions);
  $JournalEntriesTableManager get journalEntries =>
      $JournalEntriesTableManager(_db, _db.journalEntries);
  $PostingsTableManager get postings =>
      $PostingsTableManager(_db, _db.postings);
}
