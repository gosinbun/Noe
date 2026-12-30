import 'package:drift/drift.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/data/stubs/stub_seed_accounts.dart';

/// Idempotent preset seeder for fresh `noe_main.db` installs (0 dummy transactions).
final class NoePresetSeeder {
  const NoePresetSeeder._();

  static const int currentPresetVersion = 1;

  static Future<void> seedIfNeeded(NoeDatabase db) async {
    final existing = await (db.select(db.appSettingsTable)
          ..where((t) => t.key.equals('preset_seed_version')))
        .getSingleOrNull();
    final seededVer = int.tryParse(existing?.value ?? '') ?? 0;
    if (seededVer >= currentPresetVersion) return;

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await db.transaction(() async {
      await _seedGroupsAndAccounts(db, nowMs);
      await _seedSourcesAndCategories(db, nowMs);
      await _seedDefaultParserRules(db, nowMs);
      await _seedDefaultSettings(db, nowMs);
    });
  }

  static Future<void> _seedGroupsAndAccounts(NoeDatabase db, int nowMs) async {
    for (final g in StubSeedAccounts.accountGroups()) {
      await db.into(db.accountGroupsTable).insertOnConflictUpdate(
        AccountGroupsTableCompanion.insert(
          id: g.id,
          name: g.name,
          groupType: g.groupType.name,
          iconKey: Value<String>(g.iconKey),
          colorHex: g.colorHex,
          isArchived: Value<bool>(g.isArchived),
          sortOrder: Value<int>(g.sortOrder),
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
      );
    }
    for (final a in StubSeedAccounts.accounts()) {
      await db.into(db.accountsTable).insertOnConflictUpdate(
        AccountsTableCompanion.insert(
          id: a.id,
          accountGroupId: a.accountGroupId,
          name: a.name,
          subAccountAliases: Value<String>(a.subAccountAliases.join(',')),
          ownerAliases: Value<String>(a.ownerAliases.join(',')),
          isDefaultInGroup: Value<bool>(a.isDefaultInGroup),
          isArchived: Value<bool>(a.isArchived),
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
      );
    }
  }

  static Future<void> _seedSourcesAndCategories(
    NoeDatabase db,
    int nowMs,
  ) async {
    for (final s in StubSeedAccounts.sources()) {
      await db.into(db.notificationSourcesTable).insert(
        NotificationSourcesTableCompanion.insert(
          id: s.id,
          packageName: s.packageName,
          appLabel: s.appLabel,
          accountGroupId: s.accountGroupId,
          defaultAccountId: s.defaultAccountId,
          isEnabled: Value<bool>(s.isEnabled),
          updatedAt: nowMs,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
    for (final c in StubSeedAccounts.categories()) {
      await db.into(db.categoriesTable).insert(
        CategoriesTableCompanion.insert(
          id: c.id,
          name: c.name,
          kind: c.kind.name,
          iconKey: Value<String>(c.iconKey),
          colorHex: Value<String>(c.colorHex),
          isSystemDefault: Value<bool>(c.isSystemDefault),
          isArchived: Value<bool>(c.isArchived),
          sortOrder: Value<int>(c.sortOrder),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  static Future<void> _seedDefaultParserRules(NoeDatabase db, int nowMs) async {
    const rp = r'rp\.?\s?([\d.,]+)';
    const fx = r'(USD|SGD|EUR|GBP|JPY|AUD|MYR)\s?([\d.,]+)';
    const merch = r'(?:di|at|ke|to|dari)\s+([^\n.,]+)';
    final rules = <ParserRulesTableCompanion>[
      _rule('rule_shopee_promo', 'src_shopee', 'Shopee Promo & Shipping Filter', 'ignore_promo', r'(flash sale|voucher|cashback|paket.*dikirim|diskon|discount|gratis ongkir|koin|promo|koin shopee)', 1, nowMs),
      _rule('rule_shopee_spaylater', 'src_shopee', 'SPayLater Payment', 'expense', r'(spaylater|tagihan|pembayaran|bayar)', 8, nowMs, targetAcc: 'acc_spaylater', amount: rp, merch: merch),
      _rule('rule_shopee_pay', 'src_shopee', 'ShopeePay Payment', 'expense', r'(shopeepay|pembayaran|berhasil|bayar|qris)', 10, nowMs, targetAcc: 'acc_spay', amount: rp, merch: merch),
      _rule('rule_jago_income', 'src_jago', 'Bank Jago Incoming Money', 'income', r'(uang masuk|diterima|menerima|top.?up berhasil|incoming)', 6, nowMs, amount: rp, merch: merch, pocket: r'(?:kantong|pocket)\s+([a-z0-9 ]+)'),
      _rule('rule_jago_transfer', 'src_jago', 'Bank Jago Own Transfer', 'transfer', r'(pindah kantong|transfer ke kantong|top.?up\s+(?:gopay|ovo|dana|shopeepay))', 5, nowMs, amount: rp, merch: merch, pocket: r'(?:kantong|pocket)\s+([a-z0-9 ]+)'),
      _rule('rule_jago_expense', 'src_jago', 'Bank Jago QRIS / Debit / FX', 'expense', r'(qris|bayar|transaksi|debit|payment|pembayaran|kirim uang)', 10, nowMs, amount: rp, fx: fx, merch: merch, pocket: r'(?:kantong|pocket)\s+([a-z0-9 ]+)'),
      _rule('rule_bca_transfer', 'src_bca', 'BCA Mobile Own Transfer', 'transfer', r'(transfer|top.?up).*(jago|gopay|ovo|dana|shopeepay)', 5, nowMs, amount: rp, merch: merch),
      _rule('rule_bca_income', 'src_bca', 'BCA Mobile Incoming', 'income', r'(uang masuk|kredit|diterima|transfer masuk)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_bca_expense', 'src_bca', 'BCA Mobile Debit / QRIS', 'expense', r'(qris|debit|pembayaran|bayar|transaksi|berhasil)', 10, nowMs, amount: rp, fx: fx, merch: merch),
      _rule('rule_mybca_income', 'src_mybca', 'myBCA Incoming', 'income', r'(uang masuk|kredit|diterima|transfer masuk)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_mybca_expense', 'src_mybca', 'myBCA Debit / QRIS / FX', 'expense', r'(qris|debit|pembayaran|bayar|transaksi|transfer)', 10, nowMs, amount: rp, fx: fx, merch: merch),
      _rule('rule_gopay_income', 'src_gopay', 'GoPay Incoming / Top-Up', 'income', r'(top.?up|diterima|uang masuk|refund|cashback masuk)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_gopay_expense', 'src_gopay', 'GoPay Payment / QRIS', 'expense', r'(pembayaran|berhasil|bayar|payment|qris|transaksi)', 10, nowMs, amount: rp, merch: merch),
      _rule('rule_ovo_income', 'src_ovo', 'OVO Incoming / Top-Up', 'income', r'(top.?up|diterima|uang masuk)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_ovo_expense', 'src_ovo', 'OVO Payment / QRIS', 'expense', r'(pembayaran|berhasil|bayar|qris|transaksi)', 10, nowMs, amount: rp, merch: merch),
      _rule('rule_dana_income', 'src_dana', 'DANA Incoming / Top-Up', 'income', r'(isi saldo|diterima|uang masuk|top.?up)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_dana_expense', 'src_dana', 'DANA Payment / QRIS', 'expense', r'(pembayaran|berhasil|bayar|qris|kirim uang)', 10, nowMs, amount: rp, merch: merch),
      _rule('rule_mandiri_income', 'src_mandiri', "Livin' Mandiri Incoming", 'income', r'(uang masuk|diterima|transfer masuk|kredit)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_mandiri_expense', 'src_mandiri', "Livin' Mandiri Payment / QRIS", 'expense', r'(qris|debit|pembayaran|bayar|transaksi|transfer)', 10, nowMs, amount: rp, fx: fx, merch: merch),
      _rule('rule_bri_income', 'src_bri', 'BRImo Incoming', 'income', r'(uang masuk|diterima|transfer masuk|kredit)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_bri_expense', 'src_bri', 'BRImo Payment / QRIS', 'expense', r'(qris|debit|pembayaran|bayar|transaksi|transfer)', 10, nowMs, amount: rp, fx: fx, merch: merch),
      _rule('rule_bni_income', 'src_bni', 'wondr by BNI Incoming', 'income', r'(uang masuk|diterima|transfer masuk|kredit)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_bni_expense', 'src_bni', 'wondr by BNI Payment / QRIS', 'expense', r'(qris|debit|pembayaran|bayar|transaksi|transfer)', 10, nowMs, amount: rp, fx: fx, merch: merch),
      _rule('rule_seabank_income', 'src_seabank', 'SeaBank Incoming', 'income', r'(uang masuk|diterima|transfer masuk|bunga)', 7, nowMs, amount: rp, merch: merch),
      _rule('rule_seabank_expense', 'src_seabank', 'SeaBank Payment / QRIS', 'expense', r'(qris|pembayaran|bayar|transaksi|transfer keluar)', 10, nowMs, amount: rp, merch: merch),
    ];
    for (final r in rules) {
      await db.into(db.parserRulesTable).insert(r, mode: InsertMode.insertOrIgnore);
    }
  }

  static ParserRulesTableCompanion _rule(
    String id,
    String sourceId,
    String name,
    String direction,
    String bodyPattern,
    int priority,
    int nowMs, {
    String? targetAcc,
    String? amount,
    String? fx,
    String? merch,
    String? pocket,
  }) => ParserRulesTableCompanion.insert(
    id: id,
    sourceId: sourceId,
    targetAccountId: Value<String?>(targetAcc),
    ruleName: name,
    direction: direction,
    matchBodyPattern: bodyPattern,
    amountRegex: Value<String?>(amount),
    currencyRegex: Value<String?>(fx),
    merchantRegex: Value<String?>(merch),
    pocketRegex: Value<String?>(pocket),
    priority: Value<int>(priority),
    isActive: const Value<bool>(true),
    isCustom: const Value<bool>(false),
    updatedAt: nowMs,
  );

  static Future<void> _seedDefaultSettings(NoeDatabase db, int nowMs) async {
    const defaults = <String, String>{
      'large_amount_threshold_idr': '500000',
      'biometric_lock_enabled': 'true',
      'global_owner_aliases_json': '[]',
      'onboarding_completed': 'false',
      'preset_seed_version': '$currentPresetVersion',
    };
    for (final entry in defaults.entries) {
      await db.into(db.appSettingsTable).insert(
        AppSettingsTableCompanion.insert(
          key: entry.key,
          value: entry.value,
          updatedAt: nowMs,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }
}
