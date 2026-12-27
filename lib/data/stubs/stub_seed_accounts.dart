import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';

/// Seed 11 independent institution groups, pockets, 11 preset sources, and default categories.
final class StubSeedAccounts {
  const StubSeedAccounts._();

  static final DateTime _seedTime = DateTime(2026, 1, 1, 9);

  static List<AccountGroupModel> accountGroups() => <AccountGroupModel>[
    _grp('grp_jago', 'Bank Jago', AccountGroupType.bank, 'landmark', '#FDE047', 1),
    _grp('grp_gopay', 'GoPay', AccountGroupType.ewallet, 'wallet', '#2DF0B5', 2),
    _grp('grp_bca', 'BCA', AccountGroupType.bank, 'building-2', '#38B6FF', 3),
    _grp('grp_ovo', 'OVO', AccountGroupType.ewallet, 'smartphone', '#C09BFF', 4),
    _grp('grp_shopee', 'Shopee', AccountGroupType.ewallet, 'shopping-bag', '#FFA94D', 5),
    _grp('grp_mandiri', 'Mandiri', AccountGroupType.bank, 'landmark', '#FCD34D', 6),
    _grp('grp_bri', 'BRI', AccountGroupType.bank, 'landmark', '#60C5FF', 7),
    _grp('grp_bni', 'BNI', AccountGroupType.bank, 'landmark', '#3EE4D4', 8),
    _grp('grp_seabank', 'SeaBank', AccountGroupType.bank, 'landmark', '#FF9E7D', 9),
    _grp('grp_dana', 'DANA', AccountGroupType.ewallet, 'wallet', '#5CE1FF', 10),
    _grp('grp_cash', 'Cash', AccountGroupType.cash, 'banknote', '#E2E8F0', 11),
  ];

  static List<AccountModel> accounts() => <AccountModel>[
    _acc('acc_jago_main', 'grp_jago', 'Jago • Main Pocket', const ['Main', 'Utama'], const ['Jimmy', 'Jago Main'], true),
    _acc('acc_jago_food', 'grp_jago', 'Jago • Food Pocket', const ['Food', 'Kantong Makan', 'Makan', 'Coffee'], const ['Jimmy'], false),
    _acc('acc_jago_trans', 'grp_jago', 'Jago • Transport Pocket', const ['Transport', 'Kantong Transport', 'Fuel'], const ['Jimmy'], false),
    _acc('acc_gopay', 'grp_gopay', 'GoPay', const ['GoPay'], const ['Jimmy'], true),
    _acc('acc_bca', 'grp_bca', 'BCA Main', const ['BCA', 'myBCA'], const ['Jimmy', 'Own BCA'], true),
    _acc('acc_ovo', 'grp_ovo', 'OVO Cash', const ['OVO'], const ['Jimmy'], true),
    _acc('acc_spay', 'grp_shopee', 'ShopeePay', const ['ShopeePay'], const ['Jimmy'], true),
    _acc('acc_spaylater', 'grp_shopee', 'SPayLater', const ['SPayLater'], const [], false),
    _acc('acc_mandiri', 'grp_mandiri', "Livin' Mandiri", const ['Mandiri', 'Livin'], const ['Jimmy'], true),
    _acc('acc_bri', 'grp_bri', 'BRImo Main', const ['BRI', 'BRImo'], const ['Jimmy'], true),
    _acc('acc_bni', 'grp_bni', 'BNI wondr', const ['BNI', 'wondr'], const ['Jimmy'], true),
    _acc('acc_seabank', 'grp_seabank', 'SeaBank Main', const ['SeaBank'], const ['Jimmy'], true),
    _acc('acc_dana', 'grp_dana', 'DANA', const ['DANA'], const ['Jimmy'], true),
    _acc('acc_cash', 'grp_cash', 'Cash Wallet', const ['Cash', 'Tunai'], const [], true),
  ];

