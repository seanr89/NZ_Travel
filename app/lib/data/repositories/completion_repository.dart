import '../services/completion_storage_service.dart';

class CompletionRepository {
  CompletionRepository({required this._storageService});

  final CompletionStorageService _storageService;

  Future<Set<String>> loadCompletedIds() {
    return _storageService.loadCompletedIds();
  }

  Future<void> saveCompletedIds(Set<String> ids) {
    return _storageService.saveCompletedIds(ids);
  }

  Future<void> clearAll() {
    return _storageService.saveCompletedIds(const <String>{});
  }
}
