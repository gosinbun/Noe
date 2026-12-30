import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/repositories/settings_and_rules_repository.dart';

/// Production Drift `CategoryRepository` protecting `isSystemDefault = true` (`Other`).
final class DriftCategoryRepository implements CategoryRepository {
  const DriftCategoryRepository(this._db);

  final NoeDatabase _db;

  @override
  Future<ApiResult<List<CategoryModel>>> fetchCategories({
    CategoryKind? kind,
    bool includeArchived = false,
  }) async {
    try {
      final query = _db.select(_db.categoriesTable)
        ..orderBy(<OrderingTerm Function(CategoriesTable)>[
          (t) => OrderingTerm.asc(t.sortOrder),
        ]);
      if (!includeArchived) query.where((t) => t.isArchived.equals(false));
      if (kind != null) query.where((t) => t.kind.equals(kind.name));
      final rows = await query.get();
      return ApiResult.ok(rows.map(NoeDbMappers.toCategory).toList());
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to load categories.',
        code: 'DB_READ_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<CategoryModel>> saveCategory({
    String? existingId,
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required String colorHex,
  }) async {
    final trimmed = name.trim();
    if (trimmed.length < 2) {
      return ApiResult.fail(
        message: 'Category name must be at least 2 characters.',
        code: 'INVALID_CATEGORY_NAME',
      );
    }
    try {
      if (existingId != null) {
        final existing = await (_db.select(_db.categoriesTable)
              ..where((t) => t.id.equals(existingId)))
            .getSingleOrNull();
        if (existing == null) {
          return ApiResult.fail(message: 'Category not found.', code: 'CAT_NOT_FOUND');
        }
        await (_db.update(_db.categoriesTable)..where((t) => t.id.equals(existingId))).write(
          CategoriesTableCompanion(
            name: Value<String>(trimmed),
            iconKey: Value<String>(iconKey),
            colorHex: Value<String>(colorHex),
          ),
        );
        return ApiResult.ok(
          NoeDbMappers.toCategory(existing).copyWith(
            name: trimmed,
            iconKey: iconKey,
            colorHex: colorHex,
          ),
          message: 'Category updated.',
        );
      }
      final all = await _db.select(_db.categoriesTable).get();
      final id = 'cat_${DateTime.now().millisecondsSinceEpoch}';
      final order = all.length + 1;
      await _db.into(_db.categoriesTable).insert(
        CategoriesTableCompanion.insert(
          id: id,
          name: trimmed,
          kind: kind.name,
          iconKey: Value<String>(iconKey),
          colorHex: Value<String>(colorHex),
          isSystemDefault: const Value<bool>(false),
          isArchived: const Value<bool>(false),
          sortOrder: Value<int>(order),
        ),
      );
      return ApiResult.ok(
        CategoryModel(
          id: id,
          name: trimmed,
          kind: kind,
          iconKey: iconKey,
          colorHex: colorHex,
          isSystemDefault: false,
          isArchived: false,
          sortOrder: order,
        ),
        message: 'Category "$trimmed" added.',
      );
    } catch (_) {
      return ApiResult.fail(
        message: 'Could not save category (duplicate name may exist).',
        code: 'DB_WRITE_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<void>> archiveCategory(String categoryId) async {
    try {
      final row = await (_db.select(_db.categoriesTable)
            ..where((t) => t.id.equals(categoryId)))
          .getSingleOrNull();
      if (row == null) {
        return ApiResult.fail(message: 'Category not found.', code: 'CAT_NOT_FOUND');
      }
      if (row.isSystemDefault) {
        return ApiResult.fail(
          message: 'Default system category (Other) cannot be archived.',
          code: 'SYSTEM_CATEGORY_PROTECTED',
        );
      }
      await (_db.update(_db.categoriesTable)..where((t) => t.id.equals(categoryId))).write(
        const CategoriesTableCompanion(isArchived: Value<bool>(true)),
      );
      return ApiResult.ok(null, message: 'Category archived.');
    } catch (_) {
      return ApiResult.fail(message: 'Failed to archive category.', code: 'DB_WRITE_ERROR');
    }
  }
}