  static List<NotificationSourceModel> sources() => <NotificationSourceModel>[
    _src('src_jago', 'com.jago.digitalBanking', 'Bank Jago', 'grp_jago', 'acc_jago_main', true),
    _src('src_bca', 'com.bca', 'BCA mobile', 'grp_bca', 'acc_bca', true),
    _src('src_mybca', 'com.bca.mybca.omni.android', 'myBCA', 'grp_bca', 'acc_bca', true),
    _src('src_mandiri', 'id.bmri.livin', "Livin' Mandiri", 'grp_mandiri', 'acc_mandiri', false),
    _src('src_bri', 'id.co.bri.brimo', 'BRImo', 'grp_bri', 'acc_bri', false),
    _src('src_bni', 'id.bni.wondr', 'wondr by BNI', 'grp_bni', 'acc_bni', false),
    _src('src_seabank', 'id.co.bankbkemobile.digitalbank', 'SeaBank', 'grp_seabank', 'acc_seabank', false),
    _src('src_gopay', 'com.gojek.gopay', 'GoPay', 'grp_gopay', 'acc_gopay', true),
    _src('src_ovo', 'ovo.id', 'OVO', 'grp_ovo', 'acc_ovo', true),
    _src('src_dana', 'id.dana', 'DANA', 'grp_dana', 'acc_dana', false),
    _src('src_shopee', 'com.shopee.id', 'ShopeePay / SPayLater', 'grp_shopee', 'acc_spay', true),
  ];

  static List<CategoryModel> categories() => const <CategoryModel>[
    CategoryModel(id: 'cat_food', name: 'Food & Drink', kind: CategoryKind.expense, iconKey: 'utensils', colorHex: '#FDE047', isSystemDefault: false, isArchived: false, sortOrder: 1),
    CategoryModel(id: 'cat_transport', name: 'Transport', kind: CategoryKind.expense, iconKey: 'car', colorHex: '#2DF0B5', isSystemDefault: false, isArchived: false, sortOrder: 2),
    CategoryModel(id: 'cat_bills', name: 'Bills & Subscriptions', kind: CategoryKind.expense, iconKey: 'zap', colorHex: '#38B6FF', isSystemDefault: false, isArchived: false, sortOrder: 3),
    CategoryModel(id: 'cat_shopping', name: 'Shopping', kind: CategoryKind.expense, iconKey: 'shopping-bag', colorHex: '#FFA94D', isSystemDefault: false, isArchived: false, sortOrder: 4),
    CategoryModel(id: 'cat_health', name: 'Health', kind: CategoryKind.expense, iconKey: 'heart-pulse', colorHex: '#C09BFF', isSystemDefault: false, isArchived: false, sortOrder: 5),
    CategoryModel(id: 'cat_other', name: 'Other', kind: CategoryKind.expense, iconKey: 'tag', colorHex: '#94A3B8', isSystemDefault: true, isArchived: false, sortOrder: 99),
    CategoryModel(id: 'cat_salary', name: 'Salary & Bonus', kind: CategoryKind.income, iconKey: 'briefcase', colorHex: '#2DF0B5', isSystemDefault: false, isArchived: false, sortOrder: 1),
    CategoryModel(id: 'cat_refund', name: 'Refund & Cashback', kind: CategoryKind.income, iconKey: 'rotate-ccw', colorHex: '#38B6FF', isSystemDefault: false, isArchived: false, sortOrder: 2),
    CategoryModel(id: 'cat_income_other', name: 'Other', kind: CategoryKind.income, iconKey: 'tag', colorHex: '#94A3B8', isSystemDefault: true, isArchived: false, sortOrder: 99),
  ];

  static AccountGroupModel _grp(
    String id, String name, AccountGroupType type, String icon, String hex, int order,
  ) => AccountGroupModel(
    id: id, name: name, groupType: type, iconKey: icon, colorHex: hex,
    isArchived: false, sortOrder: order, createdAt: _seedTime, updatedAt: _seedTime,
  );

  static AccountModel _acc(
    String id, String grpId, String name, List<String> subAliases,
    List<String> ownerAliases, bool isDef,
  ) => AccountModel(
    id: id, accountGroupId: grpId, name: name, subAccountAliases: subAliases,
    ownerAliases: ownerAliases, isDefaultInGroup: isDef, isArchived: false,
    createdAt: _seedTime, updatedAt: _seedTime,
  );

  static NotificationSourceModel _src(
    String id, String pkg, String label, String grpId, String defAcc, bool enabled,
  ) => NotificationSourceModel(
    id: id, packageName: pkg, appLabel: label, accountGroupId: grpId,
    defaultAccountId: defAcc, isEnabled: enabled, updatedAt: _seedTime,
  );
}
