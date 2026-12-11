# Test Cases

**Project:** Clothes Shop Maintenance System  |  **Student:** Monwar Ahmed Minar (241-134-024)

## 1. Test environment

| Item | Value |
|---|---|
| Device (model) | |
| Android version | |
| Flutter version (`flutter --version`) | |
| App version | 3.0.0+3 |
| Tester | |
| Date | |

## 2. Automated tests

Run `flutter test`. Result: ______ tests passed, ______ failed.

| File | Covers |
|---|---|
| `test/utils_test.dart` | formatters, validators, password hashing |
| `test/models_test.dart` | stock status, database mapping, user, maintenance record, sale |
| `test/builders_test.dart` | report builder, activity builder, invoice text |
| `test/widget_test.dart` | login and register validation, reusable widgets |

## 3. Manual test cases

Write **Pass** or **Fail** in the Result column. Describe every failure in the Defect log (Section 4).

### Authentication

| ID | Test | Steps / input | Expected result | Result |
|---|---|---|---|---|
| TC-01 | Register a new account | Create account, valid details | Message 'Account created', back on Login | |
| TC-02 | Register with an existing email | Same email again | Error: an account with this email already exists | |
| TC-03 | Register with mismatched passwords | Different confirm password | 'Passwords do not match' | |
| TC-04 | Login with correct details | Valid email and password | Dashboard opens | |
| TC-05 | Login with a wrong password | Valid email, wrong password | 'Incorrect email or password.' | |
| TC-06 | Empty login form | Tap Sign in with empty fields | Validation messages under both fields | |
| TC-07 | Show / hide password | Tap the eye icon | Password text appears and hides again | |
| TC-08 | Stay signed in | Close the app completely, reopen | Dashboard opens without login | |
| TC-09 | Log out | Profile > Log out > confirm | Login screen, Back does not return to app | |
| TC-10 | Change password | Profile > Change password with correct current password | 'Password changed'. Login works with the new password | |
| TC-11 | Change password with wrong current password | Wrong current password | 'The current password is incorrect.' | |

### Products

| ID | Test | Steps / input | Expected result | Result |
|---|---|---|---|---|
| TC-12 | Search products | Type part of a name | List shows only matching products | |
| TC-13 | Filter by category | Tap a category chip | Only that category is listed | |
| TC-14 | Add product | Valid name, category, price, stock, SKU | 'Product added', appears in list with stock | |
| TC-15 | Product validation | Empty name, price 0, stock -1 | Red message under each field | |
| TC-16 | Duplicate SKU | Reuse an existing SKU | Error: SKU is already used | |
| TC-17 | Edit product | Change the price | New price shown on details and list | |
| TC-18 | Delete product | Delete and confirm | Product removed, totals update | |
| TC-19 | Product details | Open a product | Image tile, name, category, price, stock, description, SKU, sizes | |

### Categories

| ID | Test | Steps / input | Expected result | Result |
|---|---|---|---|---|
| TC-20 | Add category | Name, icon, colour | Appears in list and as a chip on Products | |
| TC-21 | Duplicate category name | Add an existing name | Error: category already exists | |
| TC-22 | Delete category in use | Delete 'Men' | Error: category has products | |
| TC-23 | Delete empty category | Delete a new, unused category | Removed | |

### Inventory

| ID | Test | Steps / input | Expected result | Result |
|---|---|---|---|---|
| TC-24 | Stock counts | Open Inventory | In stock / Low stock / Out of stock counts are correct | |
| TC-25 | Add stock | Record restock, quantity 15 | Stock rises by 15, history shows +15 | |
| TC-26 | Remove stock | Remove 2 units | Stock falls by 2, history shows -2 | |
| TC-27 | Remove more than available | Remove more than stock | Error: only N units are in stock | |
| TC-28 | Quantity validation | Quantity 0 or empty | 'Enter a whole number above 0' | |

### Sales

| ID | Test | Steps / input | Expected result | Result |
|---|---|---|---|---|
| TC-29 | Create a sale | Add items, checkout, complete | Invoice screen with correct total, status Paid | |
| TC-30 | Stock decreases after sale | Check product stock | Reduced by the quantities sold | |
| TC-31 | Cart stock limit | Keep tapping + on a product | Button disables at the available stock | |
| TC-32 | Out-of-stock products hidden | Open Create new bill | Products with 0 stock are not listed | |
| TC-33 | Pending payment | Switch Payment received off | Invoice shows Pending | |
| TC-34 | Mark as paid | Open pending invoice > Mark as paid | Status becomes Paid | |
| TC-35 | Walk-in customer default | Leave customer name empty | Saved as 'Walk-in customer' | |
| TC-36 | Search invoices | Search by invoice number or name | Matching invoices only | |
| TC-37 | Filter invoices | Tap Paid / Pending | List filtered | |
| TC-38 | Copy invoice | Tap Copy invoice, paste in a message | Invoice text pasted correctly | |

### Maintenance

| ID | Test | Steps / input | Expected result | Result |
|---|---|---|---|---|
| TC-39 | Add maintenance record | Title, type, cost, date | Record appears as Pending | |
| TC-40 | Validation | Empty title | Red message | |
| TC-41 | Mark done | Menu > Mark as done | Shows Done, leaves Pending filter | |
| TC-42 | Delete record | Menu > Delete > confirm | Record removed | |

### Dashboard and Reports

| ID | Test | Steps / input | Expected result | Result |
|---|---|---|---|---|
| TC-43 | Dashboard numbers | Compare with Products and Sales | Totals, today's sales, orders match the data | |
| TC-44 | Low stock section | Check list | Lowest stock products listed first | |
| TC-45 | Recent activities | After a sale, restock and maintenance | All three appear, newest first | |
| TC-46 | Pull to refresh | Pull down on Dashboard | Spinner, then data reloads | |
| TC-47 | Reports: 7 days | Open Reports | Totals match invoices, chart shows days | |
| TC-48 | Reports: Today and 30 days | Switch period | Numbers and chart change | |
| TC-49 | Reports: empty period | Use a fresh install | Zeros and 'No sales in this period' | |

### Settings and general

| ID | Test | Steps / input | Expected result | Result |
|---|---|---|---|---|
| TC-50 | Change shop name | Shop settings | Dashboard shows new name | |
| TC-51 | Change low stock limit | Set to 20 | More products show as low stock | |
| TC-52 | Settings validation | Limit 0 or text | Error message | |
| TC-53 | Data persistence | Close and reopen | All data still present | |
| TC-54 | Back button on tabs | Press Back on Profile tab | Goes to Dashboard | |
| TC-55 | Back button on Dashboard | Press Back | App closes | |
| TC-56 | Rotate phone | Rotate on each main screen | No overflow stripes | |
| TC-57 | Upgrade from Phase 2 data | Install Phase 3 over Phase 2 data | Old data still present, no errors | |

## 4. Defect log

| # | Test ID | What happened | Severity (Low/Medium/High) | Fixed? |
|---|---|---|---|---|
| 1 | | | | |
| 2 | | | | |
| 3 | | | | |

## 5. Summary

| Total tests | Passed | Failed |
|---|---|---|
| 57 | | |

Conclusion: ______________________________________________
