# Personal Expense Tracker (Flutter + Supabase)

PRM393 — Mobile Programming — Practical Examination

- **Student Name:** ThaiHoangGiang
- **Student ID:** QE180129
- **Class:** SE18D
- **Flutter version:** 3.22+ (Dart SDK >=3.3.0 <4.0.0) — tested against the latest Flutter *stable* channel
- **GitHub Repository:** _add your repository URL here after pushing_

## 1. Overview

A Flutter mobile app where each authenticated user manages their own
expense categories, expenses (with receipt photo upload), monthly
budget, and spending reports — backed entirely by Supabase
(Auth, Postgres Database with Row Level Security, and Storage).

## 2. Features implemented

| Requirement | Where it lives |
|---|---|
| Sign Up / Sign In / Session Check / Sign Out | `lib/screens/auth/`, `lib/screens/splash_screen.dart`, `lib/providers/auth_provider.dart` |
| Validation + loading indicators | `lib/utils/validators.dart`, `lib/widgets/loading_indicator.dart`, every form |
| Category CRUD (scoped to logged-in user) | `lib/screens/categories/`, `lib/providers/category_provider.dart`, `lib/services/category_service.dart` |
| Expense CRUD (title, amount, date, category, note) | `lib/screens/expenses/`, `lib/providers/expense_provider.dart`, `lib/services/expense_service.dart` |
| Receipt image upload to Supabase Storage + thumbnail in list | `lib/services/storage_service.dart`, `lib/widgets/expense_tile.dart` |
| Monthly budget create/update, remaining budget, overspend warning | `lib/screens/budget/budget_screen.dart`, `lib/providers/budget_provider.dart` |
| Reports: total spending, remaining budget, spending by category (pie chart) | `lib/screens/reports/reports_screen.dart` |
| 4+ screens (excl. auth): Expenses, Categories, Budget, Reports | `lib/screens/home/home_screen.dart` (bottom navigation) |
| SnackBars / Dialogs for feedback | throughout (delete confirmations, error/success snackbars) |
| State management | `provider` package (`ChangeNotifier`) |

## 3. Project structure

```
lib/
  core/            # Supabase client bootstrap + shared constants
  models/          # CategoryModel, ExpenseModel, BudgetModel
  services/        # Supabase queries: auth, category, expense, budget, storage
  providers/        # ChangeNotifier state for each feature (Provider package)
  screens/
    auth/          # Sign In, Sign Up
    home/          # Bottom-nav shell hosting the 4 feature screens
    categories/    # List + create/edit form
    expenses/      # List (with month filter) + create/edit form (incl. receipt upload)
    budget/        # Monthly budget create/update + progress + warning
    reports/       # Totals + spending-by-category pie chart
    splash_screen.dart  # Session check → routes to Home or Sign In
  widgets/         # Reusable UI: text field, loading indicator, expense tile, icons
  utils/           # Validators, currency/date formatters
supabase/
  schema.sql       # Full DB schema, RLS policies, and Storage bucket policies
```

## 4. Database design (Supabase)

Three tables, all with Row Level Security enabled so a user can only
ever read/write their own rows (`auth.uid() = user_id`):

- **`categories`** — `id, user_id, name, icon, created_at`
- **`expenses`** — `id, user_id, category_id (FK → categories), title, amount, date, note, receipt_url, created_at`
- **`budgets`** — `id, user_id, month, year, amount, created_at`, unique on `(user_id, month, year)` so each user has exactly one budget per month

Relationships:
- `expenses.user_id` / `categories.user_id` / `budgets.user_id` → `auth.users.id` (cascade delete)
- `expenses.category_id` → `categories.id` (`ON DELETE RESTRICT` — a category in use cannot be deleted, preventing orphaned expenses)

A `receipts` Storage bucket stores images under `<user_id>/<filename>`,
with policies restricting upload/update/delete to the owning user
(public read so `getPublicUrl()` thumbnails work without signed URLs).

Run `supabase/schema.sql` once in your Supabase project's SQL editor —
it creates all tables, RLS policies, the storage bucket and its
policies in one go.

## 5. Setup & run instructions

1. **Create a Supabase project** at [supabase.com](https://supabase.com).
2. In the SQL editor, run `supabase/schema.sql`.
3. Copy your Project URL and anon public key from
   *Project Settings → API*.
4. **Generate the native platform folders** (this repo ships only the
   `lib/` source and `pubspec.yaml`; run this once to add `android/`,
   `ios/`, etc.):
   ```bash
   flutter create --project-name expense_tracker --org com.example .
   ```
   This will not overwrite the existing `lib/`, `pubspec.yaml`, or
   `.gitignore`. If prompted to overwrite `pubspec.yaml`, decline.
5. **Configure environment variables:**
   ```bash
   cp .env.example .env
   # then edit .env and paste your SUPABASE_URL and SUPABASE_ANON_KEY
   ```
6. **Install dependencies:**
   ```bash
   flutter pub get
   ```
7. **Run the app:**
   ```bash
   flutter run
   ```

## 6. Notes on academic integrity

Developed individually for the PRM393 practical exam. Internet and
official documentation were used as permitted by the exam rules; no
source code was shared with or copied from another student.
