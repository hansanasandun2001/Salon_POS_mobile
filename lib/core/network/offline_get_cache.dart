/// Last good answer of a GET, for reading lists without internet
/// (docs/OFFLINE_SYNC.md §6). Errors inside never break a request.
abstract interface class OfflineGetCache {
  Future<void> save(String key, Object? data);

  /// The saved answer, or null when there is none.
  Future<Object?> read(String key);
}
