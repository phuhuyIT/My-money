// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountGroupMeta = const VerificationMeta(
    'accountGroup',
  );
  @override
  late final GeneratedColumn<String> accountGroup = GeneratedColumn<String>(
    'account_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _initialBalanceMeta = const VerificationMeta(
    'initialBalance',
  );
  @override
  late final GeneratedColumn<int> initialBalance = GeneratedColumn<int>(
    'initial_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('wallet'),
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF0F766E),
  );
  static const VerificationMeta _includeInNetWorthMeta = const VerificationMeta(
    'includeInNetWorth',
  );
  @override
  late final GeneratedColumn<bool> includeInNetWorth = GeneratedColumn<bool>(
    'include_in_net_worth',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("include_in_net_worth" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    accountGroup,
    initialBalance,
    iconKey,
    colorValue,
    includeInNetWorth,
    sortOrder,
    isArchived,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('account_group')) {
      context.handle(
        _accountGroupMeta,
        accountGroup.isAcceptableOrUnknown(
          data['account_group']!,
          _accountGroupMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountGroupMeta);
    }
    if (data.containsKey('initial_balance')) {
      context.handle(
        _initialBalanceMeta,
        initialBalance.isAcceptableOrUnknown(
          data['initial_balance']!,
          _initialBalanceMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    }
    if (data.containsKey('include_in_net_worth')) {
      context.handle(
        _includeInNetWorthMeta,
        includeInNetWorth.isAcceptableOrUnknown(
          data['include_in_net_worth']!,
          _includeInNetWorthMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      accountGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_group'],
      )!,
      initialBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_balance'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      includeInNetWorth: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}include_in_net_worth'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String name;
  final String accountGroup;
  final int initialBalance;
  final String iconKey;
  final int colorValue;
  final bool includeInNetWorth;
  final int sortOrder;
  final bool isArchived;
  final DateTime createdAt;
  const Account({
    required this.id,
    required this.name,
    required this.accountGroup,
    required this.initialBalance,
    required this.iconKey,
    required this.colorValue,
    required this.includeInNetWorth,
    required this.sortOrder,
    required this.isArchived,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['account_group'] = Variable<String>(accountGroup);
    map['initial_balance'] = Variable<int>(initialBalance);
    map['icon_key'] = Variable<String>(iconKey);
    map['color_value'] = Variable<int>(colorValue);
    map['include_in_net_worth'] = Variable<bool>(includeInNetWorth);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      accountGroup: Value(accountGroup),
      initialBalance: Value(initialBalance),
      iconKey: Value(iconKey),
      colorValue: Value(colorValue),
      includeInNetWorth: Value(includeInNetWorth),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      accountGroup: serializer.fromJson<String>(json['accountGroup']),
      initialBalance: serializer.fromJson<int>(json['initialBalance']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      includeInNetWorth: serializer.fromJson<bool>(json['includeInNetWorth']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'accountGroup': serializer.toJson<String>(accountGroup),
      'initialBalance': serializer.toJson<int>(initialBalance),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorValue': serializer.toJson<int>(colorValue),
      'includeInNetWorth': serializer.toJson<bool>(includeInNetWorth),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Account copyWith({
    String? id,
    String? name,
    String? accountGroup,
    int? initialBalance,
    String? iconKey,
    int? colorValue,
    bool? includeInNetWorth,
    int? sortOrder,
    bool? isArchived,
    DateTime? createdAt,
  }) => Account(
    id: id ?? this.id,
    name: name ?? this.name,
    accountGroup: accountGroup ?? this.accountGroup,
    initialBalance: initialBalance ?? this.initialBalance,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    includeInNetWorth: includeInNetWorth ?? this.includeInNetWorth,
    sortOrder: sortOrder ?? this.sortOrder,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      accountGroup: data.accountGroup.present
          ? data.accountGroup.value
          : this.accountGroup,
      initialBalance: data.initialBalance.present
          ? data.initialBalance.value
          : this.initialBalance,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      includeInNetWorth: data.includeInNetWorth.present
          ? data.includeInNetWorth.value
          : this.includeInNetWorth,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('accountGroup: $accountGroup, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('includeInNetWorth: $includeInNetWorth, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    accountGroup,
    initialBalance,
    iconKey,
    colorValue,
    includeInNetWorth,
    sortOrder,
    isArchived,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.name == this.name &&
          other.accountGroup == this.accountGroup &&
          other.initialBalance == this.initialBalance &&
          other.iconKey == this.iconKey &&
          other.colorValue == this.colorValue &&
          other.includeInNetWorth == this.includeInNetWorth &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> accountGroup;
  final Value<int> initialBalance;
  final Value<String> iconKey;
  final Value<int> colorValue;
  final Value<bool> includeInNetWorth;
  final Value<int> sortOrder;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.accountGroup = const Value.absent(),
    this.initialBalance = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.includeInNetWorth = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String name,
    required String accountGroup,
    this.initialBalance = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.includeInNetWorth = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       accountGroup = Value(accountGroup);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? accountGroup,
    Expression<int>? initialBalance,
    Expression<String>? iconKey,
    Expression<int>? colorValue,
    Expression<bool>? includeInNetWorth,
    Expression<int>? sortOrder,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (accountGroup != null) 'account_group': accountGroup,
      if (initialBalance != null) 'initial_balance': initialBalance,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorValue != null) 'color_value': colorValue,
      if (includeInNetWorth != null) 'include_in_net_worth': includeInNetWorth,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? accountGroup,
    Value<int>? initialBalance,
    Value<String>? iconKey,
    Value<int>? colorValue,
    Value<bool>? includeInNetWorth,
    Value<int>? sortOrder,
    Value<bool>? isArchived,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      accountGroup: accountGroup ?? this.accountGroup,
      initialBalance: initialBalance ?? this.initialBalance,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      includeInNetWorth: includeInNetWorth ?? this.includeInNetWorth,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (accountGroup.present) {
      map['account_group'] = Variable<String>(accountGroup.value);
    }
    if (initialBalance.present) {
      map['initial_balance'] = Variable<int>(initialBalance.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (includeInNetWorth.present) {
      map['include_in_net_worth'] = Variable<bool>(includeInNetWorth.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
          ..write('name: $name, ')
          ..write('accountGroup: $accountGroup, ')
          ..write('initialBalance: $initialBalance, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('includeInNetWorth: $includeInNetWorth, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, MoneyCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameViMeta = const VerificationMeta('nameVi');
  @override
  late final GeneratedColumn<String> nameVi = GeneratedColumn<String>(
    'name_vi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('category'),
  );
  static const VerificationMeta _colorValueMeta = const VerificationMeta(
    'colorValue',
  );
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
    'color_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF64748B),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parentId,
    type,
    nameEn,
    nameVi,
    iconKey,
    colorValue,
    sortOrder,
    isArchived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_vi')) {
      context.handle(
        _nameViMeta,
        nameVi.isAcceptableOrUnknown(data['name_vi']!, _nameViMeta),
      );
    } else if (isInserting) {
      context.missing(_nameViMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('color_value')) {
      context.handle(
        _colorValueMeta,
        colorValue.isAcceptableOrUnknown(data['color_value']!, _colorValueMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameVi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_vi'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      colorValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_value'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class MoneyCategory extends DataClass implements Insertable<MoneyCategory> {
  final String id;
  final String? parentId;
  final String type;
  final String nameEn;
  final String nameVi;
  final String iconKey;
  final int colorValue;
  final int sortOrder;
  final bool isArchived;
  const MoneyCategory({
    required this.id,
    this.parentId,
    required this.type,
    required this.nameEn,
    required this.nameVi,
    required this.iconKey,
    required this.colorValue,
    required this.sortOrder,
    required this.isArchived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['type'] = Variable<String>(type);
    map['name_en'] = Variable<String>(nameEn);
    map['name_vi'] = Variable<String>(nameVi);
    map['icon_key'] = Variable<String>(iconKey);
    map['color_value'] = Variable<int>(colorValue);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<bool>(isArchived);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      type: Value(type),
      nameEn: Value(nameEn),
      nameVi: Value(nameVi),
      iconKey: Value(iconKey),
      colorValue: Value(colorValue),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
    );
  }

  factory MoneyCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyCategory(
      id: serializer.fromJson<String>(json['id']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      type: serializer.fromJson<String>(json['type']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameVi: serializer.fromJson<String>(json['nameVi']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'parentId': serializer.toJson<String?>(parentId),
      'type': serializer.toJson<String>(type),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameVi': serializer.toJson<String>(nameVi),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorValue': serializer.toJson<int>(colorValue),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<bool>(isArchived),
    };
  }

  MoneyCategory copyWith({
    String? id,
    Value<String?> parentId = const Value.absent(),
    String? type,
    String? nameEn,
    String? nameVi,
    String? iconKey,
    int? colorValue,
    int? sortOrder,
    bool? isArchived,
  }) => MoneyCategory(
    id: id ?? this.id,
    parentId: parentId.present ? parentId.value : this.parentId,
    type: type ?? this.type,
    nameEn: nameEn ?? this.nameEn,
    nameVi: nameVi ?? this.nameVi,
    iconKey: iconKey ?? this.iconKey,
    colorValue: colorValue ?? this.colorValue,
    sortOrder: sortOrder ?? this.sortOrder,
    isArchived: isArchived ?? this.isArchived,
  );
  MoneyCategory copyWithCompanion(CategoriesCompanion data) {
    return MoneyCategory(
      id: data.id.present ? data.id.value : this.id,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      type: data.type.present ? data.type.value : this.type,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameVi: data.nameVi.present ? data.nameVi.value : this.nameVi,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorValue: data.colorValue.present
          ? data.colorValue.value
          : this.colorValue,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyCategory(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('type: $type, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameVi: $nameVi, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    parentId,
    type,
    nameEn,
    nameVi,
    iconKey,
    colorValue,
    sortOrder,
    isArchived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyCategory &&
          other.id == this.id &&
          other.parentId == this.parentId &&
          other.type == this.type &&
          other.nameEn == this.nameEn &&
          other.nameVi == this.nameVi &&
          other.iconKey == this.iconKey &&
          other.colorValue == this.colorValue &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived);
}

class CategoriesCompanion extends UpdateCompanion<MoneyCategory> {
  final Value<String> id;
  final Value<String?> parentId;
  final Value<String> type;
  final Value<String> nameEn;
  final Value<String> nameVi;
  final Value<String> iconKey;
  final Value<int> colorValue;
  final Value<int> sortOrder;
  final Value<bool> isArchived;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.parentId = const Value.absent(),
    this.type = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameVi = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    this.parentId = const Value.absent(),
    required String type,
    required String nameEn,
    required String nameVi,
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       nameEn = Value(nameEn),
       nameVi = Value(nameVi);
  static Insertable<MoneyCategory> custom({
    Expression<String>? id,
    Expression<String>? parentId,
    Expression<String>? type,
    Expression<String>? nameEn,
    Expression<String>? nameVi,
    Expression<String>? iconKey,
    Expression<int>? colorValue,
    Expression<int>? sortOrder,
    Expression<bool>? isArchived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
      if (type != null) 'type': type,
      if (nameEn != null) 'name_en': nameEn,
      if (nameVi != null) 'name_vi': nameVi,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorValue != null) 'color_value': colorValue,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String?>? parentId,
    Value<String>? type,
    Value<String>? nameEn,
    Value<String>? nameVi,
    Value<String>? iconKey,
    Value<int>? colorValue,
    Value<int>? sortOrder,
    Value<bool>? isArchived,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      type: type ?? this.type,
      nameEn: nameEn ?? this.nameEn,
      nameVi: nameVi ?? this.nameVi,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameVi.present) {
      map['name_vi'] = Variable<String>(nameVi.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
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
          ..write('parentId: $parentId, ')
          ..write('type: $type, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameVi: $nameVi, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, LedgerTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  );
  static const VerificationMeta _toAccountIdMeta = const VerificationMeta(
    'toAccountId',
  );
  @override
  late final GeneratedColumn<String> toAccountId = GeneratedColumn<String>(
    'to_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _receiptLocalPathMeta = const VerificationMeta(
    'receiptLocalPath',
  );
  @override
  late final GeneratedColumn<String> receiptLocalPath = GeneratedColumn<String>(
    'receipt_local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptHashMeta = const VerificationMeta(
    'receiptHash',
  );
  @override
  late final GeneratedColumn<String> receiptHash = GeneratedColumn<String>(
    'receipt_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _dedupHashMeta = const VerificationMeta(
    'dedupHash',
  );
  @override
  late final GeneratedColumn<String> dedupHash = GeneratedColumn<String>(
    'dedup_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    amount,
    accountId,
    toAccountId,
    categoryId,
    occurredAt,
    note,
    receiptLocalPath,
    receiptHash,
    source,
    dedupHash,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
        _toAccountIdMeta,
        toAccountId.isAcceptableOrUnknown(
          data['to_account_id']!,
          _toAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('receipt_local_path')) {
      context.handle(
        _receiptLocalPathMeta,
        receiptLocalPath.isAcceptableOrUnknown(
          data['receipt_local_path']!,
          _receiptLocalPathMeta,
        ),
      );
    }
    if (data.containsKey('receipt_hash')) {
      context.handle(
        _receiptHashMeta,
        receiptHash.isAcceptableOrUnknown(
          data['receipt_hash']!,
          _receiptHashMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('dedup_hash')) {
      context.handle(
        _dedupHashMeta,
        dedupHash.isAcceptableOrUnknown(data['dedup_hash']!, _dedupHashMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      toAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_account_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      receiptLocalPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_local_path'],
      ),
      receiptHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_hash'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      dedupHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup_hash'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class LedgerTransaction extends DataClass
    implements Insertable<LedgerTransaction> {
  final String id;
  final String type;
  final int amount;
  final String accountId;
  final String? toAccountId;
  final String? categoryId;
  final DateTime occurredAt;
  final String note;
  final String? receiptLocalPath;
  final String? receiptHash;
  final String source;
  final String? dedupHash;
  final DateTime createdAt;
  final DateTime updatedAt;
  const LedgerTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.accountId,
    this.toAccountId,
    this.categoryId,
    required this.occurredAt,
    required this.note,
    this.receiptLocalPath,
    this.receiptHash,
    required this.source,
    this.dedupHash,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<int>(amount);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<String>(toAccountId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || receiptLocalPath != null) {
      map['receipt_local_path'] = Variable<String>(receiptLocalPath);
    }
    if (!nullToAbsent || receiptHash != null) {
      map['receipt_hash'] = Variable<String>(receiptHash);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || dedupHash != null) {
      map['dedup_hash'] = Variable<String>(dedupHash);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      type: Value(type),
      amount: Value(amount),
      accountId: Value(accountId),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      occurredAt: Value(occurredAt),
      note: Value(note),
      receiptLocalPath: receiptLocalPath == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptLocalPath),
      receiptHash: receiptHash == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptHash),
      source: Value(source),
      dedupHash: dedupHash == null && nullToAbsent
          ? const Value.absent()
          : Value(dedupHash),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LedgerTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerTransaction(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<int>(json['amount']),
      accountId: serializer.fromJson<String>(json['accountId']),
      toAccountId: serializer.fromJson<String?>(json['toAccountId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      note: serializer.fromJson<String>(json['note']),
      receiptLocalPath: serializer.fromJson<String?>(json['receiptLocalPath']),
      receiptHash: serializer.fromJson<String?>(json['receiptHash']),
      source: serializer.fromJson<String>(json['source']),
      dedupHash: serializer.fromJson<String?>(json['dedupHash']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<int>(amount),
      'accountId': serializer.toJson<String>(accountId),
      'toAccountId': serializer.toJson<String?>(toAccountId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'note': serializer.toJson<String>(note),
      'receiptLocalPath': serializer.toJson<String?>(receiptLocalPath),
      'receiptHash': serializer.toJson<String?>(receiptHash),
      'source': serializer.toJson<String>(source),
      'dedupHash': serializer.toJson<String?>(dedupHash),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LedgerTransaction copyWith({
    String? id,
    String? type,
    int? amount,
    String? accountId,
    Value<String?> toAccountId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    DateTime? occurredAt,
    String? note,
    Value<String?> receiptLocalPath = const Value.absent(),
    Value<String?> receiptHash = const Value.absent(),
    String? source,
    Value<String?> dedupHash = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LedgerTransaction(
    id: id ?? this.id,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    accountId: accountId ?? this.accountId,
    toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    occurredAt: occurredAt ?? this.occurredAt,
    note: note ?? this.note,
    receiptLocalPath: receiptLocalPath.present
        ? receiptLocalPath.value
        : this.receiptLocalPath,
    receiptHash: receiptHash.present ? receiptHash.value : this.receiptHash,
    source: source ?? this.source,
    dedupHash: dedupHash.present ? dedupHash.value : this.dedupHash,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LedgerTransaction copyWithCompanion(TransactionsCompanion data) {
    return LedgerTransaction(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      toAccountId: data.toAccountId.present
          ? data.toAccountId.value
          : this.toAccountId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      note: data.note.present ? data.note.value : this.note,
      receiptLocalPath: data.receiptLocalPath.present
          ? data.receiptLocalPath.value
          : this.receiptLocalPath,
      receiptHash: data.receiptHash.present
          ? data.receiptHash.value
          : this.receiptHash,
      source: data.source.present ? data.source.value : this.source,
      dedupHash: data.dedupHash.present ? data.dedupHash.value : this.dedupHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerTransaction(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('note: $note, ')
          ..write('receiptLocalPath: $receiptLocalPath, ')
          ..write('receiptHash: $receiptHash, ')
          ..write('source: $source, ')
          ..write('dedupHash: $dedupHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    amount,
    accountId,
    toAccountId,
    categoryId,
    occurredAt,
    note,
    receiptLocalPath,
    receiptHash,
    source,
    dedupHash,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerTransaction &&
          other.id == this.id &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.accountId == this.accountId &&
          other.toAccountId == this.toAccountId &&
          other.categoryId == this.categoryId &&
          other.occurredAt == this.occurredAt &&
          other.note == this.note &&
          other.receiptLocalPath == this.receiptLocalPath &&
          other.receiptHash == this.receiptHash &&
          other.source == this.source &&
          other.dedupHash == this.dedupHash &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TransactionsCompanion extends UpdateCompanion<LedgerTransaction> {
  final Value<String> id;
  final Value<String> type;
  final Value<int> amount;
  final Value<String> accountId;
  final Value<String?> toAccountId;
  final Value<String?> categoryId;
  final Value<DateTime> occurredAt;
  final Value<String> note;
  final Value<String?> receiptLocalPath;
  final Value<String?> receiptHash;
  final Value<String> source;
  final Value<String?> dedupHash;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.accountId = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.note = const Value.absent(),
    this.receiptLocalPath = const Value.absent(),
    this.receiptHash = const Value.absent(),
    this.source = const Value.absent(),
    this.dedupHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String type,
    required int amount,
    required String accountId,
    this.toAccountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    required DateTime occurredAt,
    this.note = const Value.absent(),
    this.receiptLocalPath = const Value.absent(),
    this.receiptHash = const Value.absent(),
    this.source = const Value.absent(),
    this.dedupHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       amount = Value(amount),
       accountId = Value(accountId),
       occurredAt = Value(occurredAt);
  static Insertable<LedgerTransaction> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<String>? accountId,
    Expression<String>? toAccountId,
    Expression<String>? categoryId,
    Expression<DateTime>? occurredAt,
    Expression<String>? note,
    Expression<String>? receiptLocalPath,
    Expression<String>? receiptHash,
    Expression<String>? source,
    Expression<String>? dedupHash,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (accountId != null) 'account_id': accountId,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (categoryId != null) 'category_id': categoryId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (note != null) 'note': note,
      if (receiptLocalPath != null) 'receipt_local_path': receiptLocalPath,
      if (receiptHash != null) 'receipt_hash': receiptHash,
      if (source != null) 'source': source,
      if (dedupHash != null) 'dedup_hash': dedupHash,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<int>? amount,
    Value<String>? accountId,
    Value<String?>? toAccountId,
    Value<String?>? categoryId,
    Value<DateTime>? occurredAt,
    Value<String>? note,
    Value<String?>? receiptLocalPath,
    Value<String?>? receiptHash,
    Value<String>? source,
    Value<String?>? dedupHash,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      categoryId: categoryId ?? this.categoryId,
      occurredAt: occurredAt ?? this.occurredAt,
      note: note ?? this.note,
      receiptLocalPath: receiptLocalPath ?? this.receiptLocalPath,
      receiptHash: receiptHash ?? this.receiptHash,
      source: source ?? this.source,
      dedupHash: dedupHash ?? this.dedupHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<String>(toAccountId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (receiptLocalPath.present) {
      map['receipt_local_path'] = Variable<String>(receiptLocalPath.value);
    }
    if (receiptHash.present) {
      map['receipt_hash'] = Variable<String>(receiptHash.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (dedupHash.present) {
      map['dedup_hash'] = Variable<String>(dedupHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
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
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('note: $note, ')
          ..write('receiptLocalPath: $receiptLocalPath, ')
          ..write('receiptHash: $receiptHash, ')
          ..write('source: $source, ')
          ..write('dedupHash: $dedupHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, Budget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountLimitMeta = const VerificationMeta(
    'amountLimit',
  );
  @override
  late final GeneratedColumn<int> amountLimit = GeneratedColumn<int>(
    'amount_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    categoryId,
    amountLimit,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Budget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('amount_limit')) {
      context.handle(
        _amountLimitMeta,
        amountLimit.isAcceptableOrUnknown(
          data['amount_limit']!,
          _amountLimitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountLimitMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Budget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Budget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      amountLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_limit'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class Budget extends DataClass implements Insertable<Budget> {
  final String id;
  final String? categoryId;
  final int amountLimit;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Budget({
    required this.id,
    this.categoryId,
    required this.amountLimit,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['amount_limit'] = Variable<int>(amountLimit);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      id: Value(id),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      amountLimit: Value(amountLimit),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Budget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Budget(
      id: serializer.fromJson<String>(json['id']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      amountLimit: serializer.fromJson<int>(json['amountLimit']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categoryId': serializer.toJson<String?>(categoryId),
      'amountLimit': serializer.toJson<int>(amountLimit),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Budget copyWith({
    String? id,
    Value<String?> categoryId = const Value.absent(),
    int? amountLimit,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Budget(
    id: id ?? this.id,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    amountLimit: amountLimit ?? this.amountLimit,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Budget copyWithCompanion(BudgetsCompanion data) {
    return Budget(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      amountLimit: data.amountLimit.present
          ? data.amountLimit.value
          : this.amountLimit,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Budget(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('amountLimit: $amountLimit, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, amountLimit, isActive, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Budget &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.amountLimit == this.amountLimit &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BudgetsCompanion extends UpdateCompanion<Budget> {
  final Value<String> id;
  final Value<String?> categoryId;
  final Value<int> amountLimit;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BudgetsCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amountLimit = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BudgetsCompanion.insert({
    required String id,
    this.categoryId = const Value.absent(),
    required int amountLimit,
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       amountLimit = Value(amountLimit);
  static Insertable<Budget> custom({
    Expression<String>? id,
    Expression<String>? categoryId,
    Expression<int>? amountLimit,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (amountLimit != null) 'amount_limit': amountLimit,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BudgetsCompanion copyWith({
    Value<String>? id,
    Value<String?>? categoryId,
    Value<int>? amountLimit,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BudgetsCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      amountLimit: amountLimit ?? this.amountLimit,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (amountLimit.present) {
      map['amount_limit'] = Variable<int>(amountLimit.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('amountLimit: $amountLimit, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParserRulesTable extends ParserRules
    with TableInfo<$ParserRulesTable, ParserRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParserRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regexPatternMeta = const VerificationMeta(
    'regexPattern',
  );
  @override
  late final GeneratedColumn<String> regexPattern = GeneratedColumn<String>(
    'regex_pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountGroupMeta = const VerificationMeta(
    'amountGroup',
  );
  @override
  late final GeneratedColumn<int> amountGroup = GeneratedColumn<int>(
    'amount_group',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _directionModeMeta = const VerificationMeta(
    'directionMode',
  );
  @override
  late final GeneratedColumn<String> directionMode = GeneratedColumn<String>(
    'direction_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('keyword'),
  );
  static const VerificationMeta _incomeKeywordsMeta = const VerificationMeta(
    'incomeKeywords',
  );
  @override
  late final GeneratedColumn<String> incomeKeywords = GeneratedColumn<String>(
    'income_keywords',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _expenseKeywordsMeta = const VerificationMeta(
    'expenseKeywords',
  );
  @override
  late final GeneratedColumn<String> expenseKeywords = GeneratedColumn<String>(
    'expense_keywords',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteGroupMeta = const VerificationMeta(
    'noteGroup',
  );
  @override
  late final GeneratedColumn<int> noteGroup = GeneratedColumn<int>(
    'note_group',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultAccountIdMeta = const VerificationMeta(
    'defaultAccountId',
  );
  @override
  late final GeneratedColumn<String> defaultAccountId = GeneratedColumn<String>(
    'default_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultCategoryIdMeta = const VerificationMeta(
    'defaultCategoryId',
  );
  @override
  late final GeneratedColumn<String> defaultCategoryId =
      GeneratedColumn<String>(
        'default_category_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    packageName,
    regexPattern,
    amountGroup,
    directionMode,
    incomeKeywords,
    expenseKeywords,
    noteGroup,
    defaultAccountId,
    defaultCategoryId,
    isEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parser_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParserRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('regex_pattern')) {
      context.handle(
        _regexPatternMeta,
        regexPattern.isAcceptableOrUnknown(
          data['regex_pattern']!,
          _regexPatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_regexPatternMeta);
    }
    if (data.containsKey('amount_group')) {
      context.handle(
        _amountGroupMeta,
        amountGroup.isAcceptableOrUnknown(
          data['amount_group']!,
          _amountGroupMeta,
        ),
      );
    }
    if (data.containsKey('direction_mode')) {
      context.handle(
        _directionModeMeta,
        directionMode.isAcceptableOrUnknown(
          data['direction_mode']!,
          _directionModeMeta,
        ),
      );
    }
    if (data.containsKey('income_keywords')) {
      context.handle(
        _incomeKeywordsMeta,
        incomeKeywords.isAcceptableOrUnknown(
          data['income_keywords']!,
          _incomeKeywordsMeta,
        ),
      );
    }
    if (data.containsKey('expense_keywords')) {
      context.handle(
        _expenseKeywordsMeta,
        expenseKeywords.isAcceptableOrUnknown(
          data['expense_keywords']!,
          _expenseKeywordsMeta,
        ),
      );
    }
    if (data.containsKey('note_group')) {
      context.handle(
        _noteGroupMeta,
        noteGroup.isAcceptableOrUnknown(data['note_group']!, _noteGroupMeta),
      );
    }
    if (data.containsKey('default_account_id')) {
      context.handle(
        _defaultAccountIdMeta,
        defaultAccountId.isAcceptableOrUnknown(
          data['default_account_id']!,
          _defaultAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('default_category_id')) {
      context.handle(
        _defaultCategoryIdMeta,
        defaultCategoryId.isAcceptableOrUnknown(
          data['default_category_id']!,
          _defaultCategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParserRule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParserRule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      regexPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}regex_pattern'],
      )!,
      amountGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_group'],
      )!,
      directionMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction_mode'],
      )!,
      incomeKeywords: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}income_keywords'],
      )!,
      expenseKeywords: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_keywords'],
      )!,
      noteGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_group'],
      ),
      defaultAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_account_id'],
      ),
      defaultCategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_category_id'],
      ),
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
    );
  }

  @override
  $ParserRulesTable createAlias(String alias) {
    return $ParserRulesTable(attachedDatabase, alias);
  }
}

class ParserRule extends DataClass implements Insertable<ParserRule> {
  final String id;
  final String name;
  final String packageName;
  final String regexPattern;
  final int amountGroup;
  final String directionMode;
  final String incomeKeywords;
  final String expenseKeywords;
  final int? noteGroup;
  final String? defaultAccountId;
  final String? defaultCategoryId;
  final bool isEnabled;
  const ParserRule({
    required this.id,
    required this.name,
    required this.packageName,
    required this.regexPattern,
    required this.amountGroup,
    required this.directionMode,
    required this.incomeKeywords,
    required this.expenseKeywords,
    this.noteGroup,
    this.defaultAccountId,
    this.defaultCategoryId,
    required this.isEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['package_name'] = Variable<String>(packageName);
    map['regex_pattern'] = Variable<String>(regexPattern);
    map['amount_group'] = Variable<int>(amountGroup);
    map['direction_mode'] = Variable<String>(directionMode);
    map['income_keywords'] = Variable<String>(incomeKeywords);
    map['expense_keywords'] = Variable<String>(expenseKeywords);
    if (!nullToAbsent || noteGroup != null) {
      map['note_group'] = Variable<int>(noteGroup);
    }
    if (!nullToAbsent || defaultAccountId != null) {
      map['default_account_id'] = Variable<String>(defaultAccountId);
    }
    if (!nullToAbsent || defaultCategoryId != null) {
      map['default_category_id'] = Variable<String>(defaultCategoryId);
    }
    map['is_enabled'] = Variable<bool>(isEnabled);
    return map;
  }

  ParserRulesCompanion toCompanion(bool nullToAbsent) {
    return ParserRulesCompanion(
      id: Value(id),
      name: Value(name),
      packageName: Value(packageName),
      regexPattern: Value(regexPattern),
      amountGroup: Value(amountGroup),
      directionMode: Value(directionMode),
      incomeKeywords: Value(incomeKeywords),
      expenseKeywords: Value(expenseKeywords),
      noteGroup: noteGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(noteGroup),
      defaultAccountId: defaultAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultAccountId),
      defaultCategoryId: defaultCategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultCategoryId),
      isEnabled: Value(isEnabled),
    );
  }

  factory ParserRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParserRule(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      packageName: serializer.fromJson<String>(json['packageName']),
      regexPattern: serializer.fromJson<String>(json['regexPattern']),
      amountGroup: serializer.fromJson<int>(json['amountGroup']),
      directionMode: serializer.fromJson<String>(json['directionMode']),
      incomeKeywords: serializer.fromJson<String>(json['incomeKeywords']),
      expenseKeywords: serializer.fromJson<String>(json['expenseKeywords']),
      noteGroup: serializer.fromJson<int?>(json['noteGroup']),
      defaultAccountId: serializer.fromJson<String?>(json['defaultAccountId']),
      defaultCategoryId: serializer.fromJson<String?>(
        json['defaultCategoryId'],
      ),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'packageName': serializer.toJson<String>(packageName),
      'regexPattern': serializer.toJson<String>(regexPattern),
      'amountGroup': serializer.toJson<int>(amountGroup),
      'directionMode': serializer.toJson<String>(directionMode),
      'incomeKeywords': serializer.toJson<String>(incomeKeywords),
      'expenseKeywords': serializer.toJson<String>(expenseKeywords),
      'noteGroup': serializer.toJson<int?>(noteGroup),
      'defaultAccountId': serializer.toJson<String?>(defaultAccountId),
      'defaultCategoryId': serializer.toJson<String?>(defaultCategoryId),
      'isEnabled': serializer.toJson<bool>(isEnabled),
    };
  }

  ParserRule copyWith({
    String? id,
    String? name,
    String? packageName,
    String? regexPattern,
    int? amountGroup,
    String? directionMode,
    String? incomeKeywords,
    String? expenseKeywords,
    Value<int?> noteGroup = const Value.absent(),
    Value<String?> defaultAccountId = const Value.absent(),
    Value<String?> defaultCategoryId = const Value.absent(),
    bool? isEnabled,
  }) => ParserRule(
    id: id ?? this.id,
    name: name ?? this.name,
    packageName: packageName ?? this.packageName,
    regexPattern: regexPattern ?? this.regexPattern,
    amountGroup: amountGroup ?? this.amountGroup,
    directionMode: directionMode ?? this.directionMode,
    incomeKeywords: incomeKeywords ?? this.incomeKeywords,
    expenseKeywords: expenseKeywords ?? this.expenseKeywords,
    noteGroup: noteGroup.present ? noteGroup.value : this.noteGroup,
    defaultAccountId: defaultAccountId.present
        ? defaultAccountId.value
        : this.defaultAccountId,
    defaultCategoryId: defaultCategoryId.present
        ? defaultCategoryId.value
        : this.defaultCategoryId,
    isEnabled: isEnabled ?? this.isEnabled,
  );
  ParserRule copyWithCompanion(ParserRulesCompanion data) {
    return ParserRule(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      regexPattern: data.regexPattern.present
          ? data.regexPattern.value
          : this.regexPattern,
      amountGroup: data.amountGroup.present
          ? data.amountGroup.value
          : this.amountGroup,
      directionMode: data.directionMode.present
          ? data.directionMode.value
          : this.directionMode,
      incomeKeywords: data.incomeKeywords.present
          ? data.incomeKeywords.value
          : this.incomeKeywords,
      expenseKeywords: data.expenseKeywords.present
          ? data.expenseKeywords.value
          : this.expenseKeywords,
      noteGroup: data.noteGroup.present ? data.noteGroup.value : this.noteGroup,
      defaultAccountId: data.defaultAccountId.present
          ? data.defaultAccountId.value
          : this.defaultAccountId,
      defaultCategoryId: data.defaultCategoryId.present
          ? data.defaultCategoryId.value
          : this.defaultCategoryId,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParserRule(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('packageName: $packageName, ')
          ..write('regexPattern: $regexPattern, ')
          ..write('amountGroup: $amountGroup, ')
          ..write('directionMode: $directionMode, ')
          ..write('incomeKeywords: $incomeKeywords, ')
          ..write('expenseKeywords: $expenseKeywords, ')
          ..write('noteGroup: $noteGroup, ')
          ..write('defaultAccountId: $defaultAccountId, ')
          ..write('defaultCategoryId: $defaultCategoryId, ')
          ..write('isEnabled: $isEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    packageName,
    regexPattern,
    amountGroup,
    directionMode,
    incomeKeywords,
    expenseKeywords,
    noteGroup,
    defaultAccountId,
    defaultCategoryId,
    isEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParserRule &&
          other.id == this.id &&
          other.name == this.name &&
          other.packageName == this.packageName &&
          other.regexPattern == this.regexPattern &&
          other.amountGroup == this.amountGroup &&
          other.directionMode == this.directionMode &&
          other.incomeKeywords == this.incomeKeywords &&
          other.expenseKeywords == this.expenseKeywords &&
          other.noteGroup == this.noteGroup &&
          other.defaultAccountId == this.defaultAccountId &&
          other.defaultCategoryId == this.defaultCategoryId &&
          other.isEnabled == this.isEnabled);
}

class ParserRulesCompanion extends UpdateCompanion<ParserRule> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> packageName;
  final Value<String> regexPattern;
  final Value<int> amountGroup;
  final Value<String> directionMode;
  final Value<String> incomeKeywords;
  final Value<String> expenseKeywords;
  final Value<int?> noteGroup;
  final Value<String?> defaultAccountId;
  final Value<String?> defaultCategoryId;
  final Value<bool> isEnabled;
  final Value<int> rowid;
  const ParserRulesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.packageName = const Value.absent(),
    this.regexPattern = const Value.absent(),
    this.amountGroup = const Value.absent(),
    this.directionMode = const Value.absent(),
    this.incomeKeywords = const Value.absent(),
    this.expenseKeywords = const Value.absent(),
    this.noteGroup = const Value.absent(),
    this.defaultAccountId = const Value.absent(),
    this.defaultCategoryId = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParserRulesCompanion.insert({
    required String id,
    required String name,
    required String packageName,
    required String regexPattern,
    this.amountGroup = const Value.absent(),
    this.directionMode = const Value.absent(),
    this.incomeKeywords = const Value.absent(),
    this.expenseKeywords = const Value.absent(),
    this.noteGroup = const Value.absent(),
    this.defaultAccountId = const Value.absent(),
    this.defaultCategoryId = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       packageName = Value(packageName),
       regexPattern = Value(regexPattern);
  static Insertable<ParserRule> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? packageName,
    Expression<String>? regexPattern,
    Expression<int>? amountGroup,
    Expression<String>? directionMode,
    Expression<String>? incomeKeywords,
    Expression<String>? expenseKeywords,
    Expression<int>? noteGroup,
    Expression<String>? defaultAccountId,
    Expression<String>? defaultCategoryId,
    Expression<bool>? isEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (packageName != null) 'package_name': packageName,
      if (regexPattern != null) 'regex_pattern': regexPattern,
      if (amountGroup != null) 'amount_group': amountGroup,
      if (directionMode != null) 'direction_mode': directionMode,
      if (incomeKeywords != null) 'income_keywords': incomeKeywords,
      if (expenseKeywords != null) 'expense_keywords': expenseKeywords,
      if (noteGroup != null) 'note_group': noteGroup,
      if (defaultAccountId != null) 'default_account_id': defaultAccountId,
      if (defaultCategoryId != null) 'default_category_id': defaultCategoryId,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParserRulesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? packageName,
    Value<String>? regexPattern,
    Value<int>? amountGroup,
    Value<String>? directionMode,
    Value<String>? incomeKeywords,
    Value<String>? expenseKeywords,
    Value<int?>? noteGroup,
    Value<String?>? defaultAccountId,
    Value<String?>? defaultCategoryId,
    Value<bool>? isEnabled,
    Value<int>? rowid,
  }) {
    return ParserRulesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      packageName: packageName ?? this.packageName,
      regexPattern: regexPattern ?? this.regexPattern,
      amountGroup: amountGroup ?? this.amountGroup,
      directionMode: directionMode ?? this.directionMode,
      incomeKeywords: incomeKeywords ?? this.incomeKeywords,
      expenseKeywords: expenseKeywords ?? this.expenseKeywords,
      noteGroup: noteGroup ?? this.noteGroup,
      defaultAccountId: defaultAccountId ?? this.defaultAccountId,
      defaultCategoryId: defaultCategoryId ?? this.defaultCategoryId,
      isEnabled: isEnabled ?? this.isEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (regexPattern.present) {
      map['regex_pattern'] = Variable<String>(regexPattern.value);
    }
    if (amountGroup.present) {
      map['amount_group'] = Variable<int>(amountGroup.value);
    }
    if (directionMode.present) {
      map['direction_mode'] = Variable<String>(directionMode.value);
    }
    if (incomeKeywords.present) {
      map['income_keywords'] = Variable<String>(incomeKeywords.value);
    }
    if (expenseKeywords.present) {
      map['expense_keywords'] = Variable<String>(expenseKeywords.value);
    }
    if (noteGroup.present) {
      map['note_group'] = Variable<int>(noteGroup.value);
    }
    if (defaultAccountId.present) {
      map['default_account_id'] = Variable<String>(defaultAccountId.value);
    }
    if (defaultCategoryId.present) {
      map['default_category_id'] = Variable<String>(defaultCategoryId.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParserRulesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('packageName: $packageName, ')
          ..write('regexPattern: $regexPattern, ')
          ..write('amountGroup: $amountGroup, ')
          ..write('directionMode: $directionMode, ')
          ..write('incomeKeywords: $incomeKeywords, ')
          ..write('expenseKeywords: $expenseKeywords, ')
          ..write('noteGroup: $noteGroup, ')
          ..write('defaultAccountId: $defaultAccountId, ')
          ..write('defaultCategoryId: $defaultCategoryId, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationDraftsTable extends NotificationDrafts
    with TableInfo<$NotificationDraftsTable, NotificationDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawTitleMeta = const VerificationMeta(
    'rawTitle',
  );
  @override
  late final GeneratedColumn<String> rawTitle = GeneratedColumn<String>(
    'raw_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> receivedAt = GeneratedColumn<DateTime>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parsedAmountMeta = const VerificationMeta(
    'parsedAmount',
  );
  @override
  late final GeneratedColumn<int> parsedAmount = GeneratedColumn<int>(
    'parsed_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parsedTypeMeta = const VerificationMeta(
    'parsedType',
  );
  @override
  late final GeneratedColumn<String> parsedType = GeneratedColumn<String>(
    'parsed_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parsedNoteMeta = const VerificationMeta(
    'parsedNote',
  );
  @override
  late final GeneratedColumn<String> parsedNote = GeneratedColumn<String>(
    'parsed_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _suggestedAccountIdMeta =
      const VerificationMeta('suggestedAccountId');
  @override
  late final GeneratedColumn<String> suggestedAccountId =
      GeneratedColumn<String>(
        'suggested_account_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _suggestedCategoryIdMeta =
      const VerificationMeta('suggestedCategoryId');
  @override
  late final GeneratedColumn<String> suggestedCategoryId =
      GeneratedColumn<String>(
        'suggested_category_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _matchedRuleIdMeta = const VerificationMeta(
    'matchedRuleId',
  );
  @override
  late final GeneratedColumn<String> matchedRuleId = GeneratedColumn<String>(
    'matched_rule_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _dedupHashMeta = const VerificationMeta(
    'dedupHash',
  );
  @override
  late final GeneratedColumn<String> dedupHash = GeneratedColumn<String>(
    'dedup_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packageName,
    rawTitle,
    rawText,
    receivedAt,
    parsedAmount,
    parsedType,
    parsedNote,
    suggestedAccountId,
    suggestedCategoryId,
    matchedRuleId,
    status,
    dedupHash,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('raw_title')) {
      context.handle(
        _rawTitleMeta,
        rawTitle.isAcceptableOrUnknown(data['raw_title']!, _rawTitleMeta),
      );
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('parsed_amount')) {
      context.handle(
        _parsedAmountMeta,
        parsedAmount.isAcceptableOrUnknown(
          data['parsed_amount']!,
          _parsedAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parsedAmountMeta);
    }
    if (data.containsKey('parsed_type')) {
      context.handle(
        _parsedTypeMeta,
        parsedType.isAcceptableOrUnknown(data['parsed_type']!, _parsedTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_parsedTypeMeta);
    }
    if (data.containsKey('parsed_note')) {
      context.handle(
        _parsedNoteMeta,
        parsedNote.isAcceptableOrUnknown(data['parsed_note']!, _parsedNoteMeta),
      );
    }
    if (data.containsKey('suggested_account_id')) {
      context.handle(
        _suggestedAccountIdMeta,
        suggestedAccountId.isAcceptableOrUnknown(
          data['suggested_account_id']!,
          _suggestedAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('suggested_category_id')) {
      context.handle(
        _suggestedCategoryIdMeta,
        suggestedCategoryId.isAcceptableOrUnknown(
          data['suggested_category_id']!,
          _suggestedCategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('matched_rule_id')) {
      context.handle(
        _matchedRuleIdMeta,
        matchedRuleId.isAcceptableOrUnknown(
          data['matched_rule_id']!,
          _matchedRuleIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('dedup_hash')) {
      context.handle(
        _dedupHashMeta,
        dedupHash.isAcceptableOrUnknown(data['dedup_hash']!, _dedupHashMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupHashMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      rawTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_title'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}received_at'],
      )!,
      parsedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parsed_amount'],
      )!,
      parsedType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_type'],
      )!,
      parsedNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_note'],
      )!,
      suggestedAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_account_id'],
      ),
      suggestedCategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_category_id'],
      ),
      matchedRuleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_rule_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      dedupHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedup_hash'],
      )!,
    );
  }

  @override
  $NotificationDraftsTable createAlias(String alias) {
    return $NotificationDraftsTable(attachedDatabase, alias);
  }
}

class NotificationDraft extends DataClass
    implements Insertable<NotificationDraft> {
  final String id;
  final String packageName;
  final String rawTitle;
  final String rawText;
  final DateTime receivedAt;
  final int parsedAmount;
  final String parsedType;
  final String parsedNote;
  final String? suggestedAccountId;
  final String? suggestedCategoryId;
  final String? matchedRuleId;
  final String status;
  final String dedupHash;
  const NotificationDraft({
    required this.id,
    required this.packageName,
    required this.rawTitle,
    required this.rawText,
    required this.receivedAt,
    required this.parsedAmount,
    required this.parsedType,
    required this.parsedNote,
    this.suggestedAccountId,
    this.suggestedCategoryId,
    this.matchedRuleId,
    required this.status,
    required this.dedupHash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['package_name'] = Variable<String>(packageName);
    map['raw_title'] = Variable<String>(rawTitle);
    map['raw_text'] = Variable<String>(rawText);
    map['received_at'] = Variable<DateTime>(receivedAt);
    map['parsed_amount'] = Variable<int>(parsedAmount);
    map['parsed_type'] = Variable<String>(parsedType);
    map['parsed_note'] = Variable<String>(parsedNote);
    if (!nullToAbsent || suggestedAccountId != null) {
      map['suggested_account_id'] = Variable<String>(suggestedAccountId);
    }
    if (!nullToAbsent || suggestedCategoryId != null) {
      map['suggested_category_id'] = Variable<String>(suggestedCategoryId);
    }
    if (!nullToAbsent || matchedRuleId != null) {
      map['matched_rule_id'] = Variable<String>(matchedRuleId);
    }
    map['status'] = Variable<String>(status);
    map['dedup_hash'] = Variable<String>(dedupHash);
    return map;
  }

  NotificationDraftsCompanion toCompanion(bool nullToAbsent) {
    return NotificationDraftsCompanion(
      id: Value(id),
      packageName: Value(packageName),
      rawTitle: Value(rawTitle),
      rawText: Value(rawText),
      receivedAt: Value(receivedAt),
      parsedAmount: Value(parsedAmount),
      parsedType: Value(parsedType),
      parsedNote: Value(parsedNote),
      suggestedAccountId: suggestedAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestedAccountId),
      suggestedCategoryId: suggestedCategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(suggestedCategoryId),
      matchedRuleId: matchedRuleId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedRuleId),
      status: Value(status),
      dedupHash: Value(dedupHash),
    );
  }

  factory NotificationDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationDraft(
      id: serializer.fromJson<String>(json['id']),
      packageName: serializer.fromJson<String>(json['packageName']),
      rawTitle: serializer.fromJson<String>(json['rawTitle']),
      rawText: serializer.fromJson<String>(json['rawText']),
      receivedAt: serializer.fromJson<DateTime>(json['receivedAt']),
      parsedAmount: serializer.fromJson<int>(json['parsedAmount']),
      parsedType: serializer.fromJson<String>(json['parsedType']),
      parsedNote: serializer.fromJson<String>(json['parsedNote']),
      suggestedAccountId: serializer.fromJson<String?>(
        json['suggestedAccountId'],
      ),
      suggestedCategoryId: serializer.fromJson<String?>(
        json['suggestedCategoryId'],
      ),
      matchedRuleId: serializer.fromJson<String?>(json['matchedRuleId']),
      status: serializer.fromJson<String>(json['status']),
      dedupHash: serializer.fromJson<String>(json['dedupHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'packageName': serializer.toJson<String>(packageName),
      'rawTitle': serializer.toJson<String>(rawTitle),
      'rawText': serializer.toJson<String>(rawText),
      'receivedAt': serializer.toJson<DateTime>(receivedAt),
      'parsedAmount': serializer.toJson<int>(parsedAmount),
      'parsedType': serializer.toJson<String>(parsedType),
      'parsedNote': serializer.toJson<String>(parsedNote),
      'suggestedAccountId': serializer.toJson<String?>(suggestedAccountId),
      'suggestedCategoryId': serializer.toJson<String?>(suggestedCategoryId),
      'matchedRuleId': serializer.toJson<String?>(matchedRuleId),
      'status': serializer.toJson<String>(status),
      'dedupHash': serializer.toJson<String>(dedupHash),
    };
  }

  NotificationDraft copyWith({
    String? id,
    String? packageName,
    String? rawTitle,
    String? rawText,
    DateTime? receivedAt,
    int? parsedAmount,
    String? parsedType,
    String? parsedNote,
    Value<String?> suggestedAccountId = const Value.absent(),
    Value<String?> suggestedCategoryId = const Value.absent(),
    Value<String?> matchedRuleId = const Value.absent(),
    String? status,
    String? dedupHash,
  }) => NotificationDraft(
    id: id ?? this.id,
    packageName: packageName ?? this.packageName,
    rawTitle: rawTitle ?? this.rawTitle,
    rawText: rawText ?? this.rawText,
    receivedAt: receivedAt ?? this.receivedAt,
    parsedAmount: parsedAmount ?? this.parsedAmount,
    parsedType: parsedType ?? this.parsedType,
    parsedNote: parsedNote ?? this.parsedNote,
    suggestedAccountId: suggestedAccountId.present
        ? suggestedAccountId.value
        : this.suggestedAccountId,
    suggestedCategoryId: suggestedCategoryId.present
        ? suggestedCategoryId.value
        : this.suggestedCategoryId,
    matchedRuleId: matchedRuleId.present
        ? matchedRuleId.value
        : this.matchedRuleId,
    status: status ?? this.status,
    dedupHash: dedupHash ?? this.dedupHash,
  );
  NotificationDraft copyWithCompanion(NotificationDraftsCompanion data) {
    return NotificationDraft(
      id: data.id.present ? data.id.value : this.id,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      rawTitle: data.rawTitle.present ? data.rawTitle.value : this.rawTitle,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      parsedAmount: data.parsedAmount.present
          ? data.parsedAmount.value
          : this.parsedAmount,
      parsedType: data.parsedType.present
          ? data.parsedType.value
          : this.parsedType,
      parsedNote: data.parsedNote.present
          ? data.parsedNote.value
          : this.parsedNote,
      suggestedAccountId: data.suggestedAccountId.present
          ? data.suggestedAccountId.value
          : this.suggestedAccountId,
      suggestedCategoryId: data.suggestedCategoryId.present
          ? data.suggestedCategoryId.value
          : this.suggestedCategoryId,
      matchedRuleId: data.matchedRuleId.present
          ? data.matchedRuleId.value
          : this.matchedRuleId,
      status: data.status.present ? data.status.value : this.status,
      dedupHash: data.dedupHash.present ? data.dedupHash.value : this.dedupHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationDraft(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('rawTitle: $rawTitle, ')
          ..write('rawText: $rawText, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('parsedAmount: $parsedAmount, ')
          ..write('parsedType: $parsedType, ')
          ..write('parsedNote: $parsedNote, ')
          ..write('suggestedAccountId: $suggestedAccountId, ')
          ..write('suggestedCategoryId: $suggestedCategoryId, ')
          ..write('matchedRuleId: $matchedRuleId, ')
          ..write('status: $status, ')
          ..write('dedupHash: $dedupHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packageName,
    rawTitle,
    rawText,
    receivedAt,
    parsedAmount,
    parsedType,
    parsedNote,
    suggestedAccountId,
    suggestedCategoryId,
    matchedRuleId,
    status,
    dedupHash,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationDraft &&
          other.id == this.id &&
          other.packageName == this.packageName &&
          other.rawTitle == this.rawTitle &&
          other.rawText == this.rawText &&
          other.receivedAt == this.receivedAt &&
          other.parsedAmount == this.parsedAmount &&
          other.parsedType == this.parsedType &&
          other.parsedNote == this.parsedNote &&
          other.suggestedAccountId == this.suggestedAccountId &&
          other.suggestedCategoryId == this.suggestedCategoryId &&
          other.matchedRuleId == this.matchedRuleId &&
          other.status == this.status &&
          other.dedupHash == this.dedupHash);
}

class NotificationDraftsCompanion extends UpdateCompanion<NotificationDraft> {
  final Value<String> id;
  final Value<String> packageName;
  final Value<String> rawTitle;
  final Value<String> rawText;
  final Value<DateTime> receivedAt;
  final Value<int> parsedAmount;
  final Value<String> parsedType;
  final Value<String> parsedNote;
  final Value<String?> suggestedAccountId;
  final Value<String?> suggestedCategoryId;
  final Value<String?> matchedRuleId;
  final Value<String> status;
  final Value<String> dedupHash;
  final Value<int> rowid;
  const NotificationDraftsCompanion({
    this.id = const Value.absent(),
    this.packageName = const Value.absent(),
    this.rawTitle = const Value.absent(),
    this.rawText = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.parsedAmount = const Value.absent(),
    this.parsedType = const Value.absent(),
    this.parsedNote = const Value.absent(),
    this.suggestedAccountId = const Value.absent(),
    this.suggestedCategoryId = const Value.absent(),
    this.matchedRuleId = const Value.absent(),
    this.status = const Value.absent(),
    this.dedupHash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationDraftsCompanion.insert({
    required String id,
    required String packageName,
    this.rawTitle = const Value.absent(),
    required String rawText,
    required DateTime receivedAt,
    required int parsedAmount,
    required String parsedType,
    this.parsedNote = const Value.absent(),
    this.suggestedAccountId = const Value.absent(),
    this.suggestedCategoryId = const Value.absent(),
    this.matchedRuleId = const Value.absent(),
    this.status = const Value.absent(),
    required String dedupHash,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       packageName = Value(packageName),
       rawText = Value(rawText),
       receivedAt = Value(receivedAt),
       parsedAmount = Value(parsedAmount),
       parsedType = Value(parsedType),
       dedupHash = Value(dedupHash);
  static Insertable<NotificationDraft> custom({
    Expression<String>? id,
    Expression<String>? packageName,
    Expression<String>? rawTitle,
    Expression<String>? rawText,
    Expression<DateTime>? receivedAt,
    Expression<int>? parsedAmount,
    Expression<String>? parsedType,
    Expression<String>? parsedNote,
    Expression<String>? suggestedAccountId,
    Expression<String>? suggestedCategoryId,
    Expression<String>? matchedRuleId,
    Expression<String>? status,
    Expression<String>? dedupHash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packageName != null) 'package_name': packageName,
      if (rawTitle != null) 'raw_title': rawTitle,
      if (rawText != null) 'raw_text': rawText,
      if (receivedAt != null) 'received_at': receivedAt,
      if (parsedAmount != null) 'parsed_amount': parsedAmount,
      if (parsedType != null) 'parsed_type': parsedType,
      if (parsedNote != null) 'parsed_note': parsedNote,
      if (suggestedAccountId != null)
        'suggested_account_id': suggestedAccountId,
      if (suggestedCategoryId != null)
        'suggested_category_id': suggestedCategoryId,
      if (matchedRuleId != null) 'matched_rule_id': matchedRuleId,
      if (status != null) 'status': status,
      if (dedupHash != null) 'dedup_hash': dedupHash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationDraftsCompanion copyWith({
    Value<String>? id,
    Value<String>? packageName,
    Value<String>? rawTitle,
    Value<String>? rawText,
    Value<DateTime>? receivedAt,
    Value<int>? parsedAmount,
    Value<String>? parsedType,
    Value<String>? parsedNote,
    Value<String?>? suggestedAccountId,
    Value<String?>? suggestedCategoryId,
    Value<String?>? matchedRuleId,
    Value<String>? status,
    Value<String>? dedupHash,
    Value<int>? rowid,
  }) {
    return NotificationDraftsCompanion(
      id: id ?? this.id,
      packageName: packageName ?? this.packageName,
      rawTitle: rawTitle ?? this.rawTitle,
      rawText: rawText ?? this.rawText,
      receivedAt: receivedAt ?? this.receivedAt,
      parsedAmount: parsedAmount ?? this.parsedAmount,
      parsedType: parsedType ?? this.parsedType,
      parsedNote: parsedNote ?? this.parsedNote,
      suggestedAccountId: suggestedAccountId ?? this.suggestedAccountId,
      suggestedCategoryId: suggestedCategoryId ?? this.suggestedCategoryId,
      matchedRuleId: matchedRuleId ?? this.matchedRuleId,
      status: status ?? this.status,
      dedupHash: dedupHash ?? this.dedupHash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (rawTitle.present) {
      map['raw_title'] = Variable<String>(rawTitle.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<DateTime>(receivedAt.value);
    }
    if (parsedAmount.present) {
      map['parsed_amount'] = Variable<int>(parsedAmount.value);
    }
    if (parsedType.present) {
      map['parsed_type'] = Variable<String>(parsedType.value);
    }
    if (parsedNote.present) {
      map['parsed_note'] = Variable<String>(parsedNote.value);
    }
    if (suggestedAccountId.present) {
      map['suggested_account_id'] = Variable<String>(suggestedAccountId.value);
    }
    if (suggestedCategoryId.present) {
      map['suggested_category_id'] = Variable<String>(
        suggestedCategoryId.value,
      );
    }
    if (matchedRuleId.present) {
      map['matched_rule_id'] = Variable<String>(matchedRuleId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (dedupHash.present) {
      map['dedup_hash'] = Variable<String>(dedupHash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationDraftsCompanion(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('rawTitle: $rawTitle, ')
          ..write('rawText: $rawText, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('parsedAmount: $parsedAmount, ')
          ..write('parsedType: $parsedType, ')
          ..write('parsedNote: $parsedNote, ')
          ..write('suggestedAccountId: $suggestedAccountId, ')
          ..write('suggestedCategoryId: $suggestedCategoryId, ')
          ..write('matchedRuleId: $matchedRuleId, ')
          ..write('status: $status, ')
          ..write('dedupHash: $dedupHash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $ParserRulesTable parserRules = $ParserRulesTable(this);
  late final $NotificationDraftsTable notificationDrafts =
      $NotificationDraftsTable(this);
  late final Index idxTransactionsOccurredAt = Index(
    'idx_transactions_occurred_at',
    'CREATE INDEX idx_transactions_occurred_at ON transactions (occurred_at)',
  );
  late final Index idxTransactionsDedupHash = Index(
    'idx_transactions_dedup_hash',
    'CREATE INDEX idx_transactions_dedup_hash ON transactions (dedup_hash)',
  );
  late final Index idxTransactionsAccountId = Index(
    'idx_transactions_account_id',
    'CREATE INDEX idx_transactions_account_id ON transactions (account_id)',
  );
  late final Index idxTransactionsToAccountId = Index(
    'idx_transactions_to_account_id',
    'CREATE INDEX idx_transactions_to_account_id ON transactions (to_account_id)',
  );
  late final Index idxNotificationDraftsDedupHash = Index(
    'idx_notification_drafts_dedup_hash',
    'CREATE INDEX idx_notification_drafts_dedup_hash ON notification_drafts (dedup_hash)',
  );
  late final Index idxNotificationDraftsStatus = Index(
    'idx_notification_drafts_status',
    'CREATE INDEX idx_notification_drafts_status ON notification_drafts (status)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    categories,
    transactions,
    budgets,
    parserRules,
    notificationDrafts,
    idxTransactionsOccurredAt,
    idxTransactionsDedupHash,
    idxTransactionsAccountId,
    idxTransactionsToAccountId,
    idxNotificationDraftsDedupHash,
    idxNotificationDraftsStatus,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder =
    AccountsCompanion Function({
      required String id,
      required String name,
      required String accountGroup,
      Value<int> initialBalance,
      Value<String> iconKey,
      Value<int> colorValue,
      Value<bool> includeInNetWorth,
      Value<int> sortOrder,
      Value<bool> isArchived,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$AccountsTableUpdateCompanionBuilder =
    AccountsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> accountGroup,
      Value<int> initialBalance,
      Value<String> iconKey,
      Value<int> colorValue,
      Value<bool> includeInNetWorth,
      Value<int> sortOrder,
      Value<bool> isArchived,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountGroup => $composableBuilder(
    column: $table.accountGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initialBalance => $composableBuilder(
    column: $table.initialBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includeInNetWorth => $composableBuilder(
    column: $table.includeInNetWorth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountGroup => $composableBuilder(
    column: $table.accountGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialBalance => $composableBuilder(
    column: $table.initialBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includeInNetWorth => $composableBuilder(
    column: $table.includeInNetWorth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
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

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get accountGroup => $composableBuilder(
    column: $table.accountGroup,
    builder: (column) => column,
  );

  GeneratedColumn<int> get initialBalance => $composableBuilder(
    column: $table.initialBalance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get includeInNetWorth => $composableBuilder(
    column: $table.includeInNetWorth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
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
                Value<String> name = const Value.absent(),
                Value<String> accountGroup = const Value.absent(),
                Value<int> initialBalance = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<bool> includeInNetWorth = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                name: name,
                accountGroup: accountGroup,
                initialBalance: initialBalance,
                iconKey: iconKey,
                colorValue: colorValue,
                includeInNetWorth: includeInNetWorth,
                sortOrder: sortOrder,
                isArchived: isArchived,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String accountGroup,
                Value<int> initialBalance = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<bool> includeInNetWorth = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                name: name,
                accountGroup: accountGroup,
                initialBalance: initialBalance,
                iconKey: iconKey,
                colorValue: colorValue,
                includeInNetWorth: includeInNetWorth,
                sortOrder: sortOrder,
                isArchived: isArchived,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      Value<String?> parentId,
      required String type,
      required String nameEn,
      required String nameVi,
      Value<String> iconKey,
      Value<int> colorValue,
      Value<int> sortOrder,
      Value<bool> isArchived,
      Value<int> rowid,
    });
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String?> parentId,
      Value<String> type,
      Value<String> nameEn,
      Value<String> nameVi,
      Value<String> iconKey,
      Value<int> colorValue,
      Value<int> sortOrder,
      Value<bool> isArchived,
      Value<int> rowid,
    });

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameVi => $composableBuilder(
    column: $table.nameVi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameVi => $composableBuilder(
    column: $table.nameVi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameVi =>
      $composableBuilder(column: $table.nameVi, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
    column: $table.colorValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          MoneyCategory,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (
            MoneyCategory,
            BaseReferences<_$AppDatabase, $CategoriesTable, MoneyCategory>,
          ),
          MoneyCategory,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameVi = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                parentId: parentId,
                type: type,
                nameEn: nameEn,
                nameVi: nameVi,
                iconKey: iconKey,
                colorValue: colorValue,
                sortOrder: sortOrder,
                isArchived: isArchived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> parentId = const Value.absent(),
                required String type,
                required String nameEn,
                required String nameVi,
                Value<String> iconKey = const Value.absent(),
                Value<int> colorValue = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                parentId: parentId,
                type: type,
                nameEn: nameEn,
                nameVi: nameVi,
                iconKey: iconKey,
                colorValue: colorValue,
                sortOrder: sortOrder,
                isArchived: isArchived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      MoneyCategory,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (
        MoneyCategory,
        BaseReferences<_$AppDatabase, $CategoriesTable, MoneyCategory>,
      ),
      MoneyCategory,
      PrefetchHooks Function()
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required String type,
      required int amount,
      required String accountId,
      Value<String?> toAccountId,
      Value<String?> categoryId,
      required DateTime occurredAt,
      Value<String> note,
      Value<String?> receiptLocalPath,
      Value<String?> receiptHash,
      Value<String> source,
      Value<String?> dedupHash,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<int> amount,
      Value<String> accountId,
      Value<String?> toAccountId,
      Value<String?> categoryId,
      Value<DateTime> occurredAt,
      Value<String> note,
      Value<String?> receiptLocalPath,
      Value<String?> receiptHash,
      Value<String> source,
      Value<String?> dedupHash,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptHash => $composableBuilder(
    column: $table.receiptHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupHash => $composableBuilder(
    column: $table.dedupHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptHash => $composableBuilder(
    column: $table.receiptHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupHash => $composableBuilder(
    column: $table.dedupHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get toAccountId => $composableBuilder(
    column: $table.toAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get receiptLocalPath => $composableBuilder(
    column: $table.receiptLocalPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptHash => $composableBuilder(
    column: $table.receiptHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get dedupHash =>
      $composableBuilder(column: $table.dedupHash, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          LedgerTransaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (
            LedgerTransaction,
            BaseReferences<
              _$AppDatabase,
              $TransactionsTable,
              LedgerTransaction
            >,
          ),
          LedgerTransaction,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> toAccountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> receiptLocalPath = const Value.absent(),
                Value<String?> receiptHash = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> dedupHash = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                type: type,
                amount: amount,
                accountId: accountId,
                toAccountId: toAccountId,
                categoryId: categoryId,
                occurredAt: occurredAt,
                note: note,
                receiptLocalPath: receiptLocalPath,
                receiptHash: receiptHash,
                source: source,
                dedupHash: dedupHash,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required int amount,
                required String accountId,
                Value<String?> toAccountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                required DateTime occurredAt,
                Value<String> note = const Value.absent(),
                Value<String?> receiptLocalPath = const Value.absent(),
                Value<String?> receiptHash = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> dedupHash = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                type: type,
                amount: amount,
                accountId: accountId,
                toAccountId: toAccountId,
                categoryId: categoryId,
                occurredAt: occurredAt,
                note: note,
                receiptLocalPath: receiptLocalPath,
                receiptHash: receiptHash,
                source: source,
                dedupHash: dedupHash,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      LedgerTransaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (
        LedgerTransaction,
        BaseReferences<_$AppDatabase, $TransactionsTable, LedgerTransaction>,
      ),
      LedgerTransaction,
      PrefetchHooks Function()
    >;
typedef $$BudgetsTableCreateCompanionBuilder =
    BudgetsCompanion Function({
      required String id,
      Value<String?> categoryId,
      required int amountLimit,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$BudgetsTableUpdateCompanionBuilder =
    BudgetsCompanion Function({
      Value<String> id,
      Value<String?> categoryId,
      Value<int> amountLimit,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$BudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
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

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountLimit => $composableBuilder(
    column: $table.amountLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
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

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountLimit => $composableBuilder(
    column: $table.amountLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountLimit => $composableBuilder(
    column: $table.amountLimit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BudgetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetsTable,
          Budget,
          $$BudgetsTableFilterComposer,
          $$BudgetsTableOrderingComposer,
          $$BudgetsTableAnnotationComposer,
          $$BudgetsTableCreateCompanionBuilder,
          $$BudgetsTableUpdateCompanionBuilder,
          (Budget, BaseReferences<_$AppDatabase, $BudgetsTable, Budget>),
          Budget,
          PrefetchHooks Function()
        > {
  $$BudgetsTableTableManager(_$AppDatabase db, $BudgetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<int> amountLimit = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetsCompanion(
                id: id,
                categoryId: categoryId,
                amountLimit: amountLimit,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> categoryId = const Value.absent(),
                required int amountLimit,
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BudgetsCompanion.insert(
                id: id,
                categoryId: categoryId,
                amountLimit: amountLimit,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetsTable,
      Budget,
      $$BudgetsTableFilterComposer,
      $$BudgetsTableOrderingComposer,
      $$BudgetsTableAnnotationComposer,
      $$BudgetsTableCreateCompanionBuilder,
      $$BudgetsTableUpdateCompanionBuilder,
      (Budget, BaseReferences<_$AppDatabase, $BudgetsTable, Budget>),
      Budget,
      PrefetchHooks Function()
    >;
typedef $$ParserRulesTableCreateCompanionBuilder =
    ParserRulesCompanion Function({
      required String id,
      required String name,
      required String packageName,
      required String regexPattern,
      Value<int> amountGroup,
      Value<String> directionMode,
      Value<String> incomeKeywords,
      Value<String> expenseKeywords,
      Value<int?> noteGroup,
      Value<String?> defaultAccountId,
      Value<String?> defaultCategoryId,
      Value<bool> isEnabled,
      Value<int> rowid,
    });
typedef $$ParserRulesTableUpdateCompanionBuilder =
    ParserRulesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> packageName,
      Value<String> regexPattern,
      Value<int> amountGroup,
      Value<String> directionMode,
      Value<String> incomeKeywords,
      Value<String> expenseKeywords,
      Value<int?> noteGroup,
      Value<String?> defaultAccountId,
      Value<String?> defaultCategoryId,
      Value<bool> isEnabled,
      Value<int> rowid,
    });

class $$ParserRulesTableFilterComposer
    extends Composer<_$AppDatabase, $ParserRulesTable> {
  $$ParserRulesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regexPattern => $composableBuilder(
    column: $table.regexPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountGroup => $composableBuilder(
    column: $table.amountGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get directionMode => $composableBuilder(
    column: $table.directionMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get incomeKeywords => $composableBuilder(
    column: $table.incomeKeywords,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expenseKeywords => $composableBuilder(
    column: $table.expenseKeywords,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noteGroup => $composableBuilder(
    column: $table.noteGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultAccountId => $composableBuilder(
    column: $table.defaultAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultCategoryId => $composableBuilder(
    column: $table.defaultCategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ParserRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $ParserRulesTable> {
  $$ParserRulesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regexPattern => $composableBuilder(
    column: $table.regexPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountGroup => $composableBuilder(
    column: $table.amountGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get directionMode => $composableBuilder(
    column: $table.directionMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeKeywords => $composableBuilder(
    column: $table.incomeKeywords,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expenseKeywords => $composableBuilder(
    column: $table.expenseKeywords,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noteGroup => $composableBuilder(
    column: $table.noteGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultAccountId => $composableBuilder(
    column: $table.defaultAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultCategoryId => $composableBuilder(
    column: $table.defaultCategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParserRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParserRulesTable> {
  $$ParserRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get regexPattern => $composableBuilder(
    column: $table.regexPattern,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountGroup => $composableBuilder(
    column: $table.amountGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get directionMode => $composableBuilder(
    column: $table.directionMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get incomeKeywords => $composableBuilder(
    column: $table.incomeKeywords,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expenseKeywords => $composableBuilder(
    column: $table.expenseKeywords,
    builder: (column) => column,
  );

  GeneratedColumn<int> get noteGroup =>
      $composableBuilder(column: $table.noteGroup, builder: (column) => column);

  GeneratedColumn<String> get defaultAccountId => $composableBuilder(
    column: $table.defaultAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultCategoryId => $composableBuilder(
    column: $table.defaultCategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);
}

class $$ParserRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParserRulesTable,
          ParserRule,
          $$ParserRulesTableFilterComposer,
          $$ParserRulesTableOrderingComposer,
          $$ParserRulesTableAnnotationComposer,
          $$ParserRulesTableCreateCompanionBuilder,
          $$ParserRulesTableUpdateCompanionBuilder,
          (
            ParserRule,
            BaseReferences<_$AppDatabase, $ParserRulesTable, ParserRule>,
          ),
          ParserRule,
          PrefetchHooks Function()
        > {
  $$ParserRulesTableTableManager(_$AppDatabase db, $ParserRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParserRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParserRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParserRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<String> regexPattern = const Value.absent(),
                Value<int> amountGroup = const Value.absent(),
                Value<String> directionMode = const Value.absent(),
                Value<String> incomeKeywords = const Value.absent(),
                Value<String> expenseKeywords = const Value.absent(),
                Value<int?> noteGroup = const Value.absent(),
                Value<String?> defaultAccountId = const Value.absent(),
                Value<String?> defaultCategoryId = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParserRulesCompanion(
                id: id,
                name: name,
                packageName: packageName,
                regexPattern: regexPattern,
                amountGroup: amountGroup,
                directionMode: directionMode,
                incomeKeywords: incomeKeywords,
                expenseKeywords: expenseKeywords,
                noteGroup: noteGroup,
                defaultAccountId: defaultAccountId,
                defaultCategoryId: defaultCategoryId,
                isEnabled: isEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String packageName,
                required String regexPattern,
                Value<int> amountGroup = const Value.absent(),
                Value<String> directionMode = const Value.absent(),
                Value<String> incomeKeywords = const Value.absent(),
                Value<String> expenseKeywords = const Value.absent(),
                Value<int?> noteGroup = const Value.absent(),
                Value<String?> defaultAccountId = const Value.absent(),
                Value<String?> defaultCategoryId = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParserRulesCompanion.insert(
                id: id,
                name: name,
                packageName: packageName,
                regexPattern: regexPattern,
                amountGroup: amountGroup,
                directionMode: directionMode,
                incomeKeywords: incomeKeywords,
                expenseKeywords: expenseKeywords,
                noteGroup: noteGroup,
                defaultAccountId: defaultAccountId,
                defaultCategoryId: defaultCategoryId,
                isEnabled: isEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ParserRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParserRulesTable,
      ParserRule,
      $$ParserRulesTableFilterComposer,
      $$ParserRulesTableOrderingComposer,
      $$ParserRulesTableAnnotationComposer,
      $$ParserRulesTableCreateCompanionBuilder,
      $$ParserRulesTableUpdateCompanionBuilder,
      (
        ParserRule,
        BaseReferences<_$AppDatabase, $ParserRulesTable, ParserRule>,
      ),
      ParserRule,
      PrefetchHooks Function()
    >;
typedef $$NotificationDraftsTableCreateCompanionBuilder =
    NotificationDraftsCompanion Function({
      required String id,
      required String packageName,
      Value<String> rawTitle,
      required String rawText,
      required DateTime receivedAt,
      required int parsedAmount,
      required String parsedType,
      Value<String> parsedNote,
      Value<String?> suggestedAccountId,
      Value<String?> suggestedCategoryId,
      Value<String?> matchedRuleId,
      Value<String> status,
      required String dedupHash,
      Value<int> rowid,
    });
typedef $$NotificationDraftsTableUpdateCompanionBuilder =
    NotificationDraftsCompanion Function({
      Value<String> id,
      Value<String> packageName,
      Value<String> rawTitle,
      Value<String> rawText,
      Value<DateTime> receivedAt,
      Value<int> parsedAmount,
      Value<String> parsedType,
      Value<String> parsedNote,
      Value<String?> suggestedAccountId,
      Value<String?> suggestedCategoryId,
      Value<String?> matchedRuleId,
      Value<String> status,
      Value<String> dedupHash,
      Value<int> rowid,
    });

class $$NotificationDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationDraftsTable> {
  $$NotificationDraftsTableFilterComposer({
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

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawTitle => $composableBuilder(
    column: $table.rawTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parsedType => $composableBuilder(
    column: $table.parsedType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parsedNote => $composableBuilder(
    column: $table.parsedNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedAccountId => $composableBuilder(
    column: $table.suggestedAccountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedCategoryId => $composableBuilder(
    column: $table.suggestedCategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchedRuleId => $composableBuilder(
    column: $table.matchedRuleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupHash => $composableBuilder(
    column: $table.dedupHash,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationDraftsTable> {
  $$NotificationDraftsTableOrderingComposer({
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

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawTitle => $composableBuilder(
    column: $table.rawTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedType => $composableBuilder(
    column: $table.parsedType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedNote => $composableBuilder(
    column: $table.parsedNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedAccountId => $composableBuilder(
    column: $table.suggestedAccountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedCategoryId => $composableBuilder(
    column: $table.suggestedCategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchedRuleId => $composableBuilder(
    column: $table.matchedRuleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupHash => $composableBuilder(
    column: $table.dedupHash,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationDraftsTable> {
  $$NotificationDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawTitle =>
      $composableBuilder(column: $table.rawTitle, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<DateTime> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get parsedAmount => $composableBuilder(
    column: $table.parsedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parsedType => $composableBuilder(
    column: $table.parsedType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parsedNote => $composableBuilder(
    column: $table.parsedNote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get suggestedAccountId => $composableBuilder(
    column: $table.suggestedAccountId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get suggestedCategoryId => $composableBuilder(
    column: $table.suggestedCategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get matchedRuleId => $composableBuilder(
    column: $table.matchedRuleId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get dedupHash =>
      $composableBuilder(column: $table.dedupHash, builder: (column) => column);
}

class $$NotificationDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationDraftsTable,
          NotificationDraft,
          $$NotificationDraftsTableFilterComposer,
          $$NotificationDraftsTableOrderingComposer,
          $$NotificationDraftsTableAnnotationComposer,
          $$NotificationDraftsTableCreateCompanionBuilder,
          $$NotificationDraftsTableUpdateCompanionBuilder,
          (
            NotificationDraft,
            BaseReferences<
              _$AppDatabase,
              $NotificationDraftsTable,
              NotificationDraft
            >,
          ),
          NotificationDraft,
          PrefetchHooks Function()
        > {
  $$NotificationDraftsTableTableManager(
    _$AppDatabase db,
    $NotificationDraftsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationDraftsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<String> rawTitle = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<DateTime> receivedAt = const Value.absent(),
                Value<int> parsedAmount = const Value.absent(),
                Value<String> parsedType = const Value.absent(),
                Value<String> parsedNote = const Value.absent(),
                Value<String?> suggestedAccountId = const Value.absent(),
                Value<String?> suggestedCategoryId = const Value.absent(),
                Value<String?> matchedRuleId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> dedupHash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationDraftsCompanion(
                id: id,
                packageName: packageName,
                rawTitle: rawTitle,
                rawText: rawText,
                receivedAt: receivedAt,
                parsedAmount: parsedAmount,
                parsedType: parsedType,
                parsedNote: parsedNote,
                suggestedAccountId: suggestedAccountId,
                suggestedCategoryId: suggestedCategoryId,
                matchedRuleId: matchedRuleId,
                status: status,
                dedupHash: dedupHash,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String packageName,
                Value<String> rawTitle = const Value.absent(),
                required String rawText,
                required DateTime receivedAt,
                required int parsedAmount,
                required String parsedType,
                Value<String> parsedNote = const Value.absent(),
                Value<String?> suggestedAccountId = const Value.absent(),
                Value<String?> suggestedCategoryId = const Value.absent(),
                Value<String?> matchedRuleId = const Value.absent(),
                Value<String> status = const Value.absent(),
                required String dedupHash,
                Value<int> rowid = const Value.absent(),
              }) => NotificationDraftsCompanion.insert(
                id: id,
                packageName: packageName,
                rawTitle: rawTitle,
                rawText: rawText,
                receivedAt: receivedAt,
                parsedAmount: parsedAmount,
                parsedType: parsedType,
                parsedNote: parsedNote,
                suggestedAccountId: suggestedAccountId,
                suggestedCategoryId: suggestedCategoryId,
                matchedRuleId: matchedRuleId,
                status: status,
                dedupHash: dedupHash,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationDraftsTable,
      NotificationDraft,
      $$NotificationDraftsTableFilterComposer,
      $$NotificationDraftsTableOrderingComposer,
      $$NotificationDraftsTableAnnotationComposer,
      $$NotificationDraftsTableCreateCompanionBuilder,
      $$NotificationDraftsTableUpdateCompanionBuilder,
      (
        NotificationDraft,
        BaseReferences<
          _$AppDatabase,
          $NotificationDraftsTable,
          NotificationDraft
        >,
      ),
      NotificationDraft,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$ParserRulesTableTableManager get parserRules =>
      $$ParserRulesTableTableManager(_db, _db.parserRules);
  $$NotificationDraftsTableTableManager get notificationDrafts =>
      $$NotificationDraftsTableTableManager(_db, _db.notificationDrafts);
}
