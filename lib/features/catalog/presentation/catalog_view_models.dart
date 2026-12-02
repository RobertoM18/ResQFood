import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../../core/errors/app_failure.dart';
import '../domain/catalog.dart';

enum CatalogStatus { loading, ready, empty, error }

enum CatalogKind { offers, products, establishments }

class CatalogListViewModel extends ChangeNotifier {
  CatalogListViewModel(
    this.repository,
    this.kind, {
    this.establishmentId,
    this.productId,
  });
  final CatalogRepository repository;
  final CatalogKind kind;
  final String? establishmentId, productId;
  CatalogStatus status = CatalogStatus.loading;
  List<Object> items = const [];
  List<Category> categories = const [];
  AppFailure? failure;
  String search = '';
  String? categoryId;
  int offset = 0;
  bool hasMore = false;
  bool _disposed = false;
  int _revision = 0;
  Timer? _debounce;
  Future<void> load() async {
    if (_disposed) return;
    _debounce?.cancel();
    final revision = ++_revision;
    status = CatalogStatus.loading;
    items = const [];
    failure = null;
    hasMore = false;
    notifyListeners();
    try {
      final filter = CatalogFilter(
        search: search,
        categoryId: categoryId,
        establishmentId: establishmentId,
        productId: productId,
        offset: offset,
      );
      final Future<CatalogPage<Object>> request = switch (kind) {
        CatalogKind.offers => repository.offers(filter),
        CatalogKind.products => repository.products(filter),
        CatalogKind.establishments => repository.establishments(filter),
      };
      final result = await Future.wait<Object>([
        request,
        if (kind != CatalogKind.establishments) repository.categories(),
      ]);
      if (_disposed || revision != _revision) return;
      final page = result.first as CatalogPage<Object>;
      items = page.items;
      hasMore = page.hasMore;
      if (result.length > 1) categories = result[1] as List<Category>;
      if (categoryId != null && !categories.any((c) => c.id == categoryId)) {
        categoryId = null;
        offset = 0;
        await load();
        return;
      }
      status = items.isEmpty ? CatalogStatus.empty : CatalogStatus.ready;
    } catch (error) {
      if (_disposed || revision != _revision) return;
      failure = AppFailure.from(error);
      status = CatalogStatus.error;
    }
    if (!_disposed && revision == _revision) notifyListeners();
  }

  void setSearch(String value) {
    search = value;
    offset = 0;
    // Invalidate in-flight work immediately, even before the debounce fires.
    _revision++;
    _debounce?.cancel();
    items = const [];
    status = CatalogStatus.loading;
    notifyListeners();
    _debounce = Timer(const Duration(milliseconds: 350), load);
  }

  Future<void> setCategory(String? id) {
    categoryId = id;
    offset = 0;
    return load();
  }

  Future<void> next() {
    if (!hasMore || status == CatalogStatus.loading) return Future.value();
    offset += CatalogFilter.pageSize;
    return load();
  }

  Future<void> previous() {
    if (offset == 0 || status == CatalogStatus.loading) return Future.value();
    offset -= CatalogFilter.pageSize;
    return load();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    _debounce?.cancel();
    super.dispose();
  }
}

class CatalogDetailViewModel<T> extends ChangeNotifier {
  CatalogDetailViewModel(this.fetch);
  final Future<T?> Function() fetch;
  T? data;
  CatalogStatus status = CatalogStatus.loading;
  AppFailure? failure;
  bool _disposed = false;
  int _revision = 0;
  Future<void> load() async {
    if (_disposed) return;
    final revision = ++_revision;
    data = null;
    failure = null;
    status = CatalogStatus.loading;
    notifyListeners();
    try {
      final result = await fetch();
      if (_disposed || revision != _revision) return;
      data = result;
      status = result == null ? CatalogStatus.empty : CatalogStatus.ready;
    } catch (error) {
      if (_disposed || revision != _revision) return;
      failure = AppFailure.from(error);
      status = CatalogStatus.error;
    }
    if (!_disposed && revision == _revision) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    super.dispose();
  }
}
