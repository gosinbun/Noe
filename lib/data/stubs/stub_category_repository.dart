import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/repositories/settings_and_rules_repository.dart';

/// Stub Category CRUD v1 protecting default `Other` system category.
final class StubCategoryRepository implements CategoryRepository {
  StubCategoryRepository(this._store);

  final StubDatastore _store;

  @override
  Future<ApiResult<List<CategoryModel>>> fetchCategories({
    CategoryKind? kind,
    bool includeArchived = false,
  }) async {
    final list = _store.categories
        .where((c) => includeArchived || !c.isArchived)
        .where((c) => kind == null || c.kind == kind)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return ApiResult.ok(list);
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
    if (existingId != null) {
      final idx = _store.categories.indexWhere((c) => c.id == existingId);
      if (idx < 0) {
        return ApiResult.fail(message: 'Category not found.', code: 'CAT_NOT_FOUND');
      }
      final updated = _store.categories[idx].copyWith(
        name: trimmed,
        iconKey: iconKey,
        colorHex: colorHex,
      );
      _store.categories[idx] = updated;
      return ApiResult.ok(updated, message: 'Category updated.');
    }
    final created = CategoryModel(
      id: _store.nextId('cat'),
      name: trimmed,
      kind: kind,
      iconKey: iconKey,
      colorHex: colorHex,
      isSystemDefault: false,
      isArchived: false,
      sortOrder: _store.categories.length + 1,
    );
    _store.categories.add(created);
    return ApiResult.ok(created, message: 'Category "$trimmed" added.');
  }

  @override
  Future<ApiResult<void>> archiveCategory(String categoryId) async {
    final idx = _store.categories.indexWhere((c) => c.id == categoryId);
    if (idx < 0) {
      return ApiResult.fail(message: 'Category not found.', code: 'CAT_NOT_FOUND');
    }
    if (_store.categories[idx].isSystemDefault) {
      return ApiResult.fail(
        message: 'Default system category (Other) cannot be archived.',
        code: 'SYSTEM_CATEGORY_PROTECTED',
      );
    }
    _store.categories[idx] = _store.categories[idx].copyWith(isArchived: true);
    return ApiResult.ok(null, message: 'Category archived.');
  }
}
