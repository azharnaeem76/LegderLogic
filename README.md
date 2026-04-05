# LedgerLogic

Offline-first personal finance tracker with automatic expense categorization, Safe-to-Spend calculations, and monthly spending insights.

## Features

- **SQLite Offline Storage** -- All data stored locally on-device using SQLite, no internet required
- **Auto-Categorization of Expenses** -- Transactions are automatically categorized based on merchant and description
- **Safe-to-Spend Calculator** -- Know exactly how much you can spend after bills and budgets
- **Income vs Expense Tracking** -- Track both money in and money out with clear summaries
- **Spending Insights with Charts** -- Visual breakdowns of where your money goes each month
- **Category Budgets** -- Set spending limits per category and track progress
- **Biometric Lock Support** -- Secure your financial data with fingerprint or face authentication
- **Export Data** -- Export your transactions for use in spreadsheets or other tools

## Screenshots

<!-- Add screenshots here -->
| Home | Transactions | Insights | Settings |
|------|-------------|----------|----------|
| ![Home](screenshots/home.png) | ![Transactions](screenshots/transactions.png) | ![Insights](screenshots/insights.png) | ![Settings](screenshots/settings.png) |

## Tech Stack

| Technology | Purpose |
|---|---|
| **Flutter** | Cross-platform UI framework |
| **SQLite / sqflite** | Local database for offline-first storage |
| **fl_chart** | Charts and visual spending insights |
| **Google Fonts** | Custom typography |
| **Local Auth** | Biometric authentication |
| **Intl** | Date and currency formatting |

## Getting Started

### Prerequisites

- Flutter SDK ^3.9.0
- Dart SDK ^3.9.0
- Android Studio / Xcode (for mobile builds)

### Installation

```bash
# Clone the repository
git clone https://github.com/azharnaeem76/LegderLogic.git
cd LegderLogic

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Folder Structure

```
lib/
├── data/
│   └── sample_transactions.dart    # Sample/seed transaction data
├── models/
│   ├── budget.dart                 # Budget model
│   ├── category.dart               # Category model
│   └── transaction.dart            # Transaction model
├── screens/
│   ├── home_screen.dart            # Dashboard with Safe-to-Spend card
│   ├── insights_screen.dart        # Spending insights and charts
│   ├── settings_screen.dart        # App settings and preferences
│   └── transactions_screen.dart    # Transaction list and management
├── services/
│   ├── categorizer.dart            # Auto-categorization engine
│   ├── db_helper.dart              # SQLite database helper
│   └── insights_engine.dart        # Spending analysis logic
├── widgets/
│   ├── add_transaction_sheet.dart   # Bottom sheet for adding transactions
│   ├── monthly_bar_chart.dart       # Monthly income/expense bar chart
│   ├── safe_to_spend_card.dart      # Safe-to-Spend summary widget
│   ├── spending_chart.dart          # Category spending pie/donut chart
│   └── transaction_tile.dart        # Single transaction list item
└── main.dart                        # App entry point
```

## Author

**Azhar Naeem** -- azharnaeem6679@gmail.com
