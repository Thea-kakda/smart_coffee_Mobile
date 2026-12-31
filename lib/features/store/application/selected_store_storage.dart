abstract interface class SelectedStoreStorage {
  Future<String?> readSelectedStoreId();

  Future<void> writeSelectedStoreId(String storeId);

  Future<void> clearSelectedStoreId();
}
