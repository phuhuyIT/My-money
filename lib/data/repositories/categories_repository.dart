import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import '../models/ledger_models.dart';

class CategoriesRepository {
  CategoriesRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  Stream<List<MoneyCategory>> watchAllCategories({
    bool includeArchived = false,
  }) {
    final query = _db.select(_db.categories)
      ..orderBy([
        (t) => OrderingTerm(expression: t.sortOrder),
        (t) => OrderingTerm(expression: t.nameEn),
      ]);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    return query.watch();
  }

  Future<List<MoneyCategory>> getAllCategories({
    bool includeArchived = false,
  }) {
    final query = _db.select(_db.categories)
      ..orderBy([
        (t) => OrderingTerm(expression: t.sortOrder),
        (t) => OrderingTerm(expression: t.nameEn),
      ]);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    return query.get();
  }

  Stream<List<CategoryNode>> watchCategoryTree(
    String type, {
    bool includeArchived = false,
  }) {
    return watchAllCategories(includeArchived: includeArchived).map((all) {
      final filtered = all.where((c) => c.type == type).toList();
      final parents = filtered.where((c) => c.parentId == null).toList();
      final childrenByParent = <String, List<MoneyCategory>>{};
      for (final c in filtered) {
        final pid = c.parentId;
        if (pid != null) {
          childrenByParent.putIfAbsent(pid, () => []).add(c);
        }
      }
      return parents
          .map(
            (parent) => CategoryNode(
              category: parent,
              children: childrenByParent[parent.id] ?? const [],
            ),
          )
          .toList();
    });
  }

  Future<String> createCategory({
    String? parentId,
    required String type,
    required String nameEn,
    required String nameVi,
    String iconKey = 'category',
    int colorValue = 0xFF64748B,
    int? sortOrder,
  }) async {
    if (type != TransactionType.expense && type != TransactionType.income) {
      throw ArgumentError.value(type, 'type', 'Category type must be expense or income.');
    }
    final trimmedEn = nameEn.trim();
    final trimmedVi = nameVi.trim();
    if (trimmedEn.isEmpty || trimmedVi.isEmpty) {
      throw ArgumentError('Category EN and VI names cannot be empty.');
    }

    if (parentId != null) {
      final parent = await (_db.select(_db.categories)
            ..where((t) => t.id.equals(parentId)))
          .getSingleOrNull();
      if (parent == null) {
        throw StateError('Parent category $parentId not found.');
      }
      if (parent.parentId != null) {
        throw StateError('Only 2-level categories are allowed.');
      }
      if (parent.type != type) {
        throw ArgumentError('Subcategory type must match parent category type.');
      }
    }

    final id = _uuid.v4();
    final effectiveSort = sortOrder ?? await _nextSortOrder();
    await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            id: id,
            parentId: Value(parentId),
            type: type,
            nameEn: trimmedEn,
            nameVi: trimmedVi,
            iconKey: Value(iconKey),
            colorValue: Value(colorValue),
            sortOrder: Value(effectiveSort),
          ),
        );
    return id;
  }

  Future<int> _nextSortOrder() async {
    final existing = await _db.select(_db.categories).get();
    var maxSort = 0;
    for (final c in existing) {
      if (c.sortOrder > maxSort) maxSort = c.sortOrder;
    }
    return maxSort + 1;
  }

  Future<void> updateCategory({
    required String id,
    required String nameEn,
    required String nameVi,
    required String iconKey,
    required int colorValue,
    int? sortOrder,
  }) async {
    final trimmedEn = nameEn.trim();
    final trimmedVi = nameVi.trim();
    if (trimmedEn.isEmpty || trimmedVi.isEmpty) {
      throw ArgumentError('Category EN and VI names cannot be empty.');
    }

    await (_db.update(_db.categories)..where((t) => t.id.equals(id))).write(
      CategoriesCompanion(
        nameEn: Value(trimmedEn),
        nameVi: Value(trimmedVi),
        iconKey: Value(iconKey),
        colorValue: Value(colorValue),
        sortOrder: sortOrder != null ? Value(sortOrder) : const Value.absent(),
      ),
    );
  }

  Future<void> archiveCategory(String id, {bool archived = true}) async {
    await _db.transaction(() async {
      await (_db.update(_db.categories)..where((t) => t.id.equals(id))).write(
        CategoriesCompanion(isArchived: Value(archived)),
      );
      if (archived) {
        await (_db.update(_db.categories)
              ..where((t) => t.parentId.equals(id)))
            .write(const CategoriesCompanion(isArchived: Value(true)));
      }
    });
  }
}
