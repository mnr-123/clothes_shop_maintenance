import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/maintenance_record.dart';
import '../repositories/maintenance_repository.dart';

/// Holds the maintenance records (repairs, cleaning, restocking tasks).
class MaintenanceProvider extends ChangeNotifier {
  MaintenanceProvider(this._repository);

  final MaintenanceRepository _repository;

  List<MaintenanceRecord> _records = [];
  bool isLoading = true;

  List<MaintenanceRecord> get records => _records;

  int get pendingCount => _records.where((r) => !r.isDone).length;

  Future<void> load() async {
    try {
      _records = await _repository.getAll();
    } catch (e) {
      debugPrint('Could not load maintenance records: $e');
    }
    isLoading = false;
    notifyListeners();
  }

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      await load();
      return null;
    } catch (e) {
      debugPrint('Maintenance action failed: $e');
      return friendlyError(e);
    }
  }

  Future<String?> add(MaintenanceRecord record) {
    return _run(() => _repository.insert(record));
  }

  Future<String?> setDone(MaintenanceRecord record, bool isDone) {
    return _run(() => _repository.setDone(record.id!, isDone));
  }

  Future<String?> delete(MaintenanceRecord record) {
    return _run(() => _repository.delete(record.id!));
  }
}
