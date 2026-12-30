// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'noe_database.dart';

// ignore_for_file: type=lint
class $AccountGroupsTableTable extends AccountGroupsTable
    with TableInfo<$AccountGroupsTableTable, AccountGroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountGroupsTableTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _groupTypeMeta = const VerificationMeta(
    'groupType',
  );
  @override
  late final GeneratedColumn<String> groupType = GeneratedColumn<String>(
    'group_type',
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
    defaultValue: const Constant('landmark'),
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    groupType,
    iconKey,
    colorHex,
    isArchived,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountGroupRow> instance, {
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
    if (data.containsKey('group_type')) {
      context.handle(
        _groupTypeMeta,
        groupType.isAcceptableOrUnknown(data['group_type']!, _groupTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_groupTypeMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountGroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountGroupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      groupType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_type'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AccountGroupsTableTable createAlias(String alias) {
    return $AccountGroupsTableTable(attachedDatabase, alias);
  }
}

class AccountGroupRow extends DataClass implements Insertable<AccountGroupRow> {
  final String id;
  final String name;
  final String groupType;
  final String iconKey;
  final String colorHex;
  final bool isArchived;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  const AccountGroupRow({
    required this.id,
    required this.name,
    required this.groupType,
    required this.iconKey,
    required this.colorHex,
    required this.isArchived,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['group_type'] = Variable<String>(groupType);
    map['icon_key'] = Variable<String>(iconKey);
    map['color_hex'] = Variable<String>(colorHex);
    map['is_archived'] = Variable<bool>(isArchived);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AccountGroupsTableCompanion toCompanion(bool nullToAbsent) {
    return AccountGroupsTableCompanion(
      id: Value(id),
      name: Value(name),
      groupType: Value(groupType),
      iconKey: Value(iconKey),
      colorHex: Value(colorHex),
      isArchived: Value(isArchived),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AccountGroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountGroupRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      groupType: serializer.fromJson<String>(json['groupType']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'groupType': serializer.toJson<String>(groupType),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorHex': serializer.toJson<String>(colorHex),
      'isArchived': serializer.toJson<bool>(isArchived),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AccountGroupRow copyWith({
    String? id,
    String? name,
    String? groupType,
    String? iconKey,
    String? colorHex,
    bool? isArchived,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
  }) => AccountGroupRow(
    id: id ?? this.id,
    name: name ?? this.name,
    groupType: groupType ?? this.groupType,
    iconKey: iconKey ?? this.iconKey,
    colorHex: colorHex ?? this.colorHex,
    isArchived: isArchived ?? this.isArchived,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AccountGroupRow copyWithCompanion(AccountGroupsTableCompanion data) {
    return AccountGroupRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      groupType: data.groupType.present ? data.groupType.value : this.groupType,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountGroupRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('groupType: $groupType, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorHex: $colorHex, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    groupType,
    iconKey,
    colorHex,
    isArchived,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountGroupRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.groupType == this.groupType &&
          other.iconKey == this.iconKey &&
          other.colorHex == this.colorHex &&
          other.isArchived == this.isArchived &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AccountGroupsTableCompanion extends UpdateCompanion<AccountGroupRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> groupType;
  final Value<String> iconKey;
  final Value<String> colorHex;
  final Value<bool> isArchived;
  final Value<int> sortOrder;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AccountGroupsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.groupType = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountGroupsTableCompanion.insert({
    required String id,
    required String name,
    required String groupType,
    this.iconKey = const Value.absent(),
    required String colorHex,
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       groupType = Value(groupType),
       colorHex = Value(colorHex),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AccountGroupRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? groupType,
    Expression<String>? iconKey,
    Expression<String>? colorHex,
    Expression<bool>? isArchived,
    Expression<int>? sortOrder,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (groupType != null) 'group_type': groupType,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorHex != null) 'color_hex': colorHex,
      if (isArchived != null) 'is_archived': isArchived,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountGroupsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? groupType,
    Value<String>? iconKey,
    Value<String>? colorHex,
    Value<bool>? isArchived,
    Value<int>? sortOrder,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AccountGroupsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      groupType: groupType ?? this.groupType,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (groupType.present) {
      map['group_type'] = Variable<String>(groupType.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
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
    return (StringBuffer('AccountGroupsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('groupType: $groupType, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorHex: $colorHex, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTableTable extends AccountsTable
    with TableInfo<$AccountsTableTable, AccountRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountGroupIdMeta = const VerificationMeta(
    'accountGroupId',
  );
  @override
  late final GeneratedColumn<String> accountGroupId = GeneratedColumn<String>(
    'account_group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES account_groups (id) ON DELETE RESTRICT',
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
  );
  static const VerificationMeta _subAccountAliasesMeta = const VerificationMeta(
    'subAccountAliases',
  );
  @override
  late final GeneratedColumn<String> subAccountAliases =
      GeneratedColumn<String>(
        'sub_account_aliases',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _ownerAliasesMeta = const VerificationMeta(
    'ownerAliases',
  );
  @override
  late final GeneratedColumn<String> ownerAliases = GeneratedColumn<String>(
    'owner_aliases',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isDefaultInGroupMeta = const VerificationMeta(
    'isDefaultInGroup',
  );
  @override
  late final GeneratedColumn<bool> isDefaultInGroup = GeneratedColumn<bool>(
    'is_default_in_group',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default_in_group" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountGroupId,
    name,
    subAccountAliases,
    ownerAliases,
    isDefaultInGroup,
    isArchived,
    createdAt,
    updatedAt,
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
    if (data.containsKey('account_group_id')) {
      context.handle(
        _accountGroupIdMeta,
        accountGroupId.isAcceptableOrUnknown(
          data['account_group_id']!,
          _accountGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountGroupIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sub_account_aliases')) {
      context.handle(
        _subAccountAliasesMeta,
        subAccountAliases.isAcceptableOrUnknown(
          data['sub_account_aliases']!,
          _subAccountAliasesMeta,
        ),
      );
    }
    if (data.containsKey('owner_aliases')) {
      context.handle(
        _ownerAliasesMeta,
        ownerAliases.isAcceptableOrUnknown(
          data['owner_aliases']!,
          _ownerAliasesMeta,
        ),
      );
    }
    if (data.containsKey('is_default_in_group')) {
      context.handle(
        _isDefaultInGroupMeta,
        isDefaultInGroup.isAcceptableOrUnknown(
          data['is_default_in_group']!,
          _isDefaultInGroupMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {accountGroupId, name},
  ];
  @override
  AccountRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_group_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      subAccountAliases: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sub_account_aliases'],
      )!,
      ownerAliases: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_aliases'],
      )!,
      isDefaultInGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default_in_group'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AccountsTableTable createAlias(String alias) {
    return $AccountsTableTable(attachedDatabase, alias);
  }
}

class AccountRow extends DataClass implements Insertable<AccountRow> {
  final String id;
  final String accountGroupId;
  final String name;
  final String subAccountAliases;
  final String ownerAliases;
  final bool isDefaultInGroup;
  final bool isArchived;
  final int createdAt;
  final int updatedAt;
  const AccountRow({
    required this.id,
    required this.accountGroupId,
    required this.name,
    required this.subAccountAliases,
    required this.ownerAliases,
    required this.isDefaultInGroup,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_group_id'] = Variable<String>(accountGroupId);
    map['name'] = Variable<String>(name);
    map['sub_account_aliases'] = Variable<String>(subAccountAliases);
    map['owner_aliases'] = Variable<String>(ownerAliases);
    map['is_default_in_group'] = Variable<bool>(isDefaultInGroup);
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AccountsTableCompanion toCompanion(bool nullToAbsent) {
    return AccountsTableCompanion(
      id: Value(id),
      accountGroupId: Value(accountGroupId),
      name: Value(name),
      subAccountAliases: Value(subAccountAliases),
      ownerAliases: Value(ownerAliases),
      isDefaultInGroup: Value(isDefaultInGroup),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AccountRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountRow(
      id: serializer.fromJson<String>(json['id']),
      accountGroupId: serializer.fromJson<String>(json['accountGroupId']),
      name: serializer.fromJson<String>(json['name']),
      subAccountAliases: serializer.fromJson<String>(json['subAccountAliases']),
      ownerAliases: serializer.fromJson<String>(json['ownerAliases']),
      isDefaultInGroup: serializer.fromJson<bool>(json['isDefaultInGroup']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountGroupId': serializer.toJson<String>(accountGroupId),
      'name': serializer.toJson<String>(name),
      'subAccountAliases': serializer.toJson<String>(subAccountAliases),
      'ownerAliases': serializer.toJson<String>(ownerAliases),
      'isDefaultInGroup': serializer.toJson<bool>(isDefaultInGroup),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AccountRow copyWith({
    String? id,
    String? accountGroupId,
    String? name,
    String? subAccountAliases,
    String? ownerAliases,
    bool? isDefaultInGroup,
    bool? isArchived,
    int? createdAt,
    int? updatedAt,
  }) => AccountRow(
    id: id ?? this.id,
    accountGroupId: accountGroupId ?? this.accountGroupId,
    name: name ?? this.name,
    subAccountAliases: subAccountAliases ?? this.subAccountAliases,
    ownerAliases: ownerAliases ?? this.ownerAliases,
    isDefaultInGroup: isDefaultInGroup ?? this.isDefaultInGroup,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AccountRow copyWithCompanion(AccountsTableCompanion data) {
    return AccountRow(
      id: data.id.present ? data.id.value : this.id,
      accountGroupId: data.accountGroupId.present
          ? data.accountGroupId.value
          : this.accountGroupId,
      name: data.name.present ? data.name.value : this.name,
      subAccountAliases: data.subAccountAliases.present
          ? data.subAccountAliases.value
          : this.subAccountAliases,
      ownerAliases: data.ownerAliases.present
          ? data.ownerAliases.value
          : this.ownerAliases,
      isDefaultInGroup: data.isDefaultInGroup.present
          ? data.isDefaultInGroup.value
          : this.isDefaultInGroup,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountRow(')
          ..write('id: $id, ')
          ..write('accountGroupId: $accountGroupId, ')
          ..write('name: $name, ')
          ..write('subAccountAliases: $subAccountAliases, ')
          ..write('ownerAliases: $ownerAliases, ')
          ..write('isDefaultInGroup: $isDefaultInGroup, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountGroupId,
    name,
    subAccountAliases,
    ownerAliases,
    isDefaultInGroup,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountRow &&
          other.id == this.id &&
          other.accountGroupId == this.accountGroupId &&
          other.name == this.name &&
          other.subAccountAliases == this.subAccountAliases &&
          other.ownerAliases == this.ownerAliases &&
          other.isDefaultInGroup == this.isDefaultInGroup &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AccountsTableCompanion extends UpdateCompanion<AccountRow> {
  final Value<String> id;
  final Value<String> accountGroupId;
  final Value<String> name;
  final Value<String> subAccountAliases;
  final Value<String> ownerAliases;
  final Value<bool> isDefaultInGroup;
  final Value<bool> isArchived;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AccountsTableCompanion({
    this.id = const Value.absent(),
    this.accountGroupId = const Value.absent(),
    this.name = const Value.absent(),
    this.subAccountAliases = const Value.absent(),
    this.ownerAliases = const Value.absent(),
    this.isDefaultInGroup = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsTableCompanion.insert({
    required String id,
    required String accountGroupId,
    required String name,
    this.subAccountAliases = const Value.absent(),
    this.ownerAliases = const Value.absent(),
    this.isDefaultInGroup = const Value.absent(),
    this.isArchived = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountGroupId = Value(accountGroupId),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AccountRow> custom({
    Expression<String>? id,
    Expression<String>? accountGroupId,
    Expression<String>? name,
    Expression<String>? subAccountAliases,
    Expression<String>? ownerAliases,
    Expression<bool>? isDefaultInGroup,
    Expression<bool>? isArchived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountGroupId != null) 'account_group_id': accountGroupId,
      if (name != null) 'name': name,
      if (subAccountAliases != null) 'sub_account_aliases': subAccountAliases,
      if (ownerAliases != null) 'owner_aliases': ownerAliases,
      if (isDefaultInGroup != null) 'is_default_in_group': isDefaultInGroup,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? accountGroupId,
    Value<String>? name,
    Value<String>? subAccountAliases,
    Value<String>? ownerAliases,
    Value<bool>? isDefaultInGroup,
    Value<bool>? isArchived,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AccountsTableCompanion(
      id: id ?? this.id,
      accountGroupId: accountGroupId ?? this.accountGroupId,
      name: name ?? this.name,
      subAccountAliases: subAccountAliases ?? this.subAccountAliases,
      ownerAliases: ownerAliases ?? this.ownerAliases,
      isDefaultInGroup: isDefaultInGroup ?? this.isDefaultInGroup,
      isArchived: isArchived ?? this.isArchived,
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
    if (accountGroupId.present) {
      map['account_group_id'] = Variable<String>(accountGroupId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (subAccountAliases.present) {
      map['sub_account_aliases'] = Variable<String>(subAccountAliases.value);
    }
    if (ownerAliases.present) {
      map['owner_aliases'] = Variable<String>(ownerAliases.value);
    }
    if (isDefaultInGroup.present) {
      map['is_default_in_group'] = Variable<bool>(isDefaultInGroup.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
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
    return (StringBuffer('AccountsTableCompanion(')
          ..write('id: $id, ')
          ..write('accountGroupId: $accountGroupId, ')
          ..write('name: $name, ')
          ..write('subAccountAliases: $subAccountAliases, ')
          ..write('ownerAliases: $ownerAliases, ')
          ..write('isDefaultInGroup: $isDefaultInGroup, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationSourcesTableTable extends NotificationSourcesTable
    with TableInfo<$NotificationSourcesTableTable, NotificationSourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationSourcesTableTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _appLabelMeta = const VerificationMeta(
    'appLabel',
  );
  @override
  late final GeneratedColumn<String> appLabel = GeneratedColumn<String>(
    'app_label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountGroupIdMeta = const VerificationMeta(
    'accountGroupId',
  );
  @override
  late final GeneratedColumn<String> accountGroupId = GeneratedColumn<String>(
    'account_group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES account_groups (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _defaultAccountIdMeta = const VerificationMeta(
    'defaultAccountId',
  );
  @override
  late final GeneratedColumn<String> defaultAccountId = GeneratedColumn<String>(
    'default_account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE RESTRICT',
    ),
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
    defaultValue: const Constant(false),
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
  List<GeneratedColumn> get $columns => [
    id,
    packageName,
    appLabel,
    accountGroupId,
    defaultAccountId,
    isEnabled,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationSourceRow> instance, {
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
    if (data.containsKey('app_label')) {
      context.handle(
        _appLabelMeta,
        appLabel.isAcceptableOrUnknown(data['app_label']!, _appLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_appLabelMeta);
    }
    if (data.containsKey('account_group_id')) {
      context.handle(
        _accountGroupIdMeta,
        accountGroupId.isAcceptableOrUnknown(
          data['account_group_id']!,
          _accountGroupIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountGroupIdMeta);
    }
    if (data.containsKey('default_account_id')) {
      context.handle(
        _defaultAccountIdMeta,
        defaultAccountId.isAcceptableOrUnknown(
          data['default_account_id']!,
          _defaultAccountIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultAccountIdMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationSourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationSourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      appLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_label'],
      )!,
      accountGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_group_id'],
      )!,
      defaultAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_account_id'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotificationSourcesTableTable createAlias(String alias) {
    return $NotificationSourcesTableTable(attachedDatabase, alias);
  }
}

class NotificationSourceRow extends DataClass
    implements Insertable<NotificationSourceRow> {
  final String id;
  final String packageName;
  final String appLabel;
  final String accountGroupId;
  final String defaultAccountId;
  final bool isEnabled;
  final int updatedAt;
  const NotificationSourceRow({
    required this.id,
    required this.packageName,
    required this.appLabel,
    required this.accountGroupId,
    required this.defaultAccountId,
    required this.isEnabled,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['package_name'] = Variable<String>(packageName);
    map['app_label'] = Variable<String>(appLabel);
    map['account_group_id'] = Variable<String>(accountGroupId);
    map['default_account_id'] = Variable<String>(defaultAccountId);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  NotificationSourcesTableCompanion toCompanion(bool nullToAbsent) {
    return NotificationSourcesTableCompanion(
      id: Value(id),
      packageName: Value(packageName),
      appLabel: Value(appLabel),
      accountGroupId: Value(accountGroupId),
      defaultAccountId: Value(defaultAccountId),
      isEnabled: Value(isEnabled),
      updatedAt: Value(updatedAt),
    );
  }

  factory NotificationSourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationSourceRow(
      id: serializer.fromJson<String>(json['id']),
      packageName: serializer.fromJson<String>(json['packageName']),
      appLabel: serializer.fromJson<String>(json['appLabel']),
      accountGroupId: serializer.fromJson<String>(json['accountGroupId']),
      defaultAccountId: serializer.fromJson<String>(json['defaultAccountId']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'packageName': serializer.toJson<String>(packageName),
      'appLabel': serializer.toJson<String>(appLabel),
      'accountGroupId': serializer.toJson<String>(accountGroupId),
      'defaultAccountId': serializer.toJson<String>(defaultAccountId),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  NotificationSourceRow copyWith({
    String? id,
    String? packageName,
    String? appLabel,
    String? accountGroupId,
    String? defaultAccountId,
    bool? isEnabled,
    int? updatedAt,
  }) => NotificationSourceRow(
    id: id ?? this.id,
    packageName: packageName ?? this.packageName,
    appLabel: appLabel ?? this.appLabel,
    accountGroupId: accountGroupId ?? this.accountGroupId,
    defaultAccountId: defaultAccountId ?? this.defaultAccountId,
    isEnabled: isEnabled ?? this.isEnabled,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NotificationSourceRow copyWithCompanion(
    NotificationSourcesTableCompanion data,
  ) {
    return NotificationSourceRow(
      id: data.id.present ? data.id.value : this.id,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      appLabel: data.appLabel.present ? data.appLabel.value : this.appLabel,
      accountGroupId: data.accountGroupId.present
          ? data.accountGroupId.value
          : this.accountGroupId,
      defaultAccountId: data.defaultAccountId.present
          ? data.defaultAccountId.value
          : this.defaultAccountId,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationSourceRow(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('appLabel: $appLabel, ')
          ..write('accountGroupId: $accountGroupId, ')
          ..write('defaultAccountId: $defaultAccountId, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packageName,
    appLabel,
    accountGroupId,
    defaultAccountId,
    isEnabled,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationSourceRow &&
          other.id == this.id &&
          other.packageName == this.packageName &&
          other.appLabel == this.appLabel &&
          other.accountGroupId == this.accountGroupId &&
          other.defaultAccountId == this.defaultAccountId &&
          other.isEnabled == this.isEnabled &&
          other.updatedAt == this.updatedAt);
}

class NotificationSourcesTableCompanion
    extends UpdateCompanion<NotificationSourceRow> {
  final Value<String> id;
  final Value<String> packageName;
  final Value<String> appLabel;
  final Value<String> accountGroupId;
  final Value<String> defaultAccountId;
  final Value<bool> isEnabled;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const NotificationSourcesTableCompanion({
    this.id = const Value.absent(),
    this.packageName = const Value.absent(),
    this.appLabel = const Value.absent(),
    this.accountGroupId = const Value.absent(),
    this.defaultAccountId = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationSourcesTableCompanion.insert({
    required String id,
    required String packageName,
    required String appLabel,
    required String accountGroupId,
    required String defaultAccountId,
    this.isEnabled = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       packageName = Value(packageName),
       appLabel = Value(appLabel),
       accountGroupId = Value(accountGroupId),
       defaultAccountId = Value(defaultAccountId),
       updatedAt = Value(updatedAt);
  static Insertable<NotificationSourceRow> custom({
    Expression<String>? id,
    Expression<String>? packageName,
    Expression<String>? appLabel,
    Expression<String>? accountGroupId,
    Expression<String>? defaultAccountId,
    Expression<bool>? isEnabled,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packageName != null) 'package_name': packageName,
      if (appLabel != null) 'app_label': appLabel,
      if (accountGroupId != null) 'account_group_id': accountGroupId,
      if (defaultAccountId != null) 'default_account_id': defaultAccountId,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationSourcesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? packageName,
    Value<String>? appLabel,
    Value<String>? accountGroupId,
    Value<String>? defaultAccountId,
    Value<bool>? isEnabled,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotificationSourcesTableCompanion(
      id: id ?? this.id,
      packageName: packageName ?? this.packageName,
      appLabel: appLabel ?? this.appLabel,
      accountGroupId: accountGroupId ?? this.accountGroupId,
      defaultAccountId: defaultAccountId ?? this.defaultAccountId,
      isEnabled: isEnabled ?? this.isEnabled,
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
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (appLabel.present) {
      map['app_label'] = Variable<String>(appLabel.value);
    }
    if (accountGroupId.present) {
      map['account_group_id'] = Variable<String>(accountGroupId.value);
    }
    if (defaultAccountId.present) {
      map['default_account_id'] = Variable<String>(defaultAccountId.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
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
    return (StringBuffer('NotificationSourcesTableCompanion(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('appLabel: $appLabel, ')
          ..write('accountGroupId: $accountGroupId, ')
          ..write('defaultAccountId: $defaultAccountId, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTableTable extends CategoriesTable
    with TableInfo<$CategoriesTableTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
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
    defaultValue: const Constant('tag'),
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#94A3B8'),
  );
  static const VerificationMeta _isSystemDefaultMeta = const VerificationMeta(
    'isSystemDefault',
  );
  @override
  late final GeneratedColumn<bool> isSystemDefault = GeneratedColumn<bool>(
    'is_system_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_system_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    iconKey,
    colorHex,
    isSystemDefault,
    isArchived,
    sortOrder,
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
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('is_system_default')) {
      context.handle(
        _isSystemDefaultMeta,
        isSystemDefault.isAcceptableOrUnknown(
          data['is_system_default']!,
          _isSystemDefaultMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kind, name},
  ];
  @override
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      isSystemDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_system_default'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $CategoriesTableTable createAlias(String alias) {
    return $CategoriesTableTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String name;
  final String kind;
  final String iconKey;
  final String colorHex;
  final bool isSystemDefault;
  final bool isArchived;
  final int sortOrder;
  const CategoryRow({
    required this.id,
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorHex,
    required this.isSystemDefault,
    required this.isArchived,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['icon_key'] = Variable<String>(iconKey);
    map['color_hex'] = Variable<String>(colorHex);
    map['is_system_default'] = Variable<bool>(isSystemDefault);
    map['is_archived'] = Variable<bool>(isArchived);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CategoriesTableCompanion toCompanion(bool nullToAbsent) {
    return CategoriesTableCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      iconKey: Value(iconKey),
      colorHex: Value(colorHex),
      isSystemDefault: Value(isSystemDefault),
      isArchived: Value(isArchived),
      sortOrder: Value(sortOrder),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      isSystemDefault: serializer.fromJson<bool>(json['isSystemDefault']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorHex': serializer.toJson<String>(colorHex),
      'isSystemDefault': serializer.toJson<bool>(isSystemDefault),
      'isArchived': serializer.toJson<bool>(isArchived),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CategoryRow copyWith({
    String? id,
    String? name,
    String? kind,
    String? iconKey,
    String? colorHex,
    bool? isSystemDefault,
    bool? isArchived,
    int? sortOrder,
  }) => CategoryRow(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    iconKey: iconKey ?? this.iconKey,
    colorHex: colorHex ?? this.colorHex,
    isSystemDefault: isSystemDefault ?? this.isSystemDefault,
    isArchived: isArchived ?? this.isArchived,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  CategoryRow copyWithCompanion(CategoriesTableCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isSystemDefault: data.isSystemDefault.present
          ? data.isSystemDefault.value
          : this.isSystemDefault,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorHex: $colorHex, ')
          ..write('isSystemDefault: $isSystemDefault, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    iconKey,
    colorHex,
    isSystemDefault,
    isArchived,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.iconKey == this.iconKey &&
          other.colorHex == this.colorHex &&
          other.isSystemDefault == this.isSystemDefault &&
          other.isArchived == this.isArchived &&
          other.sortOrder == this.sortOrder);
}

class CategoriesTableCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<String> iconKey;
  final Value<String> colorHex;
  final Value<bool> isSystemDefault;
  final Value<bool> isArchived;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const CategoriesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isSystemDefault = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesTableCompanion.insert({
    required String id,
    required String name,
    required String kind,
    this.iconKey = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isSystemDefault = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       kind = Value(kind);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? iconKey,
    Expression<String>? colorHex,
    Expression<bool>? isSystemDefault,
    Expression<bool>? isArchived,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorHex != null) 'color_hex': colorHex,
      if (isSystemDefault != null) 'is_system_default': isSystemDefault,
      if (isArchived != null) 'is_archived': isArchived,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<String>? iconKey,
    Value<String>? colorHex,
    Value<bool>? isSystemDefault,
    Value<bool>? isArchived,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return CategoriesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      isSystemDefault: isSystemDefault ?? this.isSystemDefault,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (isSystemDefault.present) {
      map['is_system_default'] = Variable<bool>(isSystemDefault.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorHex: $colorHex, ')
          ..write('isSystemDefault: $isSystemDefault, ')
          ..write('isArchived: $isArchived, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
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
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  final int updatedAt;
  const AppSettingRow({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      key: Value(key),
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
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  AppSettingRow copyWith({String? key, String? value, int? updatedAt}) =>
      AppSettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AppSettingRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String key,
    required String value,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTableTable extends TransactionsTable
    with TableInfo<$TransactionsTableTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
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
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('IDR'),
  );
  static const VerificationMeta _originalAmountMinorMeta =
      const VerificationMeta('originalAmountMinor');
  @override
  late final GeneratedColumn<int> originalAmountMinor = GeneratedColumn<int>(
    'original_amount_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
      'REFERENCES accounts (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _destinationAccountIdMeta =
      const VerificationMeta('destinationAccountId');
  @override
  late final GeneratedColumn<String> destinationAccountId =
      GeneratedColumn<String>(
        'destination_account_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES accounts (id) ON DELETE RESTRICT',
        ),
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
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _merchantNameMeta = const VerificationMeta(
    'merchantName',
  );
  @override
  late final GeneratedColumn<String> merchantName = GeneratedColumn<String>(
    'merchant_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationHashMeta = const VerificationMeta(
    'notificationHash',
  );
  @override
  late final GeneratedColumn<String> notificationHash = GeneratedColumn<String>(
    'notification_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _pairedNotificationHashMeta =
      const VerificationMeta('pairedNotificationHash');
  @override
  late final GeneratedColumn<String> pairedNotificationHash =
      GeneratedColumn<String>(
        'paired_notification_hash',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    status,
    amount,
    currencyCode,
    originalAmountMinor,
    accountId,
    destinationAccountId,
    categoryId,
    merchantName,
    note,
    occurredAt,
    sourceType,
    notificationHash,
    pairedNotificationHash,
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
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    }
    if (data.containsKey('original_amount_minor')) {
      context.handle(
        _originalAmountMinorMeta,
        originalAmountMinor.isAcceptableOrUnknown(
          data['original_amount_minor']!,
          _originalAmountMinorMeta,
        ),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('destination_account_id')) {
      context.handle(
        _destinationAccountIdMeta,
        destinationAccountId.isAcceptableOrUnknown(
          data['destination_account_id']!,
          _destinationAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('merchant_name')) {
      context.handle(
        _merchantNameMeta,
        merchantName.isAcceptableOrUnknown(
          data['merchant_name']!,
          _merchantNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_merchantNameMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('notification_hash')) {
      context.handle(
        _notificationHashMeta,
        notificationHash.isAcceptableOrUnknown(
          data['notification_hash']!,
          _notificationHashMeta,
        ),
      );
    }
    if (data.containsKey('paired_notification_hash')) {
      context.handle(
        _pairedNotificationHashMeta,
        pairedNotificationHash.isAcceptableOrUnknown(
          data['paired_notification_hash']!,
          _pairedNotificationHashMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      )!,
      originalAmountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}original_amount_minor'],
      ),
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      destinationAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_account_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      merchantName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant_name'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      notificationHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_hash'],
      ),
      pairedNotificationHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paired_notification_hash'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TransactionsTableTable createAlias(String alias) {
    return $TransactionsTableTable(attachedDatabase, alias);
  }
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final String type;
  final String status;
  final int? amount;
  final String currencyCode;
  final int? originalAmountMinor;
  final String accountId;
  final String? destinationAccountId;
  final String? categoryId;
  final String merchantName;
  final String note;
  final int occurredAt;
  final String sourceType;
  final String? notificationHash;
  final String? pairedNotificationHash;
  final int createdAt;
  final int updatedAt;
  const TransactionRow({
    required this.id,
    required this.type,
    required this.status,
    this.amount,
    required this.currencyCode,
    this.originalAmountMinor,
    required this.accountId,
    this.destinationAccountId,
    this.categoryId,
    required this.merchantName,
    required this.note,
    required this.occurredAt,
    required this.sourceType,
    this.notificationHash,
    this.pairedNotificationHash,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    map['currency_code'] = Variable<String>(currencyCode);
    if (!nullToAbsent || originalAmountMinor != null) {
      map['original_amount_minor'] = Variable<int>(originalAmountMinor);
    }
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || destinationAccountId != null) {
      map['destination_account_id'] = Variable<String>(destinationAccountId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['merchant_name'] = Variable<String>(merchantName);
    map['note'] = Variable<String>(note);
    map['occurred_at'] = Variable<int>(occurredAt);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || notificationHash != null) {
      map['notification_hash'] = Variable<String>(notificationHash);
    }
    if (!nullToAbsent || pairedNotificationHash != null) {
      map['paired_notification_hash'] = Variable<String>(
        pairedNotificationHash,
      );
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  TransactionsTableCompanion toCompanion(bool nullToAbsent) {
    return TransactionsTableCompanion(
      id: Value(id),
      type: Value(type),
      status: Value(status),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      currencyCode: Value(currencyCode),
      originalAmountMinor: originalAmountMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(originalAmountMinor),
      accountId: Value(accountId),
      destinationAccountId: destinationAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationAccountId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      merchantName: Value(merchantName),
      note: Value(note),
      occurredAt: Value(occurredAt),
      sourceType: Value(sourceType),
      notificationHash: notificationHash == null && nullToAbsent
          ? const Value.absent()
          : Value(notificationHash),
      pairedNotificationHash: pairedNotificationHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pairedNotificationHash),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      status: serializer.fromJson<String>(json['status']),
      amount: serializer.fromJson<int?>(json['amount']),
      currencyCode: serializer.fromJson<String>(json['currencyCode']),
      originalAmountMinor: serializer.fromJson<int?>(
        json['originalAmountMinor'],
      ),
      accountId: serializer.fromJson<String>(json['accountId']),
      destinationAccountId: serializer.fromJson<String?>(
        json['destinationAccountId'],
      ),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      merchantName: serializer.fromJson<String>(json['merchantName']),
      note: serializer.fromJson<String>(json['note']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      notificationHash: serializer.fromJson<String?>(json['notificationHash']),
      pairedNotificationHash: serializer.fromJson<String?>(
        json['pairedNotificationHash'],
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'status': serializer.toJson<String>(status),
      'amount': serializer.toJson<int?>(amount),
      'currencyCode': serializer.toJson<String>(currencyCode),
      'originalAmountMinor': serializer.toJson<int?>(originalAmountMinor),
      'accountId': serializer.toJson<String>(accountId),
      'destinationAccountId': serializer.toJson<String?>(destinationAccountId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'merchantName': serializer.toJson<String>(merchantName),
      'note': serializer.toJson<String>(note),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'sourceType': serializer.toJson<String>(sourceType),
      'notificationHash': serializer.toJson<String?>(notificationHash),
      'pairedNotificationHash': serializer.toJson<String?>(
        pairedNotificationHash,
      ),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  TransactionRow copyWith({
    String? id,
    String? type,
    String? status,
    Value<int?> amount = const Value.absent(),
    String? currencyCode,
    Value<int?> originalAmountMinor = const Value.absent(),
    String? accountId,
    Value<String?> destinationAccountId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    String? merchantName,
    String? note,
    int? occurredAt,
    String? sourceType,
    Value<String?> notificationHash = const Value.absent(),
    Value<String?> pairedNotificationHash = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => TransactionRow(
    id: id ?? this.id,
    type: type ?? this.type,
    status: status ?? this.status,
    amount: amount.present ? amount.value : this.amount,
    currencyCode: currencyCode ?? this.currencyCode,
    originalAmountMinor: originalAmountMinor.present
        ? originalAmountMinor.value
        : this.originalAmountMinor,
    accountId: accountId ?? this.accountId,
    destinationAccountId: destinationAccountId.present
        ? destinationAccountId.value
        : this.destinationAccountId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    merchantName: merchantName ?? this.merchantName,
    note: note ?? this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    sourceType: sourceType ?? this.sourceType,
    notificationHash: notificationHash.present
        ? notificationHash.value
        : this.notificationHash,
    pairedNotificationHash: pairedNotificationHash.present
        ? pairedNotificationHash.value
        : this.pairedNotificationHash,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TransactionRow copyWithCompanion(TransactionsTableCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      amount: data.amount.present ? data.amount.value : this.amount,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      originalAmountMinor: data.originalAmountMinor.present
          ? data.originalAmountMinor.value
          : this.originalAmountMinor,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      destinationAccountId: data.destinationAccountId.present
          ? data.destinationAccountId.value
          : this.destinationAccountId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      merchantName: data.merchantName.present
          ? data.merchantName.value
          : this.merchantName,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      notificationHash: data.notificationHash.present
          ? data.notificationHash.value
          : this.notificationHash,
      pairedNotificationHash: data.pairedNotificationHash.present
          ? data.pairedNotificationHash.value
          : this.pairedNotificationHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('amount: $amount, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('originalAmountMinor: $originalAmountMinor, ')
          ..write('accountId: $accountId, ')
          ..write('destinationAccountId: $destinationAccountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('merchantName: $merchantName, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('sourceType: $sourceType, ')
          ..write('notificationHash: $notificationHash, ')
          ..write('pairedNotificationHash: $pairedNotificationHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    status,
    amount,
    currencyCode,
    originalAmountMinor,
    accountId,
    destinationAccountId,
    categoryId,
    merchantName,
    note,
    occurredAt,
    sourceType,
    notificationHash,
    pairedNotificationHash,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.status == this.status &&
          other.amount == this.amount &&
          other.currencyCode == this.currencyCode &&
          other.originalAmountMinor == this.originalAmountMinor &&
          other.accountId == this.accountId &&
          other.destinationAccountId == this.destinationAccountId &&
          other.categoryId == this.categoryId &&
          other.merchantName == this.merchantName &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.sourceType == this.sourceType &&
          other.notificationHash == this.notificationHash &&
          other.pairedNotificationHash == this.pairedNotificationHash &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TransactionsTableCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> status;
  final Value<int?> amount;
  final Value<String> currencyCode;
  final Value<int?> originalAmountMinor;
  final Value<String> accountId;
  final Value<String?> destinationAccountId;
  final Value<String?> categoryId;
  final Value<String> merchantName;
  final Value<String> note;
  final Value<int> occurredAt;
  final Value<String> sourceType;
  final Value<String?> notificationHash;
  final Value<String?> pairedNotificationHash;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const TransactionsTableCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.amount = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.originalAmountMinor = const Value.absent(),
    this.accountId = const Value.absent(),
    this.destinationAccountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.merchantName = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.notificationHash = const Value.absent(),
    this.pairedNotificationHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsTableCompanion.insert({
    required String id,
    required String type,
    required String status,
    this.amount = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.originalAmountMinor = const Value.absent(),
    required String accountId,
    this.destinationAccountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    required String merchantName,
    this.note = const Value.absent(),
    required int occurredAt,
    required String sourceType,
    this.notificationHash = const Value.absent(),
    this.pairedNotificationHash = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       status = Value(status),
       accountId = Value(accountId),
       merchantName = Value(merchantName),
       occurredAt = Value(occurredAt),
       sourceType = Value(sourceType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? status,
    Expression<int>? amount,
    Expression<String>? currencyCode,
    Expression<int>? originalAmountMinor,
    Expression<String>? accountId,
    Expression<String>? destinationAccountId,
    Expression<String>? categoryId,
    Expression<String>? merchantName,
    Expression<String>? note,
    Expression<int>? occurredAt,
    Expression<String>? sourceType,
    Expression<String>? notificationHash,
    Expression<String>? pairedNotificationHash,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (amount != null) 'amount': amount,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (originalAmountMinor != null)
        'original_amount_minor': originalAmountMinor,
      if (accountId != null) 'account_id': accountId,
      if (destinationAccountId != null)
        'destination_account_id': destinationAccountId,
      if (categoryId != null) 'category_id': categoryId,
      if (merchantName != null) 'merchant_name': merchantName,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (sourceType != null) 'source_type': sourceType,
      if (notificationHash != null) 'notification_hash': notificationHash,
      if (pairedNotificationHash != null)
        'paired_notification_hash': pairedNotificationHash,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? status,
    Value<int?>? amount,
    Value<String>? currencyCode,
    Value<int?>? originalAmountMinor,
    Value<String>? accountId,
    Value<String?>? destinationAccountId,
    Value<String?>? categoryId,
    Value<String>? merchantName,
    Value<String>? note,
    Value<int>? occurredAt,
    Value<String>? sourceType,
    Value<String?>? notificationHash,
    Value<String?>? pairedNotificationHash,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return TransactionsTableCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      currencyCode: currencyCode ?? this.currencyCode,
      originalAmountMinor: originalAmountMinor ?? this.originalAmountMinor,
      accountId: accountId ?? this.accountId,
      destinationAccountId: destinationAccountId ?? this.destinationAccountId,
      categoryId: categoryId ?? this.categoryId,
      merchantName: merchantName ?? this.merchantName,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      sourceType: sourceType ?? this.sourceType,
      notificationHash: notificationHash ?? this.notificationHash,
      pairedNotificationHash:
          pairedNotificationHash ?? this.pairedNotificationHash,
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
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (originalAmountMinor.present) {
      map['original_amount_minor'] = Variable<int>(originalAmountMinor.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (destinationAccountId.present) {
      map['destination_account_id'] = Variable<String>(
        destinationAccountId.value,
      );
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (merchantName.present) {
      map['merchant_name'] = Variable<String>(merchantName.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (notificationHash.present) {
      map['notification_hash'] = Variable<String>(notificationHash.value);
    }
    if (pairedNotificationHash.present) {
      map['paired_notification_hash'] = Variable<String>(
        pairedNotificationHash.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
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
    return (StringBuffer('TransactionsTableCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('amount: $amount, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('originalAmountMinor: $originalAmountMinor, ')
          ..write('accountId: $accountId, ')
          ..write('destinationAccountId: $destinationAccountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('merchantName: $merchantName, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('sourceType: $sourceType, ')
          ..write('notificationHash: $notificationHash, ')
          ..write('pairedNotificationHash: $pairedNotificationHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParserRulesTableTable extends ParserRulesTable
    with TableInfo<$ParserRulesTableTable, ParserRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParserRulesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES notification_sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _targetAccountIdMeta = const VerificationMeta(
    'targetAccountId',
  );
  @override
  late final GeneratedColumn<String> targetAccountId = GeneratedColumn<String>(
    'target_account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _ruleNameMeta = const VerificationMeta(
    'ruleName',
  );
  @override
  late final GeneratedColumn<String> ruleName = GeneratedColumn<String>(
    'rule_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchTitlePatternMeta = const VerificationMeta(
    'matchTitlePattern',
  );
  @override
  late final GeneratedColumn<String> matchTitlePattern =
      GeneratedColumn<String>(
        'match_title_pattern',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _matchBodyPatternMeta = const VerificationMeta(
    'matchBodyPattern',
  );
  @override
  late final GeneratedColumn<String> matchBodyPattern = GeneratedColumn<String>(
    'match_body_pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountRegexMeta = const VerificationMeta(
    'amountRegex',
  );
  @override
  late final GeneratedColumn<String> amountRegex = GeneratedColumn<String>(
    'amount_regex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyRegexMeta = const VerificationMeta(
    'currencyRegex',
  );
  @override
  late final GeneratedColumn<String> currencyRegex = GeneratedColumn<String>(
    'currency_regex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _merchantRegexMeta = const VerificationMeta(
    'merchantRegex',
  );
  @override
  late final GeneratedColumn<String> merchantRegex = GeneratedColumn<String>(
    'merchant_regex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pocketRegexMeta = const VerificationMeta(
    'pocketRegex',
  );
  @override
  late final GeneratedColumn<String> pocketRegex = GeneratedColumn<String>(
    'pocket_regex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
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
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    targetAccountId,
    ruleName,
    direction,
    matchTitlePattern,
    matchBodyPattern,
    amountRegex,
    currencyRegex,
    merchantRegex,
    pocketRegex,
    priority,
    isActive,
    isCustom,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parser_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParserRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('target_account_id')) {
      context.handle(
        _targetAccountIdMeta,
        targetAccountId.isAcceptableOrUnknown(
          data['target_account_id']!,
          _targetAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('rule_name')) {
      context.handle(
        _ruleNameMeta,
        ruleName.isAcceptableOrUnknown(data['rule_name']!, _ruleNameMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleNameMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('match_title_pattern')) {
      context.handle(
        _matchTitlePatternMeta,
        matchTitlePattern.isAcceptableOrUnknown(
          data['match_title_pattern']!,
          _matchTitlePatternMeta,
        ),
      );
    }
    if (data.containsKey('match_body_pattern')) {
      context.handle(
        _matchBodyPatternMeta,
        matchBodyPattern.isAcceptableOrUnknown(
          data['match_body_pattern']!,
          _matchBodyPatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchBodyPatternMeta);
    }
    if (data.containsKey('amount_regex')) {
      context.handle(
        _amountRegexMeta,
        amountRegex.isAcceptableOrUnknown(
          data['amount_regex']!,
          _amountRegexMeta,
        ),
      );
    }
    if (data.containsKey('currency_regex')) {
      context.handle(
        _currencyRegexMeta,
        currencyRegex.isAcceptableOrUnknown(
          data['currency_regex']!,
          _currencyRegexMeta,
        ),
      );
    }
    if (data.containsKey('merchant_regex')) {
      context.handle(
        _merchantRegexMeta,
        merchantRegex.isAcceptableOrUnknown(
          data['merchant_regex']!,
          _merchantRegexMeta,
        ),
      );
    }
    if (data.containsKey('pocket_regex')) {
      context.handle(
        _pocketRegexMeta,
        pocketRegex.isAcceptableOrUnknown(
          data['pocket_regex']!,
          _pocketRegexMeta,
        ),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ParserRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParserRuleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      targetAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_account_id'],
      ),
      ruleName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_name'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      matchTitlePattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_title_pattern'],
      ),
      matchBodyPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_body_pattern'],
      )!,
      amountRegex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount_regex'],
      ),
      currencyRegex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_regex'],
      ),
      merchantRegex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant_regex'],
      ),
      pocketRegex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pocket_regex'],
      ),
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ParserRulesTableTable createAlias(String alias) {
    return $ParserRulesTableTable(attachedDatabase, alias);
  }
}

class ParserRuleRow extends DataClass implements Insertable<ParserRuleRow> {
  final String id;
  final String sourceId;
  final String? targetAccountId;
  final String ruleName;
  final String direction;
  final String? matchTitlePattern;
  final String matchBodyPattern;
  final String? amountRegex;
  final String? currencyRegex;
  final String? merchantRegex;
  final String? pocketRegex;
  final int priority;
  final bool isActive;
  final bool isCustom;
  final int updatedAt;
  const ParserRuleRow({
    required this.id,
    required this.sourceId,
    this.targetAccountId,
    required this.ruleName,
    required this.direction,
    this.matchTitlePattern,
    required this.matchBodyPattern,
    this.amountRegex,
    this.currencyRegex,
    this.merchantRegex,
    this.pocketRegex,
    required this.priority,
    required this.isActive,
    required this.isCustom,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_id'] = Variable<String>(sourceId);
    if (!nullToAbsent || targetAccountId != null) {
      map['target_account_id'] = Variable<String>(targetAccountId);
    }
    map['rule_name'] = Variable<String>(ruleName);
    map['direction'] = Variable<String>(direction);
    if (!nullToAbsent || matchTitlePattern != null) {
      map['match_title_pattern'] = Variable<String>(matchTitlePattern);
    }
    map['match_body_pattern'] = Variable<String>(matchBodyPattern);
    if (!nullToAbsent || amountRegex != null) {
      map['amount_regex'] = Variable<String>(amountRegex);
    }
    if (!nullToAbsent || currencyRegex != null) {
      map['currency_regex'] = Variable<String>(currencyRegex);
    }
    if (!nullToAbsent || merchantRegex != null) {
      map['merchant_regex'] = Variable<String>(merchantRegex);
    }
    if (!nullToAbsent || pocketRegex != null) {
      map['pocket_regex'] = Variable<String>(pocketRegex);
    }
    map['priority'] = Variable<int>(priority);
    map['is_active'] = Variable<bool>(isActive);
    map['is_custom'] = Variable<bool>(isCustom);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ParserRulesTableCompanion toCompanion(bool nullToAbsent) {
    return ParserRulesTableCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      targetAccountId: targetAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetAccountId),
      ruleName: Value(ruleName),
      direction: Value(direction),
      matchTitlePattern: matchTitlePattern == null && nullToAbsent
          ? const Value.absent()
          : Value(matchTitlePattern),
      matchBodyPattern: Value(matchBodyPattern),
      amountRegex: amountRegex == null && nullToAbsent
          ? const Value.absent()
          : Value(amountRegex),
      currencyRegex: currencyRegex == null && nullToAbsent
          ? const Value.absent()
          : Value(currencyRegex),
      merchantRegex: merchantRegex == null && nullToAbsent
          ? const Value.absent()
          : Value(merchantRegex),
      pocketRegex: pocketRegex == null && nullToAbsent
          ? const Value.absent()
          : Value(pocketRegex),
      priority: Value(priority),
      isActive: Value(isActive),
      isCustom: Value(isCustom),
      updatedAt: Value(updatedAt),
    );
  }

  factory ParserRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParserRuleRow(
      id: serializer.fromJson<String>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      targetAccountId: serializer.fromJson<String?>(json['targetAccountId']),
      ruleName: serializer.fromJson<String>(json['ruleName']),
      direction: serializer.fromJson<String>(json['direction']),
      matchTitlePattern: serializer.fromJson<String?>(
        json['matchTitlePattern'],
      ),
      matchBodyPattern: serializer.fromJson<String>(json['matchBodyPattern']),
      amountRegex: serializer.fromJson<String?>(json['amountRegex']),
      currencyRegex: serializer.fromJson<String?>(json['currencyRegex']),
      merchantRegex: serializer.fromJson<String?>(json['merchantRegex']),
      pocketRegex: serializer.fromJson<String?>(json['pocketRegex']),
      priority: serializer.fromJson<int>(json['priority']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'targetAccountId': serializer.toJson<String?>(targetAccountId),
      'ruleName': serializer.toJson<String>(ruleName),
      'direction': serializer.toJson<String>(direction),
      'matchTitlePattern': serializer.toJson<String?>(matchTitlePattern),
      'matchBodyPattern': serializer.toJson<String>(matchBodyPattern),
      'amountRegex': serializer.toJson<String?>(amountRegex),
      'currencyRegex': serializer.toJson<String?>(currencyRegex),
      'merchantRegex': serializer.toJson<String?>(merchantRegex),
      'pocketRegex': serializer.toJson<String?>(pocketRegex),
      'priority': serializer.toJson<int>(priority),
      'isActive': serializer.toJson<bool>(isActive),
      'isCustom': serializer.toJson<bool>(isCustom),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ParserRuleRow copyWith({
    String? id,
    String? sourceId,
    Value<String?> targetAccountId = const Value.absent(),
    String? ruleName,
    String? direction,
    Value<String?> matchTitlePattern = const Value.absent(),
    String? matchBodyPattern,
    Value<String?> amountRegex = const Value.absent(),
    Value<String?> currencyRegex = const Value.absent(),
    Value<String?> merchantRegex = const Value.absent(),
    Value<String?> pocketRegex = const Value.absent(),
    int? priority,
    bool? isActive,
    bool? isCustom,
    int? updatedAt,
  }) => ParserRuleRow(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    targetAccountId: targetAccountId.present
        ? targetAccountId.value
        : this.targetAccountId,
    ruleName: ruleName ?? this.ruleName,
    direction: direction ?? this.direction,
    matchTitlePattern: matchTitlePattern.present
        ? matchTitlePattern.value
        : this.matchTitlePattern,
    matchBodyPattern: matchBodyPattern ?? this.matchBodyPattern,
    amountRegex: amountRegex.present ? amountRegex.value : this.amountRegex,
    currencyRegex: currencyRegex.present
        ? currencyRegex.value
        : this.currencyRegex,
    merchantRegex: merchantRegex.present
        ? merchantRegex.value
        : this.merchantRegex,
    pocketRegex: pocketRegex.present ? pocketRegex.value : this.pocketRegex,
    priority: priority ?? this.priority,
    isActive: isActive ?? this.isActive,
    isCustom: isCustom ?? this.isCustom,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ParserRuleRow copyWithCompanion(ParserRulesTableCompanion data) {
    return ParserRuleRow(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      targetAccountId: data.targetAccountId.present
          ? data.targetAccountId.value
          : this.targetAccountId,
      ruleName: data.ruleName.present ? data.ruleName.value : this.ruleName,
      direction: data.direction.present ? data.direction.value : this.direction,
      matchTitlePattern: data.matchTitlePattern.present
          ? data.matchTitlePattern.value
          : this.matchTitlePattern,
      matchBodyPattern: data.matchBodyPattern.present
          ? data.matchBodyPattern.value
          : this.matchBodyPattern,
      amountRegex: data.amountRegex.present
          ? data.amountRegex.value
          : this.amountRegex,
      currencyRegex: data.currencyRegex.present
          ? data.currencyRegex.value
          : this.currencyRegex,
      merchantRegex: data.merchantRegex.present
          ? data.merchantRegex.value
          : this.merchantRegex,
      pocketRegex: data.pocketRegex.present
          ? data.pocketRegex.value
          : this.pocketRegex,
      priority: data.priority.present ? data.priority.value : this.priority,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParserRuleRow(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('targetAccountId: $targetAccountId, ')
          ..write('ruleName: $ruleName, ')
          ..write('direction: $direction, ')
          ..write('matchTitlePattern: $matchTitlePattern, ')
          ..write('matchBodyPattern: $matchBodyPattern, ')
          ..write('amountRegex: $amountRegex, ')
          ..write('currencyRegex: $currencyRegex, ')
          ..write('merchantRegex: $merchantRegex, ')
          ..write('pocketRegex: $pocketRegex, ')
          ..write('priority: $priority, ')
          ..write('isActive: $isActive, ')
          ..write('isCustom: $isCustom, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceId,
    targetAccountId,
    ruleName,
    direction,
    matchTitlePattern,
    matchBodyPattern,
    amountRegex,
    currencyRegex,
    merchantRegex,
    pocketRegex,
    priority,
    isActive,
    isCustom,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParserRuleRow &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.targetAccountId == this.targetAccountId &&
          other.ruleName == this.ruleName &&
          other.direction == this.direction &&
          other.matchTitlePattern == this.matchTitlePattern &&
          other.matchBodyPattern == this.matchBodyPattern &&
          other.amountRegex == this.amountRegex &&
          other.currencyRegex == this.currencyRegex &&
          other.merchantRegex == this.merchantRegex &&
          other.pocketRegex == this.pocketRegex &&
          other.priority == this.priority &&
          other.isActive == this.isActive &&
          other.isCustom == this.isCustom &&
          other.updatedAt == this.updatedAt);
}

class ParserRulesTableCompanion extends UpdateCompanion<ParserRuleRow> {
  final Value<String> id;
  final Value<String> sourceId;
  final Value<String?> targetAccountId;
  final Value<String> ruleName;
  final Value<String> direction;
  final Value<String?> matchTitlePattern;
  final Value<String> matchBodyPattern;
  final Value<String?> amountRegex;
  final Value<String?> currencyRegex;
  final Value<String?> merchantRegex;
  final Value<String?> pocketRegex;
  final Value<int> priority;
  final Value<bool> isActive;
  final Value<bool> isCustom;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ParserRulesTableCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.targetAccountId = const Value.absent(),
    this.ruleName = const Value.absent(),
    this.direction = const Value.absent(),
    this.matchTitlePattern = const Value.absent(),
    this.matchBodyPattern = const Value.absent(),
    this.amountRegex = const Value.absent(),
    this.currencyRegex = const Value.absent(),
    this.merchantRegex = const Value.absent(),
    this.pocketRegex = const Value.absent(),
    this.priority = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParserRulesTableCompanion.insert({
    required String id,
    required String sourceId,
    this.targetAccountId = const Value.absent(),
    required String ruleName,
    required String direction,
    this.matchTitlePattern = const Value.absent(),
    required String matchBodyPattern,
    this.amountRegex = const Value.absent(),
    this.currencyRegex = const Value.absent(),
    this.merchantRegex = const Value.absent(),
    this.pocketRegex = const Value.absent(),
    this.priority = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isCustom = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourceId = Value(sourceId),
       ruleName = Value(ruleName),
       direction = Value(direction),
       matchBodyPattern = Value(matchBodyPattern),
       updatedAt = Value(updatedAt);
  static Insertable<ParserRuleRow> custom({
    Expression<String>? id,
    Expression<String>? sourceId,
    Expression<String>? targetAccountId,
    Expression<String>? ruleName,
    Expression<String>? direction,
    Expression<String>? matchTitlePattern,
    Expression<String>? matchBodyPattern,
    Expression<String>? amountRegex,
    Expression<String>? currencyRegex,
    Expression<String>? merchantRegex,
    Expression<String>? pocketRegex,
    Expression<int>? priority,
    Expression<bool>? isActive,
    Expression<bool>? isCustom,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (targetAccountId != null) 'target_account_id': targetAccountId,
      if (ruleName != null) 'rule_name': ruleName,
      if (direction != null) 'direction': direction,
      if (matchTitlePattern != null) 'match_title_pattern': matchTitlePattern,
      if (matchBodyPattern != null) 'match_body_pattern': matchBodyPattern,
      if (amountRegex != null) 'amount_regex': amountRegex,
      if (currencyRegex != null) 'currency_regex': currencyRegex,
      if (merchantRegex != null) 'merchant_regex': merchantRegex,
      if (pocketRegex != null) 'pocket_regex': pocketRegex,
      if (priority != null) 'priority': priority,
      if (isActive != null) 'is_active': isActive,
      if (isCustom != null) 'is_custom': isCustom,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParserRulesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? sourceId,
    Value<String?>? targetAccountId,
    Value<String>? ruleName,
    Value<String>? direction,
    Value<String?>? matchTitlePattern,
    Value<String>? matchBodyPattern,
    Value<String?>? amountRegex,
    Value<String?>? currencyRegex,
    Value<String?>? merchantRegex,
    Value<String?>? pocketRegex,
    Value<int>? priority,
    Value<bool>? isActive,
    Value<bool>? isCustom,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ParserRulesTableCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      targetAccountId: targetAccountId ?? this.targetAccountId,
      ruleName: ruleName ?? this.ruleName,
      direction: direction ?? this.direction,
      matchTitlePattern: matchTitlePattern ?? this.matchTitlePattern,
      matchBodyPattern: matchBodyPattern ?? this.matchBodyPattern,
      amountRegex: amountRegex ?? this.amountRegex,
      currencyRegex: currencyRegex ?? this.currencyRegex,
      merchantRegex: merchantRegex ?? this.merchantRegex,
      pocketRegex: pocketRegex ?? this.pocketRegex,
      priority: priority ?? this.priority,
      isActive: isActive ?? this.isActive,
      isCustom: isCustom ?? this.isCustom,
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
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (targetAccountId.present) {
      map['target_account_id'] = Variable<String>(targetAccountId.value);
    }
    if (ruleName.present) {
      map['rule_name'] = Variable<String>(ruleName.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (matchTitlePattern.present) {
      map['match_title_pattern'] = Variable<String>(matchTitlePattern.value);
    }
    if (matchBodyPattern.present) {
      map['match_body_pattern'] = Variable<String>(matchBodyPattern.value);
    }
    if (amountRegex.present) {
      map['amount_regex'] = Variable<String>(amountRegex.value);
    }
    if (currencyRegex.present) {
      map['currency_regex'] = Variable<String>(currencyRegex.value);
    }
    if (merchantRegex.present) {
      map['merchant_regex'] = Variable<String>(merchantRegex.value);
    }
    if (pocketRegex.present) {
      map['pocket_regex'] = Variable<String>(pocketRegex.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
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
    return (StringBuffer('ParserRulesTableCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('targetAccountId: $targetAccountId, ')
          ..write('ruleName: $ruleName, ')
          ..write('direction: $direction, ')
          ..write('matchTitlePattern: $matchTitlePattern, ')
          ..write('matchBodyPattern: $matchBodyPattern, ')
          ..write('amountRegex: $amountRegex, ')
          ..write('currencyRegex: $currencyRegex, ')
          ..write('merchantRegex: $merchantRegex, ')
          ..write('pocketRegex: $pocketRegex, ')
          ..write('priority: $priority, ')
          ..write('isActive: $isActive, ')
          ..write('isCustom: $isCustom, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MerchantCategoryRulesTableTable extends MerchantCategoryRulesTable
    with TableInfo<$MerchantCategoryRulesTableTable, MerchantCategoryRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantCategoryRulesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keywordPatternMeta = const VerificationMeta(
    'keywordPattern',
  );
  @override
  late final GeneratedColumn<String> keywordPattern = GeneratedColumn<String>(
    'keyword_pattern',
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
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _matchCountMeta = const VerificationMeta(
    'matchCount',
  );
  @override
  late final GeneratedColumn<int> matchCount = GeneratedColumn<int>(
    'match_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isAutoLearnedMeta = const VerificationMeta(
    'isAutoLearned',
  );
  @override
  late final GeneratedColumn<bool> isAutoLearned = GeneratedColumn<bool>(
    'is_auto_learned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_auto_learned" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  List<GeneratedColumn> get $columns => [
    id,
    keywordPattern,
    kind,
    categoryId,
    matchCount,
    isAutoLearned,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchant_category_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<MerchantCategoryRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('keyword_pattern')) {
      context.handle(
        _keywordPatternMeta,
        keywordPattern.isAcceptableOrUnknown(
          data['keyword_pattern']!,
          _keywordPatternMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_keywordPatternMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('match_count')) {
      context.handle(
        _matchCountMeta,
        matchCount.isAcceptableOrUnknown(data['match_count']!, _matchCountMeta),
      );
    }
    if (data.containsKey('is_auto_learned')) {
      context.handle(
        _isAutoLearnedMeta,
        isAutoLearned.isAcceptableOrUnknown(
          data['is_auto_learned']!,
          _isAutoLearnedMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {keywordPattern, kind},
  ];
  @override
  MerchantCategoryRuleRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MerchantCategoryRuleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      keywordPattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keyword_pattern'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      matchCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_count'],
      )!,
      isAutoLearned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_auto_learned'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MerchantCategoryRulesTableTable createAlias(String alias) {
    return $MerchantCategoryRulesTableTable(attachedDatabase, alias);
  }
}

class MerchantCategoryRuleRow extends DataClass
    implements Insertable<MerchantCategoryRuleRow> {
  final String id;
  final String keywordPattern;
  final String kind;
  final String categoryId;
  final int matchCount;
  final bool isAutoLearned;
  final int updatedAt;
  const MerchantCategoryRuleRow({
    required this.id,
    required this.keywordPattern,
    required this.kind,
    required this.categoryId,
    required this.matchCount,
    required this.isAutoLearned,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['keyword_pattern'] = Variable<String>(keywordPattern);
    map['kind'] = Variable<String>(kind);
    map['category_id'] = Variable<String>(categoryId);
    map['match_count'] = Variable<int>(matchCount);
    map['is_auto_learned'] = Variable<bool>(isAutoLearned);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  MerchantCategoryRulesTableCompanion toCompanion(bool nullToAbsent) {
    return MerchantCategoryRulesTableCompanion(
      id: Value(id),
      keywordPattern: Value(keywordPattern),
      kind: Value(kind),
      categoryId: Value(categoryId),
      matchCount: Value(matchCount),
      isAutoLearned: Value(isAutoLearned),
      updatedAt: Value(updatedAt),
    );
  }

  factory MerchantCategoryRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MerchantCategoryRuleRow(
      id: serializer.fromJson<String>(json['id']),
      keywordPattern: serializer.fromJson<String>(json['keywordPattern']),
      kind: serializer.fromJson<String>(json['kind']),
      categoryId: serializer.fromJson<String>(json['categoryId']),
      matchCount: serializer.fromJson<int>(json['matchCount']),
      isAutoLearned: serializer.fromJson<bool>(json['isAutoLearned']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'keywordPattern': serializer.toJson<String>(keywordPattern),
      'kind': serializer.toJson<String>(kind),
      'categoryId': serializer.toJson<String>(categoryId),
      'matchCount': serializer.toJson<int>(matchCount),
      'isAutoLearned': serializer.toJson<bool>(isAutoLearned),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  MerchantCategoryRuleRow copyWith({
    String? id,
    String? keywordPattern,
    String? kind,
    String? categoryId,
    int? matchCount,
    bool? isAutoLearned,
    int? updatedAt,
  }) => MerchantCategoryRuleRow(
    id: id ?? this.id,
    keywordPattern: keywordPattern ?? this.keywordPattern,
    kind: kind ?? this.kind,
    categoryId: categoryId ?? this.categoryId,
    matchCount: matchCount ?? this.matchCount,
    isAutoLearned: isAutoLearned ?? this.isAutoLearned,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MerchantCategoryRuleRow copyWithCompanion(
    MerchantCategoryRulesTableCompanion data,
  ) {
    return MerchantCategoryRuleRow(
      id: data.id.present ? data.id.value : this.id,
      keywordPattern: data.keywordPattern.present
          ? data.keywordPattern.value
          : this.keywordPattern,
      kind: data.kind.present ? data.kind.value : this.kind,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      matchCount: data.matchCount.present
          ? data.matchCount.value
          : this.matchCount,
      isAutoLearned: data.isAutoLearned.present
          ? data.isAutoLearned.value
          : this.isAutoLearned,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MerchantCategoryRuleRow(')
          ..write('id: $id, ')
          ..write('keywordPattern: $keywordPattern, ')
          ..write('kind: $kind, ')
          ..write('categoryId: $categoryId, ')
          ..write('matchCount: $matchCount, ')
          ..write('isAutoLearned: $isAutoLearned, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    keywordPattern,
    kind,
    categoryId,
    matchCount,
    isAutoLearned,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MerchantCategoryRuleRow &&
          other.id == this.id &&
          other.keywordPattern == this.keywordPattern &&
          other.kind == this.kind &&
          other.categoryId == this.categoryId &&
          other.matchCount == this.matchCount &&
          other.isAutoLearned == this.isAutoLearned &&
          other.updatedAt == this.updatedAt);
}

class MerchantCategoryRulesTableCompanion
    extends UpdateCompanion<MerchantCategoryRuleRow> {
  final Value<String> id;
  final Value<String> keywordPattern;
  final Value<String> kind;
  final Value<String> categoryId;
  final Value<int> matchCount;
  final Value<bool> isAutoLearned;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const MerchantCategoryRulesTableCompanion({
    this.id = const Value.absent(),
    this.keywordPattern = const Value.absent(),
    this.kind = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.matchCount = const Value.absent(),
    this.isAutoLearned = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MerchantCategoryRulesTableCompanion.insert({
    required String id,
    required String keywordPattern,
    required String kind,
    required String categoryId,
    this.matchCount = const Value.absent(),
    this.isAutoLearned = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       keywordPattern = Value(keywordPattern),
       kind = Value(kind),
       categoryId = Value(categoryId),
       updatedAt = Value(updatedAt);
  static Insertable<MerchantCategoryRuleRow> custom({
    Expression<String>? id,
    Expression<String>? keywordPattern,
    Expression<String>? kind,
    Expression<String>? categoryId,
    Expression<int>? matchCount,
    Expression<bool>? isAutoLearned,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (keywordPattern != null) 'keyword_pattern': keywordPattern,
      if (kind != null) 'kind': kind,
      if (categoryId != null) 'category_id': categoryId,
      if (matchCount != null) 'match_count': matchCount,
      if (isAutoLearned != null) 'is_auto_learned': isAutoLearned,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MerchantCategoryRulesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? keywordPattern,
    Value<String>? kind,
    Value<String>? categoryId,
    Value<int>? matchCount,
    Value<bool>? isAutoLearned,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return MerchantCategoryRulesTableCompanion(
      id: id ?? this.id,
      keywordPattern: keywordPattern ?? this.keywordPattern,
      kind: kind ?? this.kind,
      categoryId: categoryId ?? this.categoryId,
      matchCount: matchCount ?? this.matchCount,
      isAutoLearned: isAutoLearned ?? this.isAutoLearned,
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
    if (keywordPattern.present) {
      map['keyword_pattern'] = Variable<String>(keywordPattern.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (matchCount.present) {
      map['match_count'] = Variable<int>(matchCount.value);
    }
    if (isAutoLearned.present) {
      map['is_auto_learned'] = Variable<bool>(isAutoLearned.value);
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
    return (StringBuffer('MerchantCategoryRulesTableCompanion(')
          ..write('id: $id, ')
          ..write('keywordPattern: $keywordPattern, ')
          ..write('kind: $kind, ')
          ..write('categoryId: $categoryId, ')
          ..write('matchCount: $matchCount, ')
          ..write('isAutoLearned: $isAutoLearned, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiSummariesTableTable extends AiSummariesTable
    with TableInfo<$AiSummariesTableTable, AiSummaryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiSummariesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodTypeMeta = const VerificationMeta(
    'periodType',
  );
  @override
  late final GeneratedColumn<String> periodType = GeneratedColumn<String>(
    'period_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<int> periodEnd = GeneratedColumn<int>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anonymizedPayloadHashMeta =
      const VerificationMeta('anonymizedPayloadHash');
  @override
  late final GeneratedColumn<String> anonymizedPayloadHash =
      GeneratedColumn<String>(
        'anonymized_payload_hash',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _summaryMarkdownMeta = const VerificationMeta(
    'summaryMarkdown',
  );
  @override
  late final GeneratedColumn<String> summaryMarkdown = GeneratedColumn<String>(
    'summary_markdown',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelNameMeta = const VerificationMeta(
    'modelName',
  );
  @override
  late final GeneratedColumn<String> modelName = GeneratedColumn<String>(
    'model_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenUsageEstimateMeta =
      const VerificationMeta('tokenUsageEstimate');
  @override
  late final GeneratedColumn<int> tokenUsageEstimate = GeneratedColumn<int>(
    'token_usage_estimate',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _generatedAtMeta = const VerificationMeta(
    'generatedAt',
  );
  @override
  late final GeneratedColumn<int> generatedAt = GeneratedColumn<int>(
    'generated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    periodType,
    periodStart,
    periodEnd,
    anonymizedPayloadHash,
    summaryMarkdown,
    modelName,
    tokenUsageEstimate,
    generatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_summaries';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiSummaryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('period_type')) {
      context.handle(
        _periodTypeMeta,
        periodType.isAcceptableOrUnknown(data['period_type']!, _periodTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_periodTypeMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('anonymized_payload_hash')) {
      context.handle(
        _anonymizedPayloadHashMeta,
        anonymizedPayloadHash.isAcceptableOrUnknown(
          data['anonymized_payload_hash']!,
          _anonymizedPayloadHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anonymizedPayloadHashMeta);
    }
    if (data.containsKey('summary_markdown')) {
      context.handle(
        _summaryMarkdownMeta,
        summaryMarkdown.isAcceptableOrUnknown(
          data['summary_markdown']!,
          _summaryMarkdownMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_summaryMarkdownMeta);
    }
    if (data.containsKey('model_name')) {
      context.handle(
        _modelNameMeta,
        modelName.isAcceptableOrUnknown(data['model_name']!, _modelNameMeta),
      );
    } else if (isInserting) {
      context.missing(_modelNameMeta);
    }
    if (data.containsKey('token_usage_estimate')) {
      context.handle(
        _tokenUsageEstimateMeta,
        tokenUsageEstimate.isAcceptableOrUnknown(
          data['token_usage_estimate']!,
          _tokenUsageEstimateMeta,
        ),
      );
    }
    if (data.containsKey('generated_at')) {
      context.handle(
        _generatedAtMeta,
        generatedAt.isAcceptableOrUnknown(
          data['generated_at']!,
          _generatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {periodType, periodStart, periodEnd, anonymizedPayloadHash},
  ];
  @override
  AiSummaryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiSummaryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      periodType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_type'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_end'],
      )!,
      anonymizedPayloadHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anonymized_payload_hash'],
      )!,
      summaryMarkdown: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_markdown'],
      )!,
      modelName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_name'],
      )!,
      tokenUsageEstimate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}token_usage_estimate'],
      )!,
      generatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generated_at'],
      )!,
    );
  }

  @override
  $AiSummariesTableTable createAlias(String alias) {
    return $AiSummariesTableTable(attachedDatabase, alias);
  }
}

class AiSummaryRow extends DataClass implements Insertable<AiSummaryRow> {
  final String id;
  final String periodType;
  final int periodStart;
  final int periodEnd;
  final String anonymizedPayloadHash;
  final String summaryMarkdown;
  final String modelName;
  final int tokenUsageEstimate;
  final int generatedAt;
  const AiSummaryRow({
    required this.id,
    required this.periodType,
    required this.periodStart,
    required this.periodEnd,
    required this.anonymizedPayloadHash,
    required this.summaryMarkdown,
    required this.modelName,
    required this.tokenUsageEstimate,
    required this.generatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['period_type'] = Variable<String>(periodType);
    map['period_start'] = Variable<int>(periodStart);
    map['period_end'] = Variable<int>(periodEnd);
    map['anonymized_payload_hash'] = Variable<String>(anonymizedPayloadHash);
    map['summary_markdown'] = Variable<String>(summaryMarkdown);
    map['model_name'] = Variable<String>(modelName);
    map['token_usage_estimate'] = Variable<int>(tokenUsageEstimate);
    map['generated_at'] = Variable<int>(generatedAt);
    return map;
  }

  AiSummariesTableCompanion toCompanion(bool nullToAbsent) {
    return AiSummariesTableCompanion(
      id: Value(id),
      periodType: Value(periodType),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      anonymizedPayloadHash: Value(anonymizedPayloadHash),
      summaryMarkdown: Value(summaryMarkdown),
      modelName: Value(modelName),
      tokenUsageEstimate: Value(tokenUsageEstimate),
      generatedAt: Value(generatedAt),
    );
  }

  factory AiSummaryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiSummaryRow(
      id: serializer.fromJson<String>(json['id']),
      periodType: serializer.fromJson<String>(json['periodType']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      periodEnd: serializer.fromJson<int>(json['periodEnd']),
      anonymizedPayloadHash: serializer.fromJson<String>(
        json['anonymizedPayloadHash'],
      ),
      summaryMarkdown: serializer.fromJson<String>(json['summaryMarkdown']),
      modelName: serializer.fromJson<String>(json['modelName']),
      tokenUsageEstimate: serializer.fromJson<int>(json['tokenUsageEstimate']),
      generatedAt: serializer.fromJson<int>(json['generatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'periodType': serializer.toJson<String>(periodType),
      'periodStart': serializer.toJson<int>(periodStart),
      'periodEnd': serializer.toJson<int>(periodEnd),
      'anonymizedPayloadHash': serializer.toJson<String>(anonymizedPayloadHash),
      'summaryMarkdown': serializer.toJson<String>(summaryMarkdown),
      'modelName': serializer.toJson<String>(modelName),
      'tokenUsageEstimate': serializer.toJson<int>(tokenUsageEstimate),
      'generatedAt': serializer.toJson<int>(generatedAt),
    };
  }

  AiSummaryRow copyWith({
    String? id,
    String? periodType,
    int? periodStart,
    int? periodEnd,
    String? anonymizedPayloadHash,
    String? summaryMarkdown,
    String? modelName,
    int? tokenUsageEstimate,
    int? generatedAt,
  }) => AiSummaryRow(
    id: id ?? this.id,
    periodType: periodType ?? this.periodType,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    anonymizedPayloadHash: anonymizedPayloadHash ?? this.anonymizedPayloadHash,
    summaryMarkdown: summaryMarkdown ?? this.summaryMarkdown,
    modelName: modelName ?? this.modelName,
    tokenUsageEstimate: tokenUsageEstimate ?? this.tokenUsageEstimate,
    generatedAt: generatedAt ?? this.generatedAt,
  );
  AiSummaryRow copyWithCompanion(AiSummariesTableCompanion data) {
    return AiSummaryRow(
      id: data.id.present ? data.id.value : this.id,
      periodType: data.periodType.present
          ? data.periodType.value
          : this.periodType,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      anonymizedPayloadHash: data.anonymizedPayloadHash.present
          ? data.anonymizedPayloadHash.value
          : this.anonymizedPayloadHash,
      summaryMarkdown: data.summaryMarkdown.present
          ? data.summaryMarkdown.value
          : this.summaryMarkdown,
      modelName: data.modelName.present ? data.modelName.value : this.modelName,
      tokenUsageEstimate: data.tokenUsageEstimate.present
          ? data.tokenUsageEstimate.value
          : this.tokenUsageEstimate,
      generatedAt: data.generatedAt.present
          ? data.generatedAt.value
          : this.generatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiSummaryRow(')
          ..write('id: $id, ')
          ..write('periodType: $periodType, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('anonymizedPayloadHash: $anonymizedPayloadHash, ')
          ..write('summaryMarkdown: $summaryMarkdown, ')
          ..write('modelName: $modelName, ')
          ..write('tokenUsageEstimate: $tokenUsageEstimate, ')
          ..write('generatedAt: $generatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    periodType,
    periodStart,
    periodEnd,
    anonymizedPayloadHash,
    summaryMarkdown,
    modelName,
    tokenUsageEstimate,
    generatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiSummaryRow &&
          other.id == this.id &&
          other.periodType == this.periodType &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.anonymizedPayloadHash == this.anonymizedPayloadHash &&
          other.summaryMarkdown == this.summaryMarkdown &&
          other.modelName == this.modelName &&
          other.tokenUsageEstimate == this.tokenUsageEstimate &&
          other.generatedAt == this.generatedAt);
}

class AiSummariesTableCompanion extends UpdateCompanion<AiSummaryRow> {
  final Value<String> id;
  final Value<String> periodType;
  final Value<int> periodStart;
  final Value<int> periodEnd;
  final Value<String> anonymizedPayloadHash;
  final Value<String> summaryMarkdown;
  final Value<String> modelName;
  final Value<int> tokenUsageEstimate;
  final Value<int> generatedAt;
  final Value<int> rowid;
  const AiSummariesTableCompanion({
    this.id = const Value.absent(),
    this.periodType = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.anonymizedPayloadHash = const Value.absent(),
    this.summaryMarkdown = const Value.absent(),
    this.modelName = const Value.absent(),
    this.tokenUsageEstimate = const Value.absent(),
    this.generatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiSummariesTableCompanion.insert({
    required String id,
    required String periodType,
    required int periodStart,
    required int periodEnd,
    required String anonymizedPayloadHash,
    required String summaryMarkdown,
    required String modelName,
    this.tokenUsageEstimate = const Value.absent(),
    required int generatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       periodType = Value(periodType),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       anonymizedPayloadHash = Value(anonymizedPayloadHash),
       summaryMarkdown = Value(summaryMarkdown),
       modelName = Value(modelName),
       generatedAt = Value(generatedAt);
  static Insertable<AiSummaryRow> custom({
    Expression<String>? id,
    Expression<String>? periodType,
    Expression<int>? periodStart,
    Expression<int>? periodEnd,
    Expression<String>? anonymizedPayloadHash,
    Expression<String>? summaryMarkdown,
    Expression<String>? modelName,
    Expression<int>? tokenUsageEstimate,
    Expression<int>? generatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (periodType != null) 'period_type': periodType,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (anonymizedPayloadHash != null)
        'anonymized_payload_hash': anonymizedPayloadHash,
      if (summaryMarkdown != null) 'summary_markdown': summaryMarkdown,
      if (modelName != null) 'model_name': modelName,
      if (tokenUsageEstimate != null)
        'token_usage_estimate': tokenUsageEstimate,
      if (generatedAt != null) 'generated_at': generatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiSummariesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? periodType,
    Value<int>? periodStart,
    Value<int>? periodEnd,
    Value<String>? anonymizedPayloadHash,
    Value<String>? summaryMarkdown,
    Value<String>? modelName,
    Value<int>? tokenUsageEstimate,
    Value<int>? generatedAt,
    Value<int>? rowid,
  }) {
    return AiSummariesTableCompanion(
      id: id ?? this.id,
      periodType: periodType ?? this.periodType,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      anonymizedPayloadHash:
          anonymizedPayloadHash ?? this.anonymizedPayloadHash,
      summaryMarkdown: summaryMarkdown ?? this.summaryMarkdown,
      modelName: modelName ?? this.modelName,
      tokenUsageEstimate: tokenUsageEstimate ?? this.tokenUsageEstimate,
      generatedAt: generatedAt ?? this.generatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (periodType.present) {
      map['period_type'] = Variable<String>(periodType.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<int>(periodEnd.value);
    }
    if (anonymizedPayloadHash.present) {
      map['anonymized_payload_hash'] = Variable<String>(
        anonymizedPayloadHash.value,
      );
    }
    if (summaryMarkdown.present) {
      map['summary_markdown'] = Variable<String>(summaryMarkdown.value);
    }
    if (modelName.present) {
      map['model_name'] = Variable<String>(modelName.value);
    }
    if (tokenUsageEstimate.present) {
      map['token_usage_estimate'] = Variable<int>(tokenUsageEstimate.value);
    }
    if (generatedAt.present) {
      map['generated_at'] = Variable<int>(generatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiSummariesTableCompanion(')
          ..write('id: $id, ')
          ..write('periodType: $periodType, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('anonymizedPayloadHash: $anonymizedPayloadHash, ')
          ..write('summaryMarkdown: $summaryMarkdown, ')
          ..write('modelName: $modelName, ')
          ..write('tokenUsageEstimate: $tokenUsageEstimate, ')
          ..write('generatedAt: $generatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CsvExportLogsTableTable extends CsvExportLogsTable
    with TableInfo<$CsvExportLogsTableTable, CsvExportLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CsvExportLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exportScopeMeta = const VerificationMeta(
    'exportScope',
  );
  @override
  late final GeneratedColumn<String> exportScope = GeneratedColumn<String>(
    'export_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deliveryMethodMeta = const VerificationMeta(
    'deliveryMethod',
  );
  @override
  late final GeneratedColumn<String> deliveryMethod = GeneratedColumn<String>(
    'delivery_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetYearMeta = const VerificationMeta(
    'targetYear',
  );
  @override
  late final GeneratedColumn<int> targetYear = GeneratedColumn<int>(
    'target_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<int> periodStart = GeneratedColumn<int>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<int> periodEnd = GeneratedColumn<int>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowCountMeta = const VerificationMeta(
    'rowCount',
  );
  @override
  late final GeneratedColumn<int> rowCount = GeneratedColumn<int>(
    'row_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileUriMeta = const VerificationMeta(
    'fileUri',
  );
  @override
  late final GeneratedColumn<String> fileUri = GeneratedColumn<String>(
    'file_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exportedAtMeta = const VerificationMeta(
    'exportedAt',
  );
  @override
  late final GeneratedColumn<int> exportedAt = GeneratedColumn<int>(
    'exported_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exportScope,
    deliveryMethod,
    targetYear,
    periodStart,
    periodEnd,
    rowCount,
    fileName,
    fileUri,
    exportedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'csv_export_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<CsvExportLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('export_scope')) {
      context.handle(
        _exportScopeMeta,
        exportScope.isAcceptableOrUnknown(
          data['export_scope']!,
          _exportScopeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exportScopeMeta);
    }
    if (data.containsKey('delivery_method')) {
      context.handle(
        _deliveryMethodMeta,
        deliveryMethod.isAcceptableOrUnknown(
          data['delivery_method']!,
          _deliveryMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deliveryMethodMeta);
    }
    if (data.containsKey('target_year')) {
      context.handle(
        _targetYearMeta,
        targetYear.isAcceptableOrUnknown(data['target_year']!, _targetYearMeta),
      );
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('row_count')) {
      context.handle(
        _rowCountMeta,
        rowCount.isAcceptableOrUnknown(data['row_count']!, _rowCountMeta),
      );
    } else if (isInserting) {
      context.missing(_rowCountMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_uri')) {
      context.handle(
        _fileUriMeta,
        fileUri.isAcceptableOrUnknown(data['file_uri']!, _fileUriMeta),
      );
    }
    if (data.containsKey('exported_at')) {
      context.handle(
        _exportedAtMeta,
        exportedAt.isAcceptableOrUnknown(data['exported_at']!, _exportedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_exportedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CsvExportLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CsvExportLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      exportScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}export_scope'],
      )!,
      deliveryMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}delivery_method'],
      )!,
      targetYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_year'],
      ),
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_end'],
      )!,
      rowCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_count'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      fileUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_uri'],
      ),
      exportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exported_at'],
      )!,
    );
  }

  @override
  $CsvExportLogsTableTable createAlias(String alias) {
    return $CsvExportLogsTableTable(attachedDatabase, alias);
  }
}

class CsvExportLogRow extends DataClass implements Insertable<CsvExportLogRow> {
  final String id;
  final String exportScope;
  final String deliveryMethod;
  final int? targetYear;
  final int periodStart;
  final int periodEnd;
  final int rowCount;
  final String fileName;
  final String? fileUri;
  final int exportedAt;
  const CsvExportLogRow({
    required this.id,
    required this.exportScope,
    required this.deliveryMethod,
    this.targetYear,
    required this.periodStart,
    required this.periodEnd,
    required this.rowCount,
    required this.fileName,
    this.fileUri,
    required this.exportedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['export_scope'] = Variable<String>(exportScope);
    map['delivery_method'] = Variable<String>(deliveryMethod);
    if (!nullToAbsent || targetYear != null) {
      map['target_year'] = Variable<int>(targetYear);
    }
    map['period_start'] = Variable<int>(periodStart);
    map['period_end'] = Variable<int>(periodEnd);
    map['row_count'] = Variable<int>(rowCount);
    map['file_name'] = Variable<String>(fileName);
    if (!nullToAbsent || fileUri != null) {
      map['file_uri'] = Variable<String>(fileUri);
    }
    map['exported_at'] = Variable<int>(exportedAt);
    return map;
  }

  CsvExportLogsTableCompanion toCompanion(bool nullToAbsent) {
    return CsvExportLogsTableCompanion(
      id: Value(id),
      exportScope: Value(exportScope),
      deliveryMethod: Value(deliveryMethod),
      targetYear: targetYear == null && nullToAbsent
          ? const Value.absent()
          : Value(targetYear),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      rowCount: Value(rowCount),
      fileName: Value(fileName),
      fileUri: fileUri == null && nullToAbsent
          ? const Value.absent()
          : Value(fileUri),
      exportedAt: Value(exportedAt),
    );
  }

  factory CsvExportLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CsvExportLogRow(
      id: serializer.fromJson<String>(json['id']),
      exportScope: serializer.fromJson<String>(json['exportScope']),
      deliveryMethod: serializer.fromJson<String>(json['deliveryMethod']),
      targetYear: serializer.fromJson<int?>(json['targetYear']),
      periodStart: serializer.fromJson<int>(json['periodStart']),
      periodEnd: serializer.fromJson<int>(json['periodEnd']),
      rowCount: serializer.fromJson<int>(json['rowCount']),
      fileName: serializer.fromJson<String>(json['fileName']),
      fileUri: serializer.fromJson<String?>(json['fileUri']),
      exportedAt: serializer.fromJson<int>(json['exportedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'exportScope': serializer.toJson<String>(exportScope),
      'deliveryMethod': serializer.toJson<String>(deliveryMethod),
      'targetYear': serializer.toJson<int?>(targetYear),
      'periodStart': serializer.toJson<int>(periodStart),
      'periodEnd': serializer.toJson<int>(periodEnd),
      'rowCount': serializer.toJson<int>(rowCount),
      'fileName': serializer.toJson<String>(fileName),
      'fileUri': serializer.toJson<String?>(fileUri),
      'exportedAt': serializer.toJson<int>(exportedAt),
    };
  }

  CsvExportLogRow copyWith({
    String? id,
    String? exportScope,
    String? deliveryMethod,
    Value<int?> targetYear = const Value.absent(),
    int? periodStart,
    int? periodEnd,
    int? rowCount,
    String? fileName,
    Value<String?> fileUri = const Value.absent(),
    int? exportedAt,
  }) => CsvExportLogRow(
    id: id ?? this.id,
    exportScope: exportScope ?? this.exportScope,
    deliveryMethod: deliveryMethod ?? this.deliveryMethod,
    targetYear: targetYear.present ? targetYear.value : this.targetYear,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    rowCount: rowCount ?? this.rowCount,
    fileName: fileName ?? this.fileName,
    fileUri: fileUri.present ? fileUri.value : this.fileUri,
    exportedAt: exportedAt ?? this.exportedAt,
  );
  CsvExportLogRow copyWithCompanion(CsvExportLogsTableCompanion data) {
    return CsvExportLogRow(
      id: data.id.present ? data.id.value : this.id,
      exportScope: data.exportScope.present
          ? data.exportScope.value
          : this.exportScope,
      deliveryMethod: data.deliveryMethod.present
          ? data.deliveryMethod.value
          : this.deliveryMethod,
      targetYear: data.targetYear.present
          ? data.targetYear.value
          : this.targetYear,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      rowCount: data.rowCount.present ? data.rowCount.value : this.rowCount,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      fileUri: data.fileUri.present ? data.fileUri.value : this.fileUri,
      exportedAt: data.exportedAt.present
          ? data.exportedAt.value
          : this.exportedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CsvExportLogRow(')
          ..write('id: $id, ')
          ..write('exportScope: $exportScope, ')
          ..write('deliveryMethod: $deliveryMethod, ')
          ..write('targetYear: $targetYear, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('rowCount: $rowCount, ')
          ..write('fileName: $fileName, ')
          ..write('fileUri: $fileUri, ')
          ..write('exportedAt: $exportedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    exportScope,
    deliveryMethod,
    targetYear,
    periodStart,
    periodEnd,
    rowCount,
    fileName,
    fileUri,
    exportedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CsvExportLogRow &&
          other.id == this.id &&
          other.exportScope == this.exportScope &&
          other.deliveryMethod == this.deliveryMethod &&
          other.targetYear == this.targetYear &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.rowCount == this.rowCount &&
          other.fileName == this.fileName &&
          other.fileUri == this.fileUri &&
          other.exportedAt == this.exportedAt);
}

class CsvExportLogsTableCompanion extends UpdateCompanion<CsvExportLogRow> {
  final Value<String> id;
  final Value<String> exportScope;
  final Value<String> deliveryMethod;
  final Value<int?> targetYear;
  final Value<int> periodStart;
  final Value<int> periodEnd;
  final Value<int> rowCount;
  final Value<String> fileName;
  final Value<String?> fileUri;
  final Value<int> exportedAt;
  final Value<int> rowid;
  const CsvExportLogsTableCompanion({
    this.id = const Value.absent(),
    this.exportScope = const Value.absent(),
    this.deliveryMethod = const Value.absent(),
    this.targetYear = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.rowCount = const Value.absent(),
    this.fileName = const Value.absent(),
    this.fileUri = const Value.absent(),
    this.exportedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CsvExportLogsTableCompanion.insert({
    required String id,
    required String exportScope,
    required String deliveryMethod,
    this.targetYear = const Value.absent(),
    required int periodStart,
    required int periodEnd,
    required int rowCount,
    required String fileName,
    this.fileUri = const Value.absent(),
    required int exportedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       exportScope = Value(exportScope),
       deliveryMethod = Value(deliveryMethod),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       rowCount = Value(rowCount),
       fileName = Value(fileName),
       exportedAt = Value(exportedAt);
  static Insertable<CsvExportLogRow> custom({
    Expression<String>? id,
    Expression<String>? exportScope,
    Expression<String>? deliveryMethod,
    Expression<int>? targetYear,
    Expression<int>? periodStart,
    Expression<int>? periodEnd,
    Expression<int>? rowCount,
    Expression<String>? fileName,
    Expression<String>? fileUri,
    Expression<int>? exportedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exportScope != null) 'export_scope': exportScope,
      if (deliveryMethod != null) 'delivery_method': deliveryMethod,
      if (targetYear != null) 'target_year': targetYear,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (rowCount != null) 'row_count': rowCount,
      if (fileName != null) 'file_name': fileName,
      if (fileUri != null) 'file_uri': fileUri,
      if (exportedAt != null) 'exported_at': exportedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CsvExportLogsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? exportScope,
    Value<String>? deliveryMethod,
    Value<int?>? targetYear,
    Value<int>? periodStart,
    Value<int>? periodEnd,
    Value<int>? rowCount,
    Value<String>? fileName,
    Value<String?>? fileUri,
    Value<int>? exportedAt,
    Value<int>? rowid,
  }) {
    return CsvExportLogsTableCompanion(
      id: id ?? this.id,
      exportScope: exportScope ?? this.exportScope,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      targetYear: targetYear ?? this.targetYear,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      rowCount: rowCount ?? this.rowCount,
      fileName: fileName ?? this.fileName,
      fileUri: fileUri ?? this.fileUri,
      exportedAt: exportedAt ?? this.exportedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (exportScope.present) {
      map['export_scope'] = Variable<String>(exportScope.value);
    }
    if (deliveryMethod.present) {
      map['delivery_method'] = Variable<String>(deliveryMethod.value);
    }
    if (targetYear.present) {
      map['target_year'] = Variable<int>(targetYear.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<int>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<int>(periodEnd.value);
    }
    if (rowCount.present) {
      map['row_count'] = Variable<int>(rowCount.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (fileUri.present) {
      map['file_uri'] = Variable<String>(fileUri.value);
    }
    if (exportedAt.present) {
      map['exported_at'] = Variable<int>(exportedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CsvExportLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('exportScope: $exportScope, ')
          ..write('deliveryMethod: $deliveryMethod, ')
          ..write('targetYear: $targetYear, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('rowCount: $rowCount, ')
          ..write('fileName: $fileName, ')
          ..write('fileUri: $fileUri, ')
          ..write('exportedAt: $exportedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$NoeDatabase extends GeneratedDatabase {
  _$NoeDatabase(QueryExecutor e) : super(e);
  $NoeDatabaseManager get managers => $NoeDatabaseManager(this);
  late final $AccountGroupsTableTable accountGroupsTable =
      $AccountGroupsTableTable(this);
  late final $AccountsTableTable accountsTable = $AccountsTableTable(this);
  late final $NotificationSourcesTableTable notificationSourcesTable =
      $NotificationSourcesTableTable(this);
  late final $CategoriesTableTable categoriesTable = $CategoriesTableTable(
    this,
  );
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $TransactionsTableTable transactionsTable =
      $TransactionsTableTable(this);
  late final $ParserRulesTableTable parserRulesTable = $ParserRulesTableTable(
    this,
  );
  late final $MerchantCategoryRulesTableTable merchantCategoryRulesTable =
      $MerchantCategoryRulesTableTable(this);
  late final $AiSummariesTableTable aiSummariesTable = $AiSummariesTableTable(
    this,
  );
  late final $CsvExportLogsTableTable csvExportLogsTable =
      $CsvExportLogsTableTable(this);
  late final Index idxAccountsGroup = Index(
    'idx_accounts_group',
    'CREATE INDEX idx_accounts_group ON accounts (account_group_id, is_archived)',
  );
  late final Index idxTxStatusOccurred = Index(
    'idx_tx_status_occurred',
    'CREATE INDEX idx_tx_status_occurred ON transactions (status, occurred_at)',
  );
  late final Index idxTxTypeStatusOccurred = Index(
    'idx_tx_type_status_occurred',
    'CREATE INDEX idx_tx_type_status_occurred ON transactions (type, status, occurred_at)',
  );
  late final Index idxTxAccountOccurred = Index(
    'idx_tx_account_occurred',
    'CREATE INDEX idx_tx_account_occurred ON transactions (account_id, occurred_at)',
  );
  late final Index idxTxPairingWindow = Index(
    'idx_tx_pairing_window',
    'CREATE INDEX idx_tx_pairing_window ON transactions (amount, occurred_at, account_id)',
  );
  late final Index idxTxUpdatedAt = Index(
    'idx_tx_updated_at',
    'CREATE INDEX idx_tx_updated_at ON transactions (updated_at)',
  );
  late final Index idxParserRulesEval = Index(
    'idx_parser_rules_eval',
    'CREATE INDEX idx_parser_rules_eval ON parser_rules (source_id, is_active, priority)',
  );
  late final Index idxAiSummariesLookup = Index(
    'idx_ai_summaries_lookup',
    'CREATE INDEX idx_ai_summaries_lookup ON ai_summaries (period_type, period_start, period_end, generated_at)',
  );
  late final Index idxCsvLogsYear = Index(
    'idx_csv_logs_year',
    'CREATE INDEX idx_csv_logs_year ON csv_export_logs (export_scope, target_year, exported_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accountGroupsTable,
    accountsTable,
    notificationSourcesTable,
    categoriesTable,
    appSettingsTable,
    transactionsTable,
    parserRulesTable,
    merchantCategoryRulesTable,
    aiSummariesTable,
    csvExportLogsTable,
    idxAccountsGroup,
    idxTxStatusOccurred,
    idxTxTypeStatusOccurred,
    idxTxAccountOccurred,
    idxTxPairingWindow,
    idxTxUpdatedAt,
    idxParserRulesEval,
    idxAiSummariesLookup,
    idxCsvLogsYear,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'notification_sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parser_rules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'accounts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parser_rules', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$AccountGroupsTableTableCreateCompanionBuilder =
    AccountGroupsTableCompanion Function({
      required String id,
      required String name,
      required String groupType,
      Value<String> iconKey,
      required String colorHex,
      Value<bool> isArchived,
      Value<int> sortOrder,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AccountGroupsTableTableUpdateCompanionBuilder =
    AccountGroupsTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> groupType,
      Value<String> iconKey,
      Value<String> colorHex,
      Value<bool> isArchived,
      Value<int> sortOrder,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$AccountGroupsTableTableReferences
    extends
        BaseReferences<
          _$NoeDatabase,
          $AccountGroupsTableTable,
          AccountGroupRow
        > {
  $$AccountGroupsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$AccountsTableTable, List<AccountRow>>
  _accountsTableRefsTable(_$NoeDatabase db) => MultiTypedResultKey.fromTable(
    db.accountsTable,
    aliasName: 'account_groups__id__accounts__account_group_id',
  );

  $$AccountsTableTableProcessedTableManager get accountsTableRefs {
    final manager = $$AccountsTableTableTableManager(
      $_db,
      $_db.accountsTable,
    ).filter((f) => f.accountGroupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_accountsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $NotificationSourcesTableTable,
    List<NotificationSourceRow>
  >
  _notificationSourcesTableRefsTable(_$NoeDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationSourcesTable,
        aliasName: 'account_groups__id__notification_sources__account_group_id',
      );

  $$NotificationSourcesTableTableProcessedTableManager
  get notificationSourcesTableRefs {
    final manager = $$NotificationSourcesTableTableTableManager(
      $_db,
      $_db.notificationSourcesTable,
    ).filter((f) => f.accountGroupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationSourcesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountGroupsTableTableFilterComposer
    extends Composer<_$NoeDatabase, $AccountGroupsTableTable> {
  $$AccountGroupsTableTableFilterComposer({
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

  ColumnFilters<String> get groupType => $composableBuilder(
    column: $table.groupType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> accountsTableRefs(
    Expression<bool> Function($$AccountsTableTableFilterComposer f) f,
  ) {
    final $$AccountsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.accountGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notificationSourcesTableRefs(
    Expression<bool> Function($$NotificationSourcesTableTableFilterComposer f)
    f,
  ) {
    final $$NotificationSourcesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationSourcesTable,
          getReferencedColumn: (t) => t.accountGroupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationSourcesTableTableFilterComposer(
                $db: $db,
                $table: $db.notificationSourcesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AccountGroupsTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $AccountGroupsTableTable> {
  $$AccountGroupsTableTableOrderingComposer({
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

  ColumnOrderings<String> get groupType => $composableBuilder(
    column: $table.groupType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountGroupsTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $AccountGroupsTableTable> {
  $$AccountGroupsTableTableAnnotationComposer({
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

  GeneratedColumn<String> get groupType =>
      $composableBuilder(column: $table.groupType, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> accountsTableRefs<T extends Object>(
    Expression<T> Function($$AccountsTableTableAnnotationComposer a) f,
  ) {
    final $$AccountsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.accountGroupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notificationSourcesTableRefs<T extends Object>(
    Expression<T> Function($$NotificationSourcesTableTableAnnotationComposer a)
    f,
  ) {
    final $$NotificationSourcesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationSourcesTable,
          getReferencedColumn: (t) => t.accountGroupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationSourcesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationSourcesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AccountGroupsTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $AccountGroupsTableTable,
          AccountGroupRow,
          $$AccountGroupsTableTableFilterComposer,
          $$AccountGroupsTableTableOrderingComposer,
          $$AccountGroupsTableTableAnnotationComposer,
          $$AccountGroupsTableTableCreateCompanionBuilder,
          $$AccountGroupsTableTableUpdateCompanionBuilder,
          (AccountGroupRow, $$AccountGroupsTableTableReferences),
          AccountGroupRow,
          PrefetchHooks Function({
            bool accountsTableRefs,
            bool notificationSourcesTableRefs,
          })
        > {
  $$AccountGroupsTableTableTableManager(
    _$NoeDatabase db,
    $AccountGroupsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountGroupsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountGroupsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountGroupsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> groupType = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountGroupsTableCompanion(
                id: id,
                name: name,
                groupType: groupType,
                iconKey: iconKey,
                colorHex: colorHex,
                isArchived: isArchived,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String groupType,
                Value<String> iconKey = const Value.absent(),
                required String colorHex,
                Value<bool> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountGroupsTableCompanion.insert(
                id: id,
                name: name,
                groupType: groupType,
                iconKey: iconKey,
                colorHex: colorHex,
                isArchived: isArchived,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountGroupsTableTable, AccountGroupRow>(table),
                  $$AccountGroupsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountsTableRefs = false,
                notificationSourcesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (accountsTableRefs) db.accountsTable,
                    if (notificationSourcesTableRefs)
                      db.notificationSourcesTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (accountsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountGroupRow,
                          $AccountGroupsTableTable,
                          AccountRow,
                          $AccountsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountGroupsTableTableReferences
                              ._accountsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountGroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).accountsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_group_id',
                          typedResults: items,
                        ),
                      if (notificationSourcesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountGroupRow,
                          $AccountGroupsTableTable,
                          NotificationSourceRow,
                          $NotificationSourcesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountGroupsTableTableReferences
                              ._notificationSourcesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountGroupsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationSourcesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_group_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountGroupsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $AccountGroupsTableTable,
      AccountGroupRow,
      $$AccountGroupsTableTableFilterComposer,
      $$AccountGroupsTableTableOrderingComposer,
      $$AccountGroupsTableTableAnnotationComposer,
      $$AccountGroupsTableTableCreateCompanionBuilder,
      $$AccountGroupsTableTableUpdateCompanionBuilder,
      (AccountGroupRow, $$AccountGroupsTableTableReferences),
      AccountGroupRow,
      PrefetchHooks Function({
        bool accountsTableRefs,
        bool notificationSourcesTableRefs,
      })
    >;
typedef $$AccountsTableTableCreateCompanionBuilder =
    AccountsTableCompanion Function({
      required String id,
      required String accountGroupId,
      required String name,
      Value<String> subAccountAliases,
      Value<String> ownerAliases,
      Value<bool> isDefaultInGroup,
      Value<bool> isArchived,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AccountsTableTableUpdateCompanionBuilder =
    AccountsTableCompanion Function({
      Value<String> id,
      Value<String> accountGroupId,
      Value<String> name,
      Value<String> subAccountAliases,
      Value<String> ownerAliases,
      Value<bool> isDefaultInGroup,
      Value<bool> isArchived,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$AccountsTableTableReferences
    extends BaseReferences<_$NoeDatabase, $AccountsTableTable, AccountRow> {
  $$AccountsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountGroupsTableTable _accountGroupIdTable(_$NoeDatabase db) => db
      .accountGroupsTable
      .createAlias('accounts__account_group_id__account_groups__id');

  $$AccountGroupsTableTableProcessedTableManager get accountGroupId {
    final $_column = $_itemColumn<String>('account_group_id')!;

    final manager = $$AccountGroupsTableTableTableManager(
      $_db,
      $_db.accountGroupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountGroupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $NotificationSourcesTableTable,
    List<NotificationSourceRow>
  >
  _notificationSourcesTableRefsTable(_$NoeDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationSourcesTable,
        aliasName: 'accounts__id__notification_sources__default_account_id',
      );

  $$NotificationSourcesTableTableProcessedTableManager
  get notificationSourcesTableRefs {
    final manager =
        $$NotificationSourcesTableTableTableManager(
          $_db,
          $_db.notificationSourcesTable,
        ).filter(
          (f) => f.defaultAccountId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _notificationSourcesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ParserRulesTableTable, List<ParserRuleRow>>
  _parserRulesTableRefsTable(_$NoeDatabase db) => MultiTypedResultKey.fromTable(
    db.parserRulesTable,
    aliasName: 'accounts__id__parser_rules__target_account_id',
  );

  $$ParserRulesTableTableProcessedTableManager get parserRulesTableRefs {
    final manager =
        $$ParserRulesTableTableTableManager($_db, $_db.parserRulesTable).filter(
          (f) => f.targetAccountId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _parserRulesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableTableFilterComposer
    extends Composer<_$NoeDatabase, $AccountsTableTable> {
  $$AccountsTableTableFilterComposer({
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

  ColumnFilters<String> get subAccountAliases => $composableBuilder(
    column: $table.subAccountAliases,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerAliases => $composableBuilder(
    column: $table.ownerAliases,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefaultInGroup => $composableBuilder(
    column: $table.isDefaultInGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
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

  $$AccountGroupsTableTableFilterComposer get accountGroupId {
    final $$AccountGroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountGroupId,
      referencedTable: $db.accountGroupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountGroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountGroupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> notificationSourcesTableRefs(
    Expression<bool> Function($$NotificationSourcesTableTableFilterComposer f)
    f,
  ) {
    final $$NotificationSourcesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationSourcesTable,
          getReferencedColumn: (t) => t.defaultAccountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationSourcesTableTableFilterComposer(
                $db: $db,
                $table: $db.notificationSourcesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> parserRulesTableRefs(
    Expression<bool> Function($$ParserRulesTableTableFilterComposer f) f,
  ) {
    final $$ParserRulesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parserRulesTable,
      getReferencedColumn: (t) => t.targetAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParserRulesTableTableFilterComposer(
            $db: $db,
            $table: $db.parserRulesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $AccountsTableTable> {
  $$AccountsTableTableOrderingComposer({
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

  ColumnOrderings<String> get subAccountAliases => $composableBuilder(
    column: $table.subAccountAliases,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerAliases => $composableBuilder(
    column: $table.ownerAliases,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefaultInGroup => $composableBuilder(
    column: $table.isDefaultInGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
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

  $$AccountGroupsTableTableOrderingComposer get accountGroupId {
    final $$AccountGroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountGroupId,
      referencedTable: $db.accountGroupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountGroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountGroupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountsTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $AccountsTableTable> {
  $$AccountsTableTableAnnotationComposer({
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

  GeneratedColumn<String> get subAccountAliases => $composableBuilder(
    column: $table.subAccountAliases,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ownerAliases => $composableBuilder(
    column: $table.ownerAliases,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefaultInGroup => $composableBuilder(
    column: $table.isDefaultInGroup,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AccountGroupsTableTableAnnotationComposer get accountGroupId {
    final $$AccountGroupsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.accountGroupId,
          referencedTable: $db.accountGroupsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountGroupsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.accountGroupsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> notificationSourcesTableRefs<T extends Object>(
    Expression<T> Function($$NotificationSourcesTableTableAnnotationComposer a)
    f,
  ) {
    final $$NotificationSourcesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationSourcesTable,
          getReferencedColumn: (t) => t.defaultAccountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationSourcesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationSourcesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> parserRulesTableRefs<T extends Object>(
    Expression<T> Function($$ParserRulesTableTableAnnotationComposer a) f,
  ) {
    final $$ParserRulesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parserRulesTable,
      getReferencedColumn: (t) => t.targetAccountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParserRulesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.parserRulesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $AccountsTableTable,
          AccountRow,
          $$AccountsTableTableFilterComposer,
          $$AccountsTableTableOrderingComposer,
          $$AccountsTableTableAnnotationComposer,
          $$AccountsTableTableCreateCompanionBuilder,
          $$AccountsTableTableUpdateCompanionBuilder,
          (AccountRow, $$AccountsTableTableReferences),
          AccountRow,
          PrefetchHooks Function({
            bool accountGroupId,
            bool notificationSourcesTableRefs,
            bool parserRulesTableRefs,
          })
        > {
  $$AccountsTableTableTableManager(_$NoeDatabase db, $AccountsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountGroupId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> subAccountAliases = const Value.absent(),
                Value<String> ownerAliases = const Value.absent(),
                Value<bool> isDefaultInGroup = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsTableCompanion(
                id: id,
                accountGroupId: accountGroupId,
                name: name,
                subAccountAliases: subAccountAliases,
                ownerAliases: ownerAliases,
                isDefaultInGroup: isDefaultInGroup,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountGroupId,
                required String name,
                Value<String> subAccountAliases = const Value.absent(),
                Value<String> ownerAliases = const Value.absent(),
                Value<bool> isDefaultInGroup = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AccountsTableCompanion.insert(
                id: id,
                accountGroupId: accountGroupId,
                name: name,
                subAccountAliases: subAccountAliases,
                ownerAliases: ownerAliases,
                isDefaultInGroup: isDefaultInGroup,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTableTable, AccountRow>(table),
                  $$AccountsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountGroupId = false,
                notificationSourcesTableRefs = false,
                parserRulesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (notificationSourcesTableRefs)
                      db.notificationSourcesTable,
                    if (parserRulesTableRefs) db.parserRulesTable,
                  ],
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
                        if (accountGroupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountGroupId,
                            referencedTable: $$AccountsTableTableReferences
                                ._accountGroupIdTable(db),
                            referencedColumn: $$AccountsTableTableReferences
                                ._accountGroupIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (notificationSourcesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTableTable,
                          NotificationSourceRow,
                          $NotificationSourcesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableTableReferences
                              ._notificationSourcesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationSourcesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'default_account_id',
                          typedResults: items,
                        ),
                      if (parserRulesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          AccountRow,
                          $AccountsTableTable,
                          ParserRuleRow,
                          $ParserRulesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableTableReferences
                              ._parserRulesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).parserRulesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'target_account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $AccountsTableTable,
      AccountRow,
      $$AccountsTableTableFilterComposer,
      $$AccountsTableTableOrderingComposer,
      $$AccountsTableTableAnnotationComposer,
      $$AccountsTableTableCreateCompanionBuilder,
      $$AccountsTableTableUpdateCompanionBuilder,
      (AccountRow, $$AccountsTableTableReferences),
      AccountRow,
      PrefetchHooks Function({
        bool accountGroupId,
        bool notificationSourcesTableRefs,
        bool parserRulesTableRefs,
      })
    >;
typedef $$NotificationSourcesTableTableCreateCompanionBuilder =
    NotificationSourcesTableCompanion Function({
      required String id,
      required String packageName,
      required String appLabel,
      required String accountGroupId,
      required String defaultAccountId,
      Value<bool> isEnabled,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$NotificationSourcesTableTableUpdateCompanionBuilder =
    NotificationSourcesTableCompanion Function({
      Value<String> id,
      Value<String> packageName,
      Value<String> appLabel,
      Value<String> accountGroupId,
      Value<String> defaultAccountId,
      Value<bool> isEnabled,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$NotificationSourcesTableTableReferences
    extends
        BaseReferences<
          _$NoeDatabase,
          $NotificationSourcesTableTable,
          NotificationSourceRow
        > {
  $$NotificationSourcesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountGroupsTableTable _accountGroupIdTable(_$NoeDatabase db) =>
      db.accountGroupsTable.createAlias(
        'notification_sources__account_group_id__account_groups__id',
      );

  $$AccountGroupsTableTableProcessedTableManager get accountGroupId {
    final $_column = $_itemColumn<String>('account_group_id')!;

    final manager = $$AccountGroupsTableTableTableManager(
      $_db,
      $_db.accountGroupsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountGroupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTableTable _defaultAccountIdTable(_$NoeDatabase db) => db
      .accountsTable
      .createAlias('notification_sources__default_account_id__accounts__id');

  $$AccountsTableTableProcessedTableManager get defaultAccountId {
    final $_column = $_itemColumn<String>('default_account_id')!;

    final manager = $$AccountsTableTableTableManager(
      $_db,
      $_db.accountsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_defaultAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ParserRulesTableTable, List<ParserRuleRow>>
  _parserRulesTableRefsTable(_$NoeDatabase db) => MultiTypedResultKey.fromTable(
    db.parserRulesTable,
    aliasName: 'notification_sources__id__parser_rules__source_id',
  );

  $$ParserRulesTableTableProcessedTableManager get parserRulesTableRefs {
    final manager = $$ParserRulesTableTableTableManager(
      $_db,
      $_db.parserRulesTable,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _parserRulesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NotificationSourcesTableTableFilterComposer
    extends Composer<_$NoeDatabase, $NotificationSourcesTableTable> {
  $$NotificationSourcesTableTableFilterComposer({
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

  ColumnFilters<String> get appLabel => $composableBuilder(
    column: $table.appLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountGroupsTableTableFilterComposer get accountGroupId {
    final $$AccountGroupsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountGroupId,
      referencedTable: $db.accountGroupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountGroupsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountGroupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableTableFilterComposer get defaultAccountId {
    final $$AccountsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.defaultAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> parserRulesTableRefs(
    Expression<bool> Function($$ParserRulesTableTableFilterComposer f) f,
  ) {
    final $$ParserRulesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parserRulesTable,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParserRulesTableTableFilterComposer(
            $db: $db,
            $table: $db.parserRulesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotificationSourcesTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $NotificationSourcesTableTable> {
  $$NotificationSourcesTableTableOrderingComposer({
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

  ColumnOrderings<String> get appLabel => $composableBuilder(
    column: $table.appLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountGroupsTableTableOrderingComposer get accountGroupId {
    final $$AccountGroupsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountGroupId,
      referencedTable: $db.accountGroupsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountGroupsTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountGroupsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableTableOrderingComposer get defaultAccountId {
    final $$AccountsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.defaultAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationSourcesTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $NotificationSourcesTableTable> {
  $$NotificationSourcesTableTableAnnotationComposer({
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

  GeneratedColumn<String> get appLabel =>
      $composableBuilder(column: $table.appLabel, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AccountGroupsTableTableAnnotationComposer get accountGroupId {
    final $$AccountGroupsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.accountGroupId,
          referencedTable: $db.accountGroupsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountGroupsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.accountGroupsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$AccountsTableTableAnnotationComposer get defaultAccountId {
    final $$AccountsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.defaultAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> parserRulesTableRefs<T extends Object>(
    Expression<T> Function($$ParserRulesTableTableAnnotationComposer a) f,
  ) {
    final $$ParserRulesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.parserRulesTable,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParserRulesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.parserRulesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NotificationSourcesTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $NotificationSourcesTableTable,
          NotificationSourceRow,
          $$NotificationSourcesTableTableFilterComposer,
          $$NotificationSourcesTableTableOrderingComposer,
          $$NotificationSourcesTableTableAnnotationComposer,
          $$NotificationSourcesTableTableCreateCompanionBuilder,
          $$NotificationSourcesTableTableUpdateCompanionBuilder,
          (NotificationSourceRow, $$NotificationSourcesTableTableReferences),
          NotificationSourceRow,
          PrefetchHooks Function({
            bool accountGroupId,
            bool defaultAccountId,
            bool parserRulesTableRefs,
          })
        > {
  $$NotificationSourcesTableTableTableManager(
    _$NoeDatabase db,
    $NotificationSourcesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationSourcesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NotificationSourcesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationSourcesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<String> appLabel = const Value.absent(),
                Value<String> accountGroupId = const Value.absent(),
                Value<String> defaultAccountId = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationSourcesTableCompanion(
                id: id,
                packageName: packageName,
                appLabel: appLabel,
                accountGroupId: accountGroupId,
                defaultAccountId: defaultAccountId,
                isEnabled: isEnabled,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String packageName,
                required String appLabel,
                required String accountGroupId,
                required String defaultAccountId,
                Value<bool> isEnabled = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotificationSourcesTableCompanion.insert(
                id: id,
                packageName: packageName,
                appLabel: appLabel,
                accountGroupId: accountGroupId,
                defaultAccountId: defaultAccountId,
                isEnabled: isEnabled,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $NotificationSourcesTableTable,
                    NotificationSourceRow
                  >(table),
                  $$NotificationSourcesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountGroupId = false,
                defaultAccountId = false,
                parserRulesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (parserRulesTableRefs) db.parserRulesTable,
                  ],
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
                        if (accountGroupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountGroupId,
                            referencedTable:
                                $$NotificationSourcesTableTableReferences
                                    ._accountGroupIdTable(db),
                            referencedColumn:
                                $$NotificationSourcesTableTableReferences
                                    ._accountGroupIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (defaultAccountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.defaultAccountId,
                            referencedTable:
                                $$NotificationSourcesTableTableReferences
                                    ._defaultAccountIdTable(db),
                            referencedColumn:
                                $$NotificationSourcesTableTableReferences
                                    ._defaultAccountIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (parserRulesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          NotificationSourceRow,
                          $NotificationSourcesTableTable,
                          ParserRuleRow,
                          $ParserRulesTableTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$NotificationSourcesTableTableReferences
                                  ._parserRulesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$NotificationSourcesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).parserRulesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$NotificationSourcesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $NotificationSourcesTableTable,
      NotificationSourceRow,
      $$NotificationSourcesTableTableFilterComposer,
      $$NotificationSourcesTableTableOrderingComposer,
      $$NotificationSourcesTableTableAnnotationComposer,
      $$NotificationSourcesTableTableCreateCompanionBuilder,
      $$NotificationSourcesTableTableUpdateCompanionBuilder,
      (NotificationSourceRow, $$NotificationSourcesTableTableReferences),
      NotificationSourceRow,
      PrefetchHooks Function({
        bool accountGroupId,
        bool defaultAccountId,
        bool parserRulesTableRefs,
      })
    >;
typedef $$CategoriesTableTableCreateCompanionBuilder =
    CategoriesTableCompanion Function({
      required String id,
      required String name,
      required String kind,
      Value<String> iconKey,
      Value<String> colorHex,
      Value<bool> isSystemDefault,
      Value<bool> isArchived,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$CategoriesTableTableUpdateCompanionBuilder =
    CategoriesTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> kind,
      Value<String> iconKey,
      Value<String> colorHex,
      Value<bool> isSystemDefault,
      Value<bool> isArchived,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$CategoriesTableTableReferences
    extends BaseReferences<_$NoeDatabase, $CategoriesTableTable, CategoryRow> {
  $$CategoriesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$TransactionsTableTable, List<TransactionRow>>
  _transactionsTableRefsTable(_$NoeDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionsTable,
        aliasName: 'categories__id__transactions__category_id',
      );

  $$TransactionsTableTableProcessedTableManager get transactionsTableRefs {
    final manager = $$TransactionsTableTableTableManager(
      $_db,
      $_db.transactionsTable,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MerchantCategoryRulesTableTable,
    List<MerchantCategoryRuleRow>
  >
  _merchantCategoryRulesTableRefsTable(_$NoeDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.merchantCategoryRulesTable,
        aliasName: 'categories__id__merchant_category_rules__category_id',
      );

  $$MerchantCategoryRulesTableTableProcessedTableManager
  get merchantCategoryRulesTableRefs {
    final manager = $$MerchantCategoryRulesTableTableTableManager(
      $_db,
      $_db.merchantCategoryRulesTable,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _merchantCategoryRulesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableTableFilterComposer
    extends Composer<_$NoeDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSystemDefault => $composableBuilder(
    column: $table.isSystemDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionsTableRefs(
    Expression<bool> Function($$TransactionsTableTableFilterComposer f) f,
  ) {
    final $$TransactionsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionsTable,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableTableFilterComposer(
            $db: $db,
            $table: $db.transactionsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> merchantCategoryRulesTableRefs(
    Expression<bool> Function($$MerchantCategoryRulesTableTableFilterComposer f)
    f,
  ) {
    final $$MerchantCategoryRulesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.merchantCategoryRulesTable,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MerchantCategoryRulesTableTableFilterComposer(
                $db: $db,
                $table: $db.merchantCategoryRulesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriesTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSystemDefault => $composableBuilder(
    column: $table.isSystemDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $CategoriesTableTable> {
  $$CategoriesTableTableAnnotationComposer({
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

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isSystemDefault => $composableBuilder(
    column: $table.isSystemDefault,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> transactionsTableRefs<T extends Object>(
    Expression<T> Function($$TransactionsTableTableAnnotationComposer a) f,
  ) {
    final $$TransactionsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionsTable,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> merchantCategoryRulesTableRefs<T extends Object>(
    Expression<T> Function(
      $$MerchantCategoryRulesTableTableAnnotationComposer a,
    )
    f,
  ) {
    final $$MerchantCategoryRulesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.merchantCategoryRulesTable,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MerchantCategoryRulesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.merchantCategoryRulesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriesTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $CategoriesTableTable,
          CategoryRow,
          $$CategoriesTableTableFilterComposer,
          $$CategoriesTableTableOrderingComposer,
          $$CategoriesTableTableAnnotationComposer,
          $$CategoriesTableTableCreateCompanionBuilder,
          $$CategoriesTableTableUpdateCompanionBuilder,
          (CategoryRow, $$CategoriesTableTableReferences),
          CategoryRow,
          PrefetchHooks Function({
            bool transactionsTableRefs,
            bool merchantCategoryRulesTableRefs,
          })
        > {
  $$CategoriesTableTableTableManager(
    _$NoeDatabase db,
    $CategoriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> iconKey = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<bool> isSystemDefault = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesTableCompanion(
                id: id,
                name: name,
                kind: kind,
                iconKey: iconKey,
                colorHex: colorHex,
                isSystemDefault: isSystemDefault,
                isArchived: isArchived,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String kind,
                Value<String> iconKey = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<bool> isSystemDefault = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesTableCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                iconKey: iconKey,
                colorHex: colorHex,
                isSystemDefault: isSystemDefault,
                isArchived: isArchived,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTableTable, CategoryRow>(table),
                  $$CategoriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                transactionsTableRefs = false,
                merchantCategoryRulesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionsTableRefs) db.transactionsTable,
                    if (merchantCategoryRulesTableRefs)
                      db.merchantCategoryRulesTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTableTable,
                          TransactionRow,
                          $TransactionsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableTableReferences
                              ._transactionsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (merchantCategoryRulesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRow,
                          $CategoriesTableTable,
                          MerchantCategoryRuleRow,
                          $MerchantCategoryRulesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableTableReferences
                              ._merchantCategoryRulesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).merchantCategoryRulesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $CategoriesTableTable,
      CategoryRow,
      $$CategoriesTableTableFilterComposer,
      $$CategoriesTableTableOrderingComposer,
      $$CategoriesTableTableAnnotationComposer,
      $$CategoriesTableTableCreateCompanionBuilder,
      $$CategoriesTableTableUpdateCompanionBuilder,
      (CategoryRow, $$CategoriesTableTableReferences),
      CategoryRow,
      PrefetchHooks Function({
        bool transactionsTableRefs,
        bool merchantCategoryRulesTableRefs,
      })
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      required String key,
      required String value,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$NoeDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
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

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $AppSettingsTableTable,
          AppSettingRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<
              _$NoeDatabase,
              $AppSettingsTableTable,
              AppSettingRow
            >,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$NoeDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingRow>(table),
                  BaseReferences<
                    _$NoeDatabase,
                    $AppSettingsTableTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $AppSettingsTableTable,
      AppSettingRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$NoeDatabase, $AppSettingsTableTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$TransactionsTableTableCreateCompanionBuilder =
    TransactionsTableCompanion Function({
      required String id,
      required String type,
      required String status,
      Value<int?> amount,
      Value<String> currencyCode,
      Value<int?> originalAmountMinor,
      required String accountId,
      Value<String?> destinationAccountId,
      Value<String?> categoryId,
      required String merchantName,
      Value<String> note,
      required int occurredAt,
      required String sourceType,
      Value<String?> notificationHash,
      Value<String?> pairedNotificationHash,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableTableUpdateCompanionBuilder =
    TransactionsTableCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<String> status,
      Value<int?> amount,
      Value<String> currencyCode,
      Value<int?> originalAmountMinor,
      Value<String> accountId,
      Value<String?> destinationAccountId,
      Value<String?> categoryId,
      Value<String> merchantName,
      Value<String> note,
      Value<int> occurredAt,
      Value<String> sourceType,
      Value<String?> notificationHash,
      Value<String?> pairedNotificationHash,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$TransactionsTableTableReferences
    extends
        BaseReferences<_$NoeDatabase, $TransactionsTableTable, TransactionRow> {
  $$TransactionsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTableTable _accountIdTable(_$NoeDatabase db) =>
      db.accountsTable.createAlias('transactions__account_id__accounts__id');

  $$AccountsTableTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableTableManager(
      $_db,
      $_db.accountsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTableTable _destinationAccountIdTable(_$NoeDatabase db) => db
      .accountsTable
      .createAlias('transactions__destination_account_id__accounts__id');

  $$AccountsTableTableProcessedTableManager? get destinationAccountId {
    final $_column = $_itemColumn<String>('destination_account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableTableManager(
      $_db,
      $_db.accountsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _destinationAccountIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTableTable _categoryIdTable(_$NoeDatabase db) => db
      .categoriesTable
      .createAlias('transactions__category_id__categories__id');

  $$CategoriesTableTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableTableManager(
      $_db,
      $_db.categoriesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransactionsTableTableFilterComposer
    extends Composer<_$NoeDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableFilterComposer({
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

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get originalAmountMinor => $composableBuilder(
    column: $table.originalAmountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchantName => $composableBuilder(
    column: $table.merchantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notificationHash => $composableBuilder(
    column: $table.notificationHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pairedNotificationHash => $composableBuilder(
    column: $table.pairedNotificationHash,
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

  $$AccountsTableTableFilterComposer get accountId {
    final $$AccountsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableTableFilterComposer get destinationAccountId {
    final $$AccountsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableFilterComposer get categoryId {
    final $$CategoriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableFilterComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get originalAmountMinor => $composableBuilder(
    column: $table.originalAmountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchantName => $composableBuilder(
    column: $table.merchantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationHash => $composableBuilder(
    column: $table.notificationHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pairedNotificationHash => $composableBuilder(
    column: $table.pairedNotificationHash,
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

  $$AccountsTableTableOrderingComposer get accountId {
    final $$AccountsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableTableOrderingComposer get destinationAccountId {
    final $$AccountsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableOrderingComposer get categoryId {
    final $$CategoriesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableOrderingComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $TransactionsTableTable> {
  $$TransactionsTableTableAnnotationComposer({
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

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get originalAmountMinor => $composableBuilder(
    column: $table.originalAmountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get merchantName => $composableBuilder(
    column: $table.merchantName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notificationHash => $composableBuilder(
    column: $table.notificationHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pairedNotificationHash => $composableBuilder(
    column: $table.pairedNotificationHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AccountsTableTableAnnotationComposer get accountId {
    final $$AccountsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableTableAnnotationComposer get destinationAccountId {
    final $$AccountsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableTableAnnotationComposer get categoryId {
    final $$CategoriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $TransactionsTableTable,
          TransactionRow,
          $$TransactionsTableTableFilterComposer,
          $$TransactionsTableTableOrderingComposer,
          $$TransactionsTableTableAnnotationComposer,
          $$TransactionsTableTableCreateCompanionBuilder,
          $$TransactionsTableTableUpdateCompanionBuilder,
          (TransactionRow, $$TransactionsTableTableReferences),
          TransactionRow,
          PrefetchHooks Function({
            bool accountId,
            bool destinationAccountId,
            bool categoryId,
          })
        > {
  $$TransactionsTableTableTableManager(
    _$NoeDatabase db,
    $TransactionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<int?> originalAmountMinor = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> destinationAccountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> merchantName = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String?> notificationHash = const Value.absent(),
                Value<String?> pairedNotificationHash = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsTableCompanion(
                id: id,
                type: type,
                status: status,
                amount: amount,
                currencyCode: currencyCode,
                originalAmountMinor: originalAmountMinor,
                accountId: accountId,
                destinationAccountId: destinationAccountId,
                categoryId: categoryId,
                merchantName: merchantName,
                note: note,
                occurredAt: occurredAt,
                sourceType: sourceType,
                notificationHash: notificationHash,
                pairedNotificationHash: pairedNotificationHash,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String status,
                Value<int?> amount = const Value.absent(),
                Value<String> currencyCode = const Value.absent(),
                Value<int?> originalAmountMinor = const Value.absent(),
                required String accountId,
                Value<String?> destinationAccountId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                required String merchantName,
                Value<String> note = const Value.absent(),
                required int occurredAt,
                required String sourceType,
                Value<String?> notificationHash = const Value.absent(),
                Value<String?> pairedNotificationHash = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => TransactionsTableCompanion.insert(
                id: id,
                type: type,
                status: status,
                amount: amount,
                currencyCode: currencyCode,
                originalAmountMinor: originalAmountMinor,
                accountId: accountId,
                destinationAccountId: destinationAccountId,
                categoryId: categoryId,
                merchantName: merchantName,
                note: note,
                occurredAt: occurredAt,
                sourceType: sourceType,
                notificationHash: notificationHash,
                pairedNotificationHash: pairedNotificationHash,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTableTable, TransactionRow>(table),
                  $$TransactionsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountId = false,
                destinationAccountId = false,
                categoryId = false,
              }) {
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
                            referencedTable: $$TransactionsTableTableReferences
                                ._accountIdTable(db),
                            referencedColumn: $$TransactionsTableTableReferences
                                ._accountIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (destinationAccountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.destinationAccountId,
                            referencedTable: $$TransactionsTableTableReferences
                                ._destinationAccountIdTable(db),
                            referencedColumn: $$TransactionsTableTableReferences
                                ._destinationAccountIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$TransactionsTableTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$TransactionsTableTableReferences
                                ._categoryIdTable(db)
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

typedef $$TransactionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $TransactionsTableTable,
      TransactionRow,
      $$TransactionsTableTableFilterComposer,
      $$TransactionsTableTableOrderingComposer,
      $$TransactionsTableTableAnnotationComposer,
      $$TransactionsTableTableCreateCompanionBuilder,
      $$TransactionsTableTableUpdateCompanionBuilder,
      (TransactionRow, $$TransactionsTableTableReferences),
      TransactionRow,
      PrefetchHooks Function({
        bool accountId,
        bool destinationAccountId,
        bool categoryId,
      })
    >;
typedef $$ParserRulesTableTableCreateCompanionBuilder =
    ParserRulesTableCompanion Function({
      required String id,
      required String sourceId,
      Value<String?> targetAccountId,
      required String ruleName,
      required String direction,
      Value<String?> matchTitlePattern,
      required String matchBodyPattern,
      Value<String?> amountRegex,
      Value<String?> currencyRegex,
      Value<String?> merchantRegex,
      Value<String?> pocketRegex,
      Value<int> priority,
      Value<bool> isActive,
      Value<bool> isCustom,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$ParserRulesTableTableUpdateCompanionBuilder =
    ParserRulesTableCompanion Function({
      Value<String> id,
      Value<String> sourceId,
      Value<String?> targetAccountId,
      Value<String> ruleName,
      Value<String> direction,
      Value<String?> matchTitlePattern,
      Value<String> matchBodyPattern,
      Value<String?> amountRegex,
      Value<String?> currencyRegex,
      Value<String?> merchantRegex,
      Value<String?> pocketRegex,
      Value<int> priority,
      Value<bool> isActive,
      Value<bool> isCustom,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$ParserRulesTableTableReferences
    extends
        BaseReferences<_$NoeDatabase, $ParserRulesTableTable, ParserRuleRow> {
  $$ParserRulesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $NotificationSourcesTableTable _sourceIdTable(_$NoeDatabase db) => db
      .notificationSourcesTable
      .createAlias('parser_rules__source_id__notification_sources__id');

  $$NotificationSourcesTableTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$NotificationSourcesTableTableTableManager(
      $_db,
      $_db.notificationSourcesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTableTable _targetAccountIdTable(_$NoeDatabase db) => db
      .accountsTable
      .createAlias('parser_rules__target_account_id__accounts__id');

  $$AccountsTableTableProcessedTableManager? get targetAccountId {
    final $_column = $_itemColumn<String>('target_account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableTableManager(
      $_db,
      $_db.accountsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_targetAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ParserRulesTableTableFilterComposer
    extends Composer<_$NoeDatabase, $ParserRulesTableTable> {
  $$ParserRulesTableTableFilterComposer({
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

  ColumnFilters<String> get ruleName => $composableBuilder(
    column: $table.ruleName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchTitlePattern => $composableBuilder(
    column: $table.matchTitlePattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchBodyPattern => $composableBuilder(
    column: $table.matchBodyPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amountRegex => $composableBuilder(
    column: $table.amountRegex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyRegex => $composableBuilder(
    column: $table.currencyRegex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchantRegex => $composableBuilder(
    column: $table.merchantRegex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pocketRegex => $composableBuilder(
    column: $table.pocketRegex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$NotificationSourcesTableTableFilterComposer get sourceId {
    final $$NotificationSourcesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.notificationSourcesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationSourcesTableTableFilterComposer(
                $db: $db,
                $table: $db.notificationSourcesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$AccountsTableTableFilterComposer get targetAccountId {
    final $$AccountsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableFilterComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParserRulesTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $ParserRulesTableTable> {
  $$ParserRulesTableTableOrderingComposer({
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

  ColumnOrderings<String> get ruleName => $composableBuilder(
    column: $table.ruleName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchTitlePattern => $composableBuilder(
    column: $table.matchTitlePattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchBodyPattern => $composableBuilder(
    column: $table.matchBodyPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amountRegex => $composableBuilder(
    column: $table.amountRegex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyRegex => $composableBuilder(
    column: $table.currencyRegex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchantRegex => $composableBuilder(
    column: $table.merchantRegex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pocketRegex => $composableBuilder(
    column: $table.pocketRegex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$NotificationSourcesTableTableOrderingComposer get sourceId {
    final $$NotificationSourcesTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.notificationSourcesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationSourcesTableTableOrderingComposer(
                $db: $db,
                $table: $db.notificationSourcesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$AccountsTableTableOrderingComposer get targetAccountId {
    final $$AccountsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableOrderingComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParserRulesTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $ParserRulesTableTable> {
  $$ParserRulesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ruleName =>
      $composableBuilder(column: $table.ruleName, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get matchTitlePattern => $composableBuilder(
    column: $table.matchTitlePattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get matchBodyPattern => $composableBuilder(
    column: $table.matchBodyPattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amountRegex => $composableBuilder(
    column: $table.amountRegex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencyRegex => $composableBuilder(
    column: $table.currencyRegex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get merchantRegex => $composableBuilder(
    column: $table.merchantRegex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pocketRegex => $composableBuilder(
    column: $table.pocketRegex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$NotificationSourcesTableTableAnnotationComposer get sourceId {
    final $$NotificationSourcesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceId,
          referencedTable: $db.notificationSourcesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationSourcesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationSourcesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$AccountsTableTableAnnotationComposer get targetAccountId {
    final $$AccountsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetAccountId,
      referencedTable: $db.accountsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.accountsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ParserRulesTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $ParserRulesTableTable,
          ParserRuleRow,
          $$ParserRulesTableTableFilterComposer,
          $$ParserRulesTableTableOrderingComposer,
          $$ParserRulesTableTableAnnotationComposer,
          $$ParserRulesTableTableCreateCompanionBuilder,
          $$ParserRulesTableTableUpdateCompanionBuilder,
          (ParserRuleRow, $$ParserRulesTableTableReferences),
          ParserRuleRow,
          PrefetchHooks Function({bool sourceId, bool targetAccountId})
        > {
  $$ParserRulesTableTableTableManager(
    _$NoeDatabase db,
    $ParserRulesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParserRulesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParserRulesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParserRulesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String?> targetAccountId = const Value.absent(),
                Value<String> ruleName = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String?> matchTitlePattern = const Value.absent(),
                Value<String> matchBodyPattern = const Value.absent(),
                Value<String?> amountRegex = const Value.absent(),
                Value<String?> currencyRegex = const Value.absent(),
                Value<String?> merchantRegex = const Value.absent(),
                Value<String?> pocketRegex = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParserRulesTableCompanion(
                id: id,
                sourceId: sourceId,
                targetAccountId: targetAccountId,
                ruleName: ruleName,
                direction: direction,
                matchTitlePattern: matchTitlePattern,
                matchBodyPattern: matchBodyPattern,
                amountRegex: amountRegex,
                currencyRegex: currencyRegex,
                merchantRegex: merchantRegex,
                pocketRegex: pocketRegex,
                priority: priority,
                isActive: isActive,
                isCustom: isCustom,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourceId,
                Value<String?> targetAccountId = const Value.absent(),
                required String ruleName,
                required String direction,
                Value<String?> matchTitlePattern = const Value.absent(),
                required String matchBodyPattern,
                Value<String?> amountRegex = const Value.absent(),
                Value<String?> currencyRegex = const Value.absent(),
                Value<String?> merchantRegex = const Value.absent(),
                Value<String?> pocketRegex = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ParserRulesTableCompanion.insert(
                id: id,
                sourceId: sourceId,
                targetAccountId: targetAccountId,
                ruleName: ruleName,
                direction: direction,
                matchTitlePattern: matchTitlePattern,
                matchBodyPattern: matchBodyPattern,
                amountRegex: amountRegex,
                currencyRegex: currencyRegex,
                merchantRegex: merchantRegex,
                pocketRegex: pocketRegex,
                priority: priority,
                isActive: isActive,
                isCustom: isCustom,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParserRulesTableTable, ParserRuleRow>(table),
                  $$ParserRulesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceId = false, targetAccountId = false}) {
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
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$ParserRulesTableTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$ParserRulesTableTableReferences
                            ._sourceIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (targetAccountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.targetAccountId,
                        referencedTable: $$ParserRulesTableTableReferences
                            ._targetAccountIdTable(db),
                        referencedColumn: $$ParserRulesTableTableReferences
                            ._targetAccountIdTable(db)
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

typedef $$ParserRulesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $ParserRulesTableTable,
      ParserRuleRow,
      $$ParserRulesTableTableFilterComposer,
      $$ParserRulesTableTableOrderingComposer,
      $$ParserRulesTableTableAnnotationComposer,
      $$ParserRulesTableTableCreateCompanionBuilder,
      $$ParserRulesTableTableUpdateCompanionBuilder,
      (ParserRuleRow, $$ParserRulesTableTableReferences),
      ParserRuleRow,
      PrefetchHooks Function({bool sourceId, bool targetAccountId})
    >;
typedef $$MerchantCategoryRulesTableTableCreateCompanionBuilder =
    MerchantCategoryRulesTableCompanion Function({
      required String id,
      required String keywordPattern,
      required String kind,
      required String categoryId,
      Value<int> matchCount,
      Value<bool> isAutoLearned,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$MerchantCategoryRulesTableTableUpdateCompanionBuilder =
    MerchantCategoryRulesTableCompanion Function({
      Value<String> id,
      Value<String> keywordPattern,
      Value<String> kind,
      Value<String> categoryId,
      Value<int> matchCount,
      Value<bool> isAutoLearned,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$MerchantCategoryRulesTableTableReferences
    extends
        BaseReferences<
          _$NoeDatabase,
          $MerchantCategoryRulesTableTable,
          MerchantCategoryRuleRow
        > {
  $$MerchantCategoryRulesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTableTable _categoryIdTable(_$NoeDatabase db) => db
      .categoriesTable
      .createAlias('merchant_category_rules__category_id__categories__id');

  $$CategoriesTableTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableTableManager(
      $_db,
      $_db.categoriesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MerchantCategoryRulesTableTableFilterComposer
    extends Composer<_$NoeDatabase, $MerchantCategoryRulesTableTable> {
  $$MerchantCategoryRulesTableTableFilterComposer({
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

  ColumnFilters<String> get keywordPattern => $composableBuilder(
    column: $table.keywordPattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchCount => $composableBuilder(
    column: $table.matchCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAutoLearned => $composableBuilder(
    column: $table.isAutoLearned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableTableFilterComposer get categoryId {
    final $$CategoriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableFilterComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MerchantCategoryRulesTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $MerchantCategoryRulesTableTable> {
  $$MerchantCategoryRulesTableTableOrderingComposer({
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

  ColumnOrderings<String> get keywordPattern => $composableBuilder(
    column: $table.keywordPattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchCount => $composableBuilder(
    column: $table.matchCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAutoLearned => $composableBuilder(
    column: $table.isAutoLearned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableTableOrderingComposer get categoryId {
    final $$CategoriesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableOrderingComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MerchantCategoryRulesTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $MerchantCategoryRulesTableTable> {
  $$MerchantCategoryRulesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get keywordPattern => $composableBuilder(
    column: $table.keywordPattern,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get matchCount => $composableBuilder(
    column: $table.matchCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAutoLearned => $composableBuilder(
    column: $table.isAutoLearned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CategoriesTableTableAnnotationComposer get categoryId {
    final $$CategoriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categoriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.categoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MerchantCategoryRulesTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $MerchantCategoryRulesTableTable,
          MerchantCategoryRuleRow,
          $$MerchantCategoryRulesTableTableFilterComposer,
          $$MerchantCategoryRulesTableTableOrderingComposer,
          $$MerchantCategoryRulesTableTableAnnotationComposer,
          $$MerchantCategoryRulesTableTableCreateCompanionBuilder,
          $$MerchantCategoryRulesTableTableUpdateCompanionBuilder,
          (
            MerchantCategoryRuleRow,
            $$MerchantCategoryRulesTableTableReferences,
          ),
          MerchantCategoryRuleRow,
          PrefetchHooks Function({bool categoryId})
        > {
  $$MerchantCategoryRulesTableTableTableManager(
    _$NoeDatabase db,
    $MerchantCategoryRulesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantCategoryRulesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MerchantCategoryRulesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MerchantCategoryRulesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> keywordPattern = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> categoryId = const Value.absent(),
                Value<int> matchCount = const Value.absent(),
                Value<bool> isAutoLearned = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MerchantCategoryRulesTableCompanion(
                id: id,
                keywordPattern: keywordPattern,
                kind: kind,
                categoryId: categoryId,
                matchCount: matchCount,
                isAutoLearned: isAutoLearned,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String keywordPattern,
                required String kind,
                required String categoryId,
                Value<int> matchCount = const Value.absent(),
                Value<bool> isAutoLearned = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MerchantCategoryRulesTableCompanion.insert(
                id: id,
                keywordPattern: keywordPattern,
                kind: kind,
                categoryId: categoryId,
                matchCount: matchCount,
                isAutoLearned: isAutoLearned,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $MerchantCategoryRulesTableTable,
                    MerchantCategoryRuleRow
                  >(table),
                  $$MerchantCategoryRulesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable:
                            $$MerchantCategoryRulesTableTableReferences
                                ._categoryIdTable(db),
                        referencedColumn:
                            $$MerchantCategoryRulesTableTableReferences
                                ._categoryIdTable(db)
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

typedef $$MerchantCategoryRulesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $MerchantCategoryRulesTableTable,
      MerchantCategoryRuleRow,
      $$MerchantCategoryRulesTableTableFilterComposer,
      $$MerchantCategoryRulesTableTableOrderingComposer,
      $$MerchantCategoryRulesTableTableAnnotationComposer,
      $$MerchantCategoryRulesTableTableCreateCompanionBuilder,
      $$MerchantCategoryRulesTableTableUpdateCompanionBuilder,
      (MerchantCategoryRuleRow, $$MerchantCategoryRulesTableTableReferences),
      MerchantCategoryRuleRow,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$AiSummariesTableTableCreateCompanionBuilder =
    AiSummariesTableCompanion Function({
      required String id,
      required String periodType,
      required int periodStart,
      required int periodEnd,
      required String anonymizedPayloadHash,
      required String summaryMarkdown,
      required String modelName,
      Value<int> tokenUsageEstimate,
      required int generatedAt,
      Value<int> rowid,
    });
typedef $$AiSummariesTableTableUpdateCompanionBuilder =
    AiSummariesTableCompanion Function({
      Value<String> id,
      Value<String> periodType,
      Value<int> periodStart,
      Value<int> periodEnd,
      Value<String> anonymizedPayloadHash,
      Value<String> summaryMarkdown,
      Value<String> modelName,
      Value<int> tokenUsageEstimate,
      Value<int> generatedAt,
      Value<int> rowid,
    });

class $$AiSummariesTableTableFilterComposer
    extends Composer<_$NoeDatabase, $AiSummariesTableTable> {
  $$AiSummariesTableTableFilterComposer({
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

  ColumnFilters<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anonymizedPayloadHash => $composableBuilder(
    column: $table.anonymizedPayloadHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryMarkdown => $composableBuilder(
    column: $table.summaryMarkdown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokenUsageEstimate => $composableBuilder(
    column: $table.tokenUsageEstimate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiSummariesTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $AiSummariesTableTable> {
  $$AiSummariesTableTableOrderingComposer({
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

  ColumnOrderings<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anonymizedPayloadHash => $composableBuilder(
    column: $table.anonymizedPayloadHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryMarkdown => $composableBuilder(
    column: $table.summaryMarkdown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelName => $composableBuilder(
    column: $table.modelName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokenUsageEstimate => $composableBuilder(
    column: $table.tokenUsageEstimate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiSummariesTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $AiSummariesTableTable> {
  $$AiSummariesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get periodType => $composableBuilder(
    column: $table.periodType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<String> get anonymizedPayloadHash => $composableBuilder(
    column: $table.anonymizedPayloadHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summaryMarkdown => $composableBuilder(
    column: $table.summaryMarkdown,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelName =>
      $composableBuilder(column: $table.modelName, builder: (column) => column);

  GeneratedColumn<int> get tokenUsageEstimate => $composableBuilder(
    column: $table.tokenUsageEstimate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => column,
  );
}

class $$AiSummariesTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $AiSummariesTableTable,
          AiSummaryRow,
          $$AiSummariesTableTableFilterComposer,
          $$AiSummariesTableTableOrderingComposer,
          $$AiSummariesTableTableAnnotationComposer,
          $$AiSummariesTableTableCreateCompanionBuilder,
          $$AiSummariesTableTableUpdateCompanionBuilder,
          (
            AiSummaryRow,
            BaseReferences<_$NoeDatabase, $AiSummariesTableTable, AiSummaryRow>,
          ),
          AiSummaryRow,
          PrefetchHooks Function()
        > {
  $$AiSummariesTableTableTableManager(
    _$NoeDatabase db,
    $AiSummariesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiSummariesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiSummariesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiSummariesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> periodType = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<int> periodEnd = const Value.absent(),
                Value<String> anonymizedPayloadHash = const Value.absent(),
                Value<String> summaryMarkdown = const Value.absent(),
                Value<String> modelName = const Value.absent(),
                Value<int> tokenUsageEstimate = const Value.absent(),
                Value<int> generatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiSummariesTableCompanion(
                id: id,
                periodType: periodType,
                periodStart: periodStart,
                periodEnd: periodEnd,
                anonymizedPayloadHash: anonymizedPayloadHash,
                summaryMarkdown: summaryMarkdown,
                modelName: modelName,
                tokenUsageEstimate: tokenUsageEstimate,
                generatedAt: generatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String periodType,
                required int periodStart,
                required int periodEnd,
                required String anonymizedPayloadHash,
                required String summaryMarkdown,
                required String modelName,
                Value<int> tokenUsageEstimate = const Value.absent(),
                required int generatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AiSummariesTableCompanion.insert(
                id: id,
                periodType: periodType,
                periodStart: periodStart,
                periodEnd: periodEnd,
                anonymizedPayloadHash: anonymizedPayloadHash,
                summaryMarkdown: summaryMarkdown,
                modelName: modelName,
                tokenUsageEstimate: tokenUsageEstimate,
                generatedAt: generatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiSummariesTableTable, AiSummaryRow>(table),
                  BaseReferences<
                    _$NoeDatabase,
                    $AiSummariesTableTable,
                    AiSummaryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiSummariesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $AiSummariesTableTable,
      AiSummaryRow,
      $$AiSummariesTableTableFilterComposer,
      $$AiSummariesTableTableOrderingComposer,
      $$AiSummariesTableTableAnnotationComposer,
      $$AiSummariesTableTableCreateCompanionBuilder,
      $$AiSummariesTableTableUpdateCompanionBuilder,
      (
        AiSummaryRow,
        BaseReferences<_$NoeDatabase, $AiSummariesTableTable, AiSummaryRow>,
      ),
      AiSummaryRow,
      PrefetchHooks Function()
    >;
typedef $$CsvExportLogsTableTableCreateCompanionBuilder =
    CsvExportLogsTableCompanion Function({
      required String id,
      required String exportScope,
      required String deliveryMethod,
      Value<int?> targetYear,
      required int periodStart,
      required int periodEnd,
      required int rowCount,
      required String fileName,
      Value<String?> fileUri,
      required int exportedAt,
      Value<int> rowid,
    });
typedef $$CsvExportLogsTableTableUpdateCompanionBuilder =
    CsvExportLogsTableCompanion Function({
      Value<String> id,
      Value<String> exportScope,
      Value<String> deliveryMethod,
      Value<int?> targetYear,
      Value<int> periodStart,
      Value<int> periodEnd,
      Value<int> rowCount,
      Value<String> fileName,
      Value<String?> fileUri,
      Value<int> exportedAt,
      Value<int> rowid,
    });

class $$CsvExportLogsTableTableFilterComposer
    extends Composer<_$NoeDatabase, $CsvExportLogsTableTable> {
  $$CsvExportLogsTableTableFilterComposer({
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

  ColumnFilters<String> get exportScope => $composableBuilder(
    column: $table.exportScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deliveryMethod => $composableBuilder(
    column: $table.deliveryMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetYear => $composableBuilder(
    column: $table.targetYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rowCount => $composableBuilder(
    column: $table.rowCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileUri => $composableBuilder(
    column: $table.fileUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CsvExportLogsTableTableOrderingComposer
    extends Composer<_$NoeDatabase, $CsvExportLogsTableTable> {
  $$CsvExportLogsTableTableOrderingComposer({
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

  ColumnOrderings<String> get exportScope => $composableBuilder(
    column: $table.exportScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deliveryMethod => $composableBuilder(
    column: $table.deliveryMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetYear => $composableBuilder(
    column: $table.targetYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rowCount => $composableBuilder(
    column: $table.rowCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileUri => $composableBuilder(
    column: $table.fileUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CsvExportLogsTableTableAnnotationComposer
    extends Composer<_$NoeDatabase, $CsvExportLogsTableTable> {
  $$CsvExportLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exportScope => $composableBuilder(
    column: $table.exportScope,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deliveryMethod => $composableBuilder(
    column: $table.deliveryMethod,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetYear => $composableBuilder(
    column: $table.targetYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<int> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<int> get rowCount =>
      $composableBuilder(column: $table.rowCount, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get fileUri =>
      $composableBuilder(column: $table.fileUri, builder: (column) => column);

  GeneratedColumn<int> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => column,
  );
}

class $$CsvExportLogsTableTableTableManager
    extends
        RootTableManager<
          _$NoeDatabase,
          $CsvExportLogsTableTable,
          CsvExportLogRow,
          $$CsvExportLogsTableTableFilterComposer,
          $$CsvExportLogsTableTableOrderingComposer,
          $$CsvExportLogsTableTableAnnotationComposer,
          $$CsvExportLogsTableTableCreateCompanionBuilder,
          $$CsvExportLogsTableTableUpdateCompanionBuilder,
          (
            CsvExportLogRow,
            BaseReferences<
              _$NoeDatabase,
              $CsvExportLogsTableTable,
              CsvExportLogRow
            >,
          ),
          CsvExportLogRow,
          PrefetchHooks Function()
        > {
  $$CsvExportLogsTableTableTableManager(
    _$NoeDatabase db,
    $CsvExportLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CsvExportLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CsvExportLogsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CsvExportLogsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> exportScope = const Value.absent(),
                Value<String> deliveryMethod = const Value.absent(),
                Value<int?> targetYear = const Value.absent(),
                Value<int> periodStart = const Value.absent(),
                Value<int> periodEnd = const Value.absent(),
                Value<int> rowCount = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String?> fileUri = const Value.absent(),
                Value<int> exportedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CsvExportLogsTableCompanion(
                id: id,
                exportScope: exportScope,
                deliveryMethod: deliveryMethod,
                targetYear: targetYear,
                periodStart: periodStart,
                periodEnd: periodEnd,
                rowCount: rowCount,
                fileName: fileName,
                fileUri: fileUri,
                exportedAt: exportedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String exportScope,
                required String deliveryMethod,
                Value<int?> targetYear = const Value.absent(),
                required int periodStart,
                required int periodEnd,
                required int rowCount,
                required String fileName,
                Value<String?> fileUri = const Value.absent(),
                required int exportedAt,
                Value<int> rowid = const Value.absent(),
              }) => CsvExportLogsTableCompanion.insert(
                id: id,
                exportScope: exportScope,
                deliveryMethod: deliveryMethod,
                targetYear: targetYear,
                periodStart: periodStart,
                periodEnd: periodEnd,
                rowCount: rowCount,
                fileName: fileName,
                fileUri: fileUri,
                exportedAt: exportedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CsvExportLogsTableTable, CsvExportLogRow>(table),
                  BaseReferences<
                    _$NoeDatabase,
                    $CsvExportLogsTableTable,
                    CsvExportLogRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CsvExportLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$NoeDatabase,
      $CsvExportLogsTableTable,
      CsvExportLogRow,
      $$CsvExportLogsTableTableFilterComposer,
      $$CsvExportLogsTableTableOrderingComposer,
      $$CsvExportLogsTableTableAnnotationComposer,
      $$CsvExportLogsTableTableCreateCompanionBuilder,
      $$CsvExportLogsTableTableUpdateCompanionBuilder,
      (
        CsvExportLogRow,
        BaseReferences<
          _$NoeDatabase,
          $CsvExportLogsTableTable,
          CsvExportLogRow
        >,
      ),
      CsvExportLogRow,
      PrefetchHooks Function()
    >;

class $NoeDatabaseManager {
  final _$NoeDatabase _db;
  $NoeDatabaseManager(this._db);
  $$AccountGroupsTableTableTableManager get accountGroupsTable =>
      $$AccountGroupsTableTableTableManager(_db, _db.accountGroupsTable);
  $$AccountsTableTableTableManager get accountsTable =>
      $$AccountsTableTableTableManager(_db, _db.accountsTable);
  $$NotificationSourcesTableTableTableManager get notificationSourcesTable =>
      $$NotificationSourcesTableTableTableManager(
        _db,
        _db.notificationSourcesTable,
      );
  $$CategoriesTableTableTableManager get categoriesTable =>
      $$CategoriesTableTableTableManager(_db, _db.categoriesTable);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$TransactionsTableTableTableManager get transactionsTable =>
      $$TransactionsTableTableTableManager(_db, _db.transactionsTable);
  $$ParserRulesTableTableTableManager get parserRulesTable =>
      $$ParserRulesTableTableTableManager(_db, _db.parserRulesTable);
  $$MerchantCategoryRulesTableTableTableManager
  get merchantCategoryRulesTable =>
      $$MerchantCategoryRulesTableTableTableManager(
        _db,
        _db.merchantCategoryRulesTable,
      );
  $$AiSummariesTableTableTableManager get aiSummariesTable =>
      $$AiSummariesTableTableTableManager(_db, _db.aiSummariesTable);
  $$CsvExportLogsTableTableTableManager get csvExportLogsTable =>
      $$CsvExportLogsTableTableTableManager(_db, _db.csvExportLogsTable);
}
