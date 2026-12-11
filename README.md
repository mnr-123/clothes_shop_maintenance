# Clothes Shop Maintenance System

A Flutter mobile application that helps clothing shop owners and staff manage products, stock, sales and maintenance work from one phone. Data is stored locally in a SQLite database, so the app works without internet.

| | |
|---|---|
| **Student** | Monwar Ahmed Minar |
| **Student ID** | 241-134-024 |
| **University** | Metropolitan University |
| **Department** | BSc in Software Engineering |
| **Version** | 3.0.0 (final) |
| **Platform** | Android |

## Features

- **Authentication:** register, login, stay signed in, log out, change password. Passwords are stored as a salted hash.
- **Product management:** add, edit, delete, search, filter by category, product details.
- **Category management:** add, edit, delete (a category with products cannot be deleted).
- **Inventory:** stock levels, add or remove stock, full stock history, low stock alerts.
- **Sales:** create bills with a cart, paid or pending payment, invoice list with search and filter, invoice details, copy invoice text.
- **Maintenance records:** repairs, cleaning and restocking tasks, mark done, delete.
- **Dashboard:** today's sales, 7-day chart, product and stock totals, low stock, recent activities.
- **Reports:** sales by period (today, 7 days, 30 days), best sellers, sales by category, stock value, maintenance summary.
- **Shop settings:** shop name and low stock limit.

## Technology

Flutter 3.50 (stable) · Dart · Material Design 3 · Provider · SQLite (`sqflite`) · `crypto`

## Project structure

```
lib/
  core/          constants, theme, helper functions (formatters, validators)
  models/        data classes (Product, Sale, Category ...)
  database/      SQLite setup and starter data
  repositories/  all SQL code
  providers/     Provider state management
  widgets/       reusable widgets
  screens/       the app screens, one folder per area
test/            automated tests
docs/            user guide, code notes, test cases
```

## Run the project

1. Install Flutter and Android Studio and enable USB debugging on an Android phone.
2. Open the project folder in Android Studio.
3. In the Terminal run: `flutter pub get`
4. Select your phone and press Run.

## Run the automated tests

```
flutter test
```

## Build the APK

```
flutter build apk --release
```

The file is created at `build\app\outputs\flutter-apk\app-release.apk`.

## Documentation

- [User guide](docs/USER_GUIDE.md)
- [Code notes](docs/CODE_NOTES.md)
- [Test cases](docs/TEST_CASES.md)

## Known limitations

- Data is stored on one phone only (no cloud sync, no backup export).
- Product photos, invoice printing/PDF and discounts or tax are not included.
- There is no password reset by email. A signed-in user can change their own password.
