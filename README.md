# SpendBook — Flutter Expense Tracker

![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.11-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-2.12-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)

A Flutter mobile expense tracker with Supabase auth and PostgreSQL. Log debit and credit transactions by category, view monthly spending stats with charts, and export your data to PDF.

![SpendBook Screenshot](docs/images/screenshot.png)

---

## Features

- **Supabase Auth** — sign up and sign in with email and password; auth state drives navigation automatically
- **Transaction CRUD** — add, edit, and delete debit and credit transactions with amount, category, date, time, and note
- **Category Management** — create, rename, and delete categories; warns if transactions exist before deleting
- **Monthly Stats** — cumulative balance line chart and debit-by-category pie chart with month navigation
- **Profile Settings** — update your display name and select your preferred currency symbol
- **PDF Export** — export all transactions or the current filtered view as a PDF via the native share sheet
- **Recent Transactions** — home screen shows the last 5 transactions with a quick link to the full list
- **Swipe Actions** — swipe left on any transaction or category to edit or delete

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.41, Dart 3.11 |
| Backend / Auth | supabase_flutter 2.12 |
| State Management | flutter_riverpod 3.3 + riverpod_annotation 4.0 |
| Navigation | go_router 17.1 |
| Charts | fl_chart 1.1 |
| PDF Export | pdf 3.11 + printing 5.14 |
| File Sharing | path_provider 2.1 + share_plus 12.0 |
| UI Utilities | intl 0.20 + flutter_slidable 4.0 + gap 3.0 |

---

## Project Structure

```
lib/
├── main.dart                          # Supabase.initialize() + ProviderScope
├── app.dart                           # MaterialApp.router + theme
├── core/
│   ├── constants/                     # Colors, sizes, text styles
│   ├── extensions/
│   │   ├── date_extensions.dart       # .toDisplayString(), .toMonthLabel(), .toApiDate()
│   │   └── num_extensions.dart        # .toCurrency(), .toCurrencyCompact()
│   ├── utils/
│   │   ├── app_date.dart              # AppDate.now / AppDate.currentMonth — centralised date access
│   │   ├── pdf_exporter.dart          # PDF generation + Printing.sharePdf()
│   │   └── validators.dart
│   └── supabase_client.dart
├── models/
│   ├── transaction.dart               # Includes TimeOfDay? time + timeLabel getter
│   ├── category.dart
│   └── profile.dart                   # Includes currency field
├── repositories/
│   ├── auth_repository.dart           # signUp (seeds default categories), signIn, signOut
│   ├── transaction_repository.dart    # fetchAll with filters + join categories(name)
│   ├── category_repository.dart       # CRUD + transactionCount check before delete
│   └── profile_repository.dart        # fetch, updateName, updateCurrency
├── providers/
│   ├── auth_provider.dart
│   ├── transaction_provider.dart      # TxFilter notifier, transactionsProvider, recentTransactionsProvider
│   ├── category_provider.dart
│   ├── stats_provider.dart            # statsMonthProvider, dailyBalanceProvider, categoryDebitsProvider, currentMonthSummaryProvider
│   └── profile_provider.dart          # profileProvider (AsyncNotifier) + currencySymbolProvider
├── features/
│   ├── auth/
│   ├── home/
│   │   └── widgets/
│   │       ├── balance_card.dart      # Gradient card with net/credits/debits
│   │       └── recent_transactions_list.dart
│   ├── transactions/
│   │   ├── transactions_screen.dart   # Swipe-to-edit/delete + PDF export in AppBar
│   │   ├── add_edit_transaction_screen.dart
│   │   └── widgets/
│   │       ├── transaction_list_tile.dart    # Shows date + time in right column
│   │       └── transaction_filter_bar.dart
│   ├── categories/
│   ├── stats/
│   │   └── widgets/
│   │       ├── monthly_trend_chart.dart      # fl_chart LineChart
│   │       └── category_breakdown_chart.dart # fl_chart PieChart
│   └── settings/
│       └── settings_screen.dart       # Profile settings (name + currency), export, sign out
└── shared/
    ├── widgets/
    └── navigation/
        ├── app_router.dart            # GoRouter + auth redirect
        └── bottom_nav_scaffold.dart
supabase/
├── schema.sql
└── seed.sql
```

---

## Getting Started

### Prerequisites

- [Flutter SDK 3.41+](https://flutter.dev/docs/get-started/install)
- A [Supabase](https://supabase.com) project

### 1. Clone the repository

```bash
git clone https://github.com/saadshahidit/spend-book.git
cd spend-book
```

### 2. Set up Supabase

1. Create a new Supabase project
2. Run `supabase/schema.sql` in the Supabase SQL Editor
3. In Supabase Auth settings, disable **Confirm email** for local development

### 3. Configure environment variables

Create `.env.json` at the project root:

```json
{
  "SUPABASE_URL": "https://your-project.supabase.co",
  "SUPABASE_ANON_KEY": "your-anon-key-here"
}
```

### 4. (Optional) Seed sample data

Run `supabase/seed.sql` in the Supabase SQL Editor to populate 20 sample transactions for January 2026 across 8 categories. Update the `uid` variable at the top of the file to match your user's UUID.

### 5. Run the app

```bash
flutter pub get
flutter run --dart-define-from-file=.env.json
```

---

## Screens

| Screen | Route | Description |
|---|---|---|
| LoginScreen | `/login` | Email + password login |
| SignupScreen | `/signup` | Name + email + password; seeds 5 default categories on signup |
| HomeScreen | `/` | Balance card (monthly net / credits / debits) + last 5 transactions |
| TransactionsScreen | `/transactions` | Full list with type + month filter. Swipe to edit/delete. Export PDF. |
| AddEditTransactionScreen | `/transactions/add`, `/transactions/:id/edit` | Amount, type, category, date, time (optional), note |
| StatsScreen | `/stats` | Month selector + summary row + line chart + pie chart |
| SettingsScreen | `/settings` | Profile name + currency, export all transactions, manage categories, sign out |
| CategoriesScreen | `/settings/categories` | Manage categories with swipe-to-edit/delete |

---

## Deployment

This is a mobile app — no server deployment needed. Supabase is the hosted backend.

| Part | Platform |
|------|----------|
| Auth + Database | [Supabase](https://supabase.com) (hosted) |
| Mobile App | Build APK or IPA |

```bash
# Android APK
flutter build apk --dart-define-from-file=.env.json

# iOS
flutter build ios --dart-define-from-file=.env.json
```

---

## License

MIT
