# 💳 ExpenseFlow — Modern Fintech Expense Tracker

<p align="center">
  <img src="assets/images/app_logo.png" alt="ExpenseFlow Logo" width="140" style="border-radius: 28px;" />
</p>

<p align="center">
  <b>A production-ready, offline-first personal finance and expense tracker built with Flutter, Riverpod, SQLite, and Material 3.</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.13+-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/State_Management-Riverpod-blue?logo=flutter" alt="Riverpod" />
  <img src="https://img.shields.io/badge/Database-SQLite-003B57?logo=sqlite&logoColor=white" alt="SQLite" />
  <img src="https://img.shields.io/badge/Design-Material_3-4285F4?logo=materialdesign&logoColor=white" alt="Material 3" />
  <img src="https://img.shields.io/badge/Platform-Android_|_iOS_|_Desktop-success" alt="Platform" />
</p>

---

## ✨ Features

### 📊 Modern Financial Dashboard
- **Total Balance, Income & Expenses**: Instant snapshot with percentage change comparisons.
- **Spending Overview & Category Breakdown**: Visual representation of your daily and monthly cash flow.
- **Quick Actions**: Add expense, add income, transfer funds, or scan receipts in 1 tap.
- **Recent Activity**: Chronological list of transactions with payment method badges.

### 📈 Rich Analytics & Interactive Charts
- **Category Donut Chart**: Touch-interactive pie/donut chart showing exact spending distribution.
- **Monthly Spending Trends**: Smooth cubic spline chart tracking financial habits over time.
- **Income vs Expense Comparison**: Clean grouped bar chart for cash flow evaluation.
- **Top Categories Ranking**: Spending velocity analysis with average transaction value.
- **Smart Financial Insights**: Automated rules engine detecting high spending velocity and saving rates.

### 🛡️ Biometric & PIN Security
- **Fingerprint / Face ID Unlock**: Secure access via hardware biometric sensors (`local_auth`).
- **4-Digit Fallback PIN**: Custom tactile keypad with instant feedback and error animations.
- **Auto-Lock on Background**: Automatically secures the app whenever you switch applications.

### 💰 Accounts & Fund Transfers
- Support for Multiple Account Types: **Bank Accounts, Credit Cards, Cash Wallets, Debit Cards, and Savings**.
- Instant Fund Transfers with automatic double-entry transaction logging.
- Real-time balance calculations derived directly from transactional ledger history.

### 🎯 Category Budgets & Alerts
- Set monthly budget limits per category.
- Color-coded progress indicators: **Safe (<70%)**, **Warning (70-99%)**, and **Exceeded (100%+)**.
- Daily notifications and budget overspending warnings.

### 🔄 Recurring Subscriptions & Bills
- Automate repetitive expenses (Netflix, Rent, Salary, Gym, Electricity, SIP).
- Frequencies supported: **Daily, Weekly, Monthly, and Yearly**.
- Automatic execution check on app launch to log due recurring entries.

### 📄 Export & Reporting (PDF / CSV)
- **PDF Financial Statements**: Clean, branded statements with executive summaries and itemized logs ready for tax filings or accounting.
- **CSV Data Export**: Standard spreadsheet-compatible format for Microsoft Excel and Google Sheets.
- **Offline Encrypted JSON Backup & Restore**: Full local data portability.

---

## 🎨 Theme & Design Philosophy

Designed following modern **Fintech Neo-Banking Aesthetics**:
- **Primary Color**: Deep Midnight Navy (`#172554` / `#0F172A`)
- **Accent Color**: Modern Emerald Green (`#10B981`)
- **Secondary Color**: Professional Teal (`#0F766E`)
- Full support for **Material 3 Light and Dark Themes**.
- Custom squircle launcher icon with glowing growth shield emblem.

---

## 🏗️ Architecture & Project Structure

Clean Architecture principles with distinct separation of concerns:

```text
lib/
├── core/
│   ├── constants/       # AppColors, AppTypography, AppConstants
│   ├── theme/           # Material 3 Light & Dark ThemeData
│   ├── utils/           # CurrencyFormatter (Indian ₹ Lakhs/Crores), DateFormatter, ExportHelper
│   └── services/        # NotificationService, BiometricService, ReceiptParserService
├── data/
│   ├── database/        # AppDatabase (SQLite schema, migrations, demo data seed)
│   ├── models/          # Transaction, Category, Account, Budget, Recurring, UserSettings
│   └── repositories/    # TransactionRepository, CategoryRepository, AccountRepository...
├── providers/           # Riverpod StateNotifierProviders
├── features/
│   ├── onboarding/      # Walkthrough slides & initial preference setup
│   ├── lock/            # PIN keypad & Biometric authentication screen
│   ├── dashboard/       # Main balance, quick actions & overview
│   ├── transactions/    # Filterable ledger, search & detail views
│   ├── add_transaction/ # Unified income/expense entry & receipt scanner
│   ├── analytics/       # Donut charts, trends, bar graphs & insights
│   ├── budgets/         # Monthly budget cards & progress tracking
│   ├── accounts/        # Account list, creation & fund transfer modal
│   ├── recurring/       # Subscription list & automation manager
│   ├── reports/         # PDF & CSV export generation
│   ├── settings/        # Currency selector, theme toggle, PIN & backup
│   └── navigation/      # Main scaffold with floating action dock
└── main.dart
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (version 3.24.0 or newer)
- [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/)
- Dart SDK 3.5.0+

### Installation & Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com/mohsinmomin440/Expense-Tracker.git
   cd Expense-Tracker
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the tests:**
   ```bash
   flutter test
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

5. **Build APK for Android:**
   ```bash
   flutter build apk --release
   ```

---

## 🔒 Privacy & Offline First

ExpenseFlow is strictly **offline-first**:
- **Zero remote telemetry or data tracking.**
- All transactional records, account balances, and security PINs are stored locally inside your device's private SQLite database.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).

## Contributors

- [Mohsinali Momin](https://github.com/mohsinmomin440)
- [Claude](https://github.com/claude)

Built with [Claude Code](https://claude.com/claude-code).
