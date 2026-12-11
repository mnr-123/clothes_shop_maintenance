import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/app_exception.dart';
import '../repositories/settings_repository.dart';

/// Holds the shop settings: the shop name and the low stock limit.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._repository);

  final SettingsRepository _repository;

  static const String _nameKey = 'shop_name';
  static const String _limitKey = 'low_stock_limit';

  String shopName = AppConstants.defaultShopName;
  int lowStockLimit = AppConstants.defaultLowStockLimit;

  Future<void> load() async {
    try {
      final String? name = await _repository.get(_nameKey);
      final String? limit = await _repository.get(_limitKey);
      if (name != null && name.trim().isNotEmpty) shopName = name;
      if (limit != null) {
        lowStockLimit = int.tryParse(limit) ?? AppConstants.defaultLowStockLimit;
      }
    } catch (e) {
      debugPrint('Could not load settings: $e');
    }
    AppConstants.lowStockLimit = lowStockLimit;
    notifyListeners();
  }

  /// Returns null on success, or an error message.
  Future<String?> save({
    required String shopName,
    required int lowStockLimit,
  }) async {
    try {
      await _repository.set(_nameKey, shopName.trim());
      await _repository.set(_limitKey, '$lowStockLimit');
      this.shopName = shopName.trim();
      this.lowStockLimit = lowStockLimit;
      AppConstants.lowStockLimit = lowStockLimit;
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('Could not save settings: $e');
      return friendlyError(e);
    }
  }
}
