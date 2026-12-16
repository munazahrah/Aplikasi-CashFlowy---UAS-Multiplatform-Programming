# CashFlowy

CashFlowy is a mobile application for recording personal income and expenses along with transaction receipt photos. Designed for students and young adults, it stores all data locally on the device and works completely offline without requiring login or an internet connection.

This project was developed for the Final Exam (UAS) of the Multiplatform Programming course as a continuation of the Midterm Exam (UTS) application.

## Core Features (Midterm / UTS)

- **Summary dashboard:** displays total balance, income, and expenses across all transactions.
- **Transaction recording:** saves transaction type, amount, category, and notes.
- **Transaction history:** displays the most recent transactions at the top. Swipe an item to delete it.
- **Username customization:** changes the greeting name displayed on the dashboard.
- **Light and dark mode:** remembers the last selected theme.

## Additional Features (Final Exam / UAS)

- **Camera capture:** takes a photo of the transaction receipt directly from the form.
- **Gallery picker:** selects an existing receipt image from the device.
- **Camera permission handling:** displays a message when permission is denied and redirects to app settings when permanently denied.
- **Photo preview:** displays the selected photo on the form before saving the transaction.
- **Receipts in History:** displays thumbnails, a receipt icon, and a detail dialog containing the full photo.
- **Receipt count:** displays the total number of transactions with attached receipts on the dashboard.
- **Receipt preview setting:** toggles the visibility of receipt thumbnails in the History screen.

## Technologies & Packages

Built with Flutter 3.35.7 and Dart (minimum SDK 3.9.2).

| Package | Purpose |
| --- | --- |
| sqflite | Stores transactions and photo file paths in SQLite |
| shared_preferences | Stores username, theme preference, and receipt preview option |
| path | Constructs database paths and file names |
| intl | Formats Indonesian Rupiah (IDR) currency and dates |
| image_picker | Captures or picks photos from the camera or gallery (UAS) |
| permission_handler | Requests and checks camera permissions (UAS) |
| path_provider | Retrieves the local directory for persistent photo storage (UAS) |

## Folder Structure

```text
lib/
|-- main.dart
|-- database/db_helper.dart
|-- models/transaction_model.dart
|-- screens/
|   |-- dashboard_screen.dart
|   |-- history_screen.dart
|   |-- input_screen.dart
|   `-- settings_screen.dart
`-- utils/shared_prefs_helper.dart
```

## Running the Application

Ensure you have the Flutter SDK installed and an Android device or emulator running at least Android 7.0 (API 24).

1. Clone this repository, then navigate into the project folder.

   ```bash
   git clone [https://github.com/munazahrah/Aplikasi-CashFlowy---UAS-Multiplatform-Programming.git](https://github.com/munazahrah/Aplikasi-CashFlowy---UAS-Multiplatform-Programming.git)
   cd Aplikasi-CashFlowy---UAS-Multiplatform-Programming
   ```

2. Install dependencies.

   ```bash
   flutter pub get
   ```

3. Connect a physical device or start an emulator, then run the app.

   ```bash
   flutter run
   ```

## Developer

- **Name:** Siti Munawaroh Yusminnu Zahrah
- **Student ID (NIM):** 230605110198
- **Department:** Informatics Engineering, UIN Maulana Malik Ibrahim Malang
