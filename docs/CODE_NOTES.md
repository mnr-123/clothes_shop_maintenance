# Code Notes

These notes explain how the project is built, so that another developer (or an examiner) can understand it quickly.

## 1. Architecture

The app uses four layers. Each layer talks only to the layer below it.

```
Screens          what the user sees (lib/screens, lib/widgets)
   |
Providers        hold the current data; notify screens when it changes (lib/providers)
   |
Repositories     contain all SQL (lib/repositories)
   |
DatabaseHelper   opens the SQLite file and creates tables (lib/database)
```

**Why:** a screen never writes SQL, and a repository never knows about screens. A change to a table affects one repository, not ten screens.

## 2. Folder guide

| Folder | Purpose |
|---|---|
| `lib/core/constants` | Fixed values (app name, currency, low stock limit) |
| `lib/core/theme` | Colours, text styles, Material 3 theme, shared input look |
| `lib/core/utils` | Pure helper code: formatters, validators, password hashing, report and activity builders, invoice text |
| `lib/models` | Data classes. Each one can be built from and saved to a database row |
| `lib/database` | `DatabaseHelper` (tables, migrations) and `SeedData` (starter products) |
| `lib/repositories` | `UserRepository`, `ProductRepository`, `SaleRepository`, `MaintenanceRepository`, `ReportRepository`, `SettingsRepository` |
| `lib/providers` | `AuthProvider`, `ProductProvider`, `SalesProvider`, `MaintenanceProvider`, `ReportProvider`, `SettingsProvider` |
| `lib/widgets` | Reusable widgets (cards, buttons, text fields, badges, charts) |
| `lib/screens` | One folder per feature area |
| `test` | Automated tests |

## 3. Application start

1. `main()` opens the database through `SettingsProvider.load()` so the settings (including the low stock limit) are known before the first screen appears.
2. `MultiProvider` creates the six providers. Most call `load()` immediately.
3. `ClothesShopApp` starts at `AuthGate`.
4. `AuthGate` watches `AuthProvider.status`: loading screen, `LoginScreen` or `MainShell`. Logging in or out changes the status, so the screen changes by itself without manual navigation.

## 4. State management (Provider)

- `context.watch<T>()` rebuilds the widget when `T` changes.
- `context.read<T>()` calls a method without rebuilding (used in button handlers).
- Providers follow one pattern: run the database action, call `load()` again to reread the data, then `notifyListeners()`. The screen therefore always shows exactly what is saved.
- Errors are turned into short messages by `friendlyError()` and returned to the screen as a `String?` (null means success).

## 5. Database

SQLite file `clothes_shop.db`, currently **version 2**.

| Table | Purpose |
|---|---|
| `users` | accounts (email unique, password hash and salt, role) |
| `app_settings` | key/value: signed-in user id, shop name, low stock limit |
| `categories` | name (unique), colour, icon |
| `products` | name, category, price, stock, description, SKU (unique), sizes |
| `stock_movements` | history of every stock change (reason: opening, restock, sale, adjustment) |
| `sales` | invoices |
| `sale_items` | lines of each invoice (name and price are copied at the time of sale) |
| `maintenance_records` | repairs, cleaning, restocking tasks |

**Migrations:** version 1 (Phase 2) had no indexes. Version 2 (Phase 3) adds indexes in `onUpgrade`, so phones that already have data are upgraded without data loss. For a future change, increase `version` and add an `if (oldVersion < 3)` block.

## 6. Important design decisions

1. **Transactions for sales.** `SaleRepository.createSale()` saves the invoice, its items, lowers stock and writes stock history inside one `db.transaction`. If any step fails (for example, not enough stock) nothing is saved.
2. **Stock only changes through `adjustStock` and sales.** The product edit form does not edit stock. This guarantees the stock history is complete.
3. **Invoice items copy name and price.** Editing or deleting a product does not change old invoices.
4. **Password storage.** A random salt is created per user. The password is hashed with SHA-256 repeated 5000 times (`PasswordHasher`). Only salt and hash are stored. For a real product, bcrypt or Argon2 on a server would be better.
5. **Foreign keys are enabled** (`PRAGMA foreign_keys = ON`) and email/SKU/category name are `UNIQUE`. The code also catches unique errors and shows readable messages.
6. **Pure builders for logic.** `ReportBuilder`, `ActivityBuilder` and `InvoiceText` do no database work, so they are tested with plain unit tests.
7. **Trade-off: `AppConstants.lowStockLimit` is a mutable static.** `Product.isLowStock` needs the limit without access to a provider. `SettingsProvider` updates the static when settings load or change. A cleaner (but larger) design would pass the limit into every widget.
8. **Responsive layout.** `ResponsiveBody` limits content width on tablets, and the product grid uses `SliverGridDelegateWithMaxCrossAxisExtent` so it shows more columns on wide screens.

## 7. How to add a new feature (example: "Suppliers")

1. Add a table in `DatabaseHelper._onCreate` and an `onUpgrade` step (`version: 3`).
2. Add a model `Supplier` with `fromMap` and `toMap`.
3. Add `SupplierRepository` with the SQL.
4. Add `SupplierProvider` and register it in `main.dart`.
5. Add the screen and link it from `ProfileScreen`.
6. Add unit tests for the model and any logic.

## 8. Testing

Run `flutter test`. Test files:

| File | Covers |
|---|---|
| `test/utils_test.dart` | formatters, validators, password hashing |
| `test/models_test.dart` | stock status, database mapping, user, maintenance record, sale |
| `test/builders_test.dart` | report builder, activity builder, invoice text |
| `test/widget_test.dart` | login and register validation, reusable widgets |

Features that use the real database (login, products, sales and so on) are tested manually. See `docs/TEST_CASES.md`.

## 9. Known limitations and ideas for the future

- Single device, no cloud sync or backup export
- No product photos
- No PDF or printed invoices
- No discounts, tax or returns
- Password reset by email would need a server
- Dark theme (colours are currently fixed in `AppColors`)
- Repository tests using `sqflite_common_ffi`
