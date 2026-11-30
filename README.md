# Dusty's Mexican Kitchen

## Project Overview

Dusty's Mexican Kitchen is a mobile food ordering and budget management application developed using Flutter and Dart for SOFE 4640U – Mobile Application Development.

The application allows users to plan food orders for specific dates while staying within a daily budget. Users can manage food items, save order plans, and retrieve previously saved orders using a local SQLite database.

## Features

- Mexican restaurant-themed user interface.
- Database initialized with 20 Mexican food items and prices.
- Daily budget management.
- Date selection using a date picker.
- Real-time total cost and remaining budget calculations.
- Validation to prevent orders from exceeding the daily budget.
- Saving and retrieving order plans.
- Searching for saved orders by date.
- Displaying saved orders in descending date order.
- Adding, viewing, updating, and deleting food items.
- Creating, viewing, updating, and deleting order plans.
- Persistent local data storage using SQLite.

## Technologies Used

- Flutter
- Dart
- SQLite
- sqflite
- Android Studio
- Visual Studio Code
- Git and GitHub

## Project Structure

```text
lib/
├── database/
│   └── database_helper.dart
├── main.dart
├── saved_orders_screen.dart
├── manage_menu_screen.dart
└── edit_order_screen.dart
```

### File Descriptions

- `main.dart`: Contains the main application interface, restaurant theme, budget management, date selection, and food selection functionality.
- `database_helper.dart`: Handles database initialization, table creation, SQL queries, transactions, and CRUD operations.
- `saved_orders_screen.dart`: Displays saved orders and provides date-based searching, editing, and deletion.
- `manage_menu_screen.dart`: Allows users to add, edit, and delete food items.
- `edit_order_screen.dart`: Allows users to modify existing order plans, including their date, budget, and selected food items.

## Database Design

The application uses three SQLite tables:

| Table | Purpose |
|---|---|
| food_items | Stores food item IDs, names, and prices. |
| order_plans | Stores order IDs, dates, daily budgets, and total costs. |
| order_plan_items | Connects food items to saved order plans. |

Database transactions are used to maintain consistency when saving, updating, and deleting related records.

## Installation and Setup

### Prerequisites

- Flutter SDK
- Android Studio
- Android SDK
- Android emulator or physical Android device
- Git

### Running the Application

1. Clone the repository:

```bash
git clone https://github.com/liamcarey/dustys-food-ordering-app.git
```

2. Navigate to the project directory:

```bash
cd dustys-food-ordering-app
```

3. Install the required dependencies:

```bash
flutter pub get
```

4. Start an Android emulator or connect an Android device.

5. Run the application:

```bash
flutter run
```

The SQLite database and initial food menu are automatically created when the application is first launched.

