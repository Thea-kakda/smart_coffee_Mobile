import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../session/domain/auth_failure.dart';
import '../domain/store_models.dart';
import '../domain/store_repository.dart';
import 'selected_store_storage.dart';

/// Holds the active customer-selected store and tracks a monotonic epoch
/// so in-flight catalog requests from a previous store can be invalidated.
final class SelectedStoreContext extends ChangeNotifier {
  SelectedStoreContext({SelectedStoreStorage? storage}) : _storage = storage;

  final SelectedStoreStorage? _storage;
  StoreResponse? _selectedStore;
  int _selectionEpoch = 0;
  int _restoreGeneration = 0;
  bool _restoreAttempted = false;
  Future<void>? _restoreFlight;

  StoreResponse? get selectedStore => _selectedStore;
  String? get selectedStoreId => _selectedStore?.storeId;
  int get selectionEpoch => _selectionEpoch;
  bool get hasSelectedStore => _selectedStore != null;

  Future<void> restoreSelectedStore(StoreRepository repository) {
    if (_restoreAttempted) return Future<void>.value();
    final current = _restoreFlight;
    if (current != null) return current;
    final flight = _performRestore(repository);
    _restoreFlight = flight;
    return flight.whenComplete(() {
      if (identical(_restoreFlight, flight)) _restoreFlight = null;
    });
  }

  Future<void> _performRestore(StoreRepository repository) async {
    final generation = _restoreGeneration;
    final storage = _storage;
    if (storage == null) {
      _restoreAttempted = true;
      return;
    }
    if (_selectedStore != null) {
      _restoreAttempted = true;
      return;
    }

    String? storeId;
    try {
      storeId = await storage.readSelectedStoreId();
    } catch (_) {
      storeId = null;
    }
    if (generation != _restoreGeneration) return;
    if (storeId == null || storeId.isEmpty) {
      _restoreAttempted = true;
      return;
    }

    try {
      final store = await repository.getStore(storeId);
      if (generation != _restoreGeneration) return;
      if (!store.active) {
        _restoreAttempted = true;
        await _clearPersistedStoreId();
        return;
      }
      _selectedStore = store;
      _selectionEpoch += 1;
      _restoreAttempted = true;
      notifyListeners();
    } on AuthFailure catch (failure) {
      if (generation != _restoreGeneration) return;
      if (failure.statusCode == 404) {
        _restoreAttempted = true;
        await _clearPersistedStoreId();
        return;
      }
      rethrow;
    } catch (_) {
      if (generation != _restoreGeneration) return;
      rethrow;
    }
  }

  void selectStore(StoreResponse store) {
    _restoreGeneration += 1;
    _restoreAttempted = true;
    _restoreFlight = null;
    if (_selectedStore?.storeId == store.storeId) {
      _selectedStore = store;
      notifyListeners();
      return;
    }
    _selectedStore = store;
    _selectionEpoch += 1;
    unawaited(_persistSelectedStoreId(store.storeId));
    notifyListeners();
  }

  void clearStore() {
    _restoreGeneration += 1;
    _restoreAttempted = true;
    _restoreFlight = null;
    final hadStore = _selectedStore != null;
    if (hadStore) {
      _selectedStore = null;
      _selectionEpoch += 1;
    }
    unawaited(_clearPersistedStoreId());
    if (hadStore) notifyListeners();
  }

  void resetForAccountChange() {
    _restoreGeneration += 1;
    _restoreAttempted = false;
    _restoreFlight = null;
    final hadStore = _selectedStore != null;
    if (hadStore) {
      _selectedStore = null;
      _selectionEpoch += 1;
    }
    unawaited(_clearPersistedStoreId());
    if (hadStore) notifyListeners();
  }

  Future<void> _persistSelectedStoreId(String storeId) async {
    final storage = _storage;
    if (storage == null) return;
    try {
      await storage.writeSelectedStoreId(storeId);
    } catch (_) {
      // Selection remains usable for this process if local persistence fails.
    }
  }

  Future<void> _clearPersistedStoreId() async {
    final storage = _storage;
    if (storage == null) return;
    try {
      await storage.clearSelectedStoreId();
    } catch (_) {
      // Local cleanup failure must not break the customer UI.
    }
  }
}
