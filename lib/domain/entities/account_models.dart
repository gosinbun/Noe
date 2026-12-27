import 'package:noe/domain/entities/noe_enums.dart';

/// Induk institusi keuangan (11 grup independen sesuai SCHEMA.md §3.1).
final class AccountGroupModel {
  const AccountGroupModel({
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

  final String id;
  final String name;
  final AccountGroupType groupType;
  final String iconKey;
  final String colorHex;
  final bool isArchived;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Sub-akun atau Kantong spesifik di bawah institusi (SCHEMA.md §3.2).
final class AccountModel {
  const AccountModel({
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

  final String id;
  final String accountGroupId;
  final String name;
  final List<String> subAccountAliases;
  final List<String> ownerAliases;
  final bool isDefaultInGroup;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  AccountModel copyWith({
    String? name,
    List<String>? subAccountAliases,
    List<String>? ownerAliases,
    bool? isDefaultInGroup,
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return AccountModel(
      id: id,
      accountGroupId: accountGroupId,
      name: name ?? this.name,
      subAccountAliases: subAccountAliases ?? this.subAccountAliases,
      ownerAliases: ownerAliases ?? this.ownerAliases,
      isDefaultInGroup: isDefaultInGroup ?? this.isDefaultInGroup,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Sumber notifikasi Android dalam allowlist (SCHEMA.md §3.3).
final class NotificationSourceModel {
  const NotificationSourceModel({
    required this.id,
    required this.packageName,
    required this.appLabel,
    required this.accountGroupId,
    required this.defaultAccountId,
    required this.isEnabled,
    required this.updatedAt,
  });

  final String id;
  final String packageName;
  final String appLabel;
  final String accountGroupId;
  final String defaultAccountId;
  final bool isEnabled;
  final DateTime updatedAt;

  NotificationSourceModel copyWith({
    bool? isEnabled,
    String? defaultAccountId,
    DateTime? updatedAt,
  }) {
    return NotificationSourceModel(
      id: id,
      packageName: packageName,
      appLabel: appLabel,
      accountGroupId: accountGroupId,
      defaultAccountId: defaultAccountId ?? this.defaultAccountId,
      isEnabled: isEnabled ?? this.isEnabled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Kategori pengeluaran & pemasukan (SCHEMA.md §3.4).
final class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorHex,
    required this.isSystemDefault,
    required this.isArchived,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final CategoryKind kind;
  final String iconKey;
  final String colorHex;
  final bool isSystemDefault;
  final bool isArchived;
  final int sortOrder;

  CategoryModel copyWith({
    String? name,
    String? iconKey,
    String? colorHex,
    bool? isArchived,
    int? sortOrder,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      kind: kind,
      iconKey: iconKey ?? this.iconKey,
      colorHex: colorHex ?? this.colorHex,
      isSystemDefault: isSystemDefault,
      isArchived: isArchived ?? this.isArchived,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
