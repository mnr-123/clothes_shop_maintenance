/// Fixed values that are used in many places in the app.
class AppConstants {
  AppConstants._();

  static const String appName = 'Clothes Shop Maintenance';

  /// The shop name shown until the owner changes it in Shop settings.
  static const String defaultShopName = 'Minar Fashion House';

  /// Name of the SQLite database file stored on the phone.
  static const String databaseName = 'clothes_shop.db';

  /// Change this one value if you want a different currency symbol.
  /// If the symbol shows as a box on your phone, use 'Tk' instead.
  static const String currencySymbol = '৳';

  static const int defaultLowStockLimit = 10;

  /// A product with this many units or fewer is treated as "low stock".
  /// This value is NOT final: SettingsProvider changes it when the owner
  /// edits Shop settings. It lives here so that Product can read it
  /// without needing a provider.
  static int lowStockLimit = defaultLowStockLimit;

  static const double pagePadding = 20;
}
