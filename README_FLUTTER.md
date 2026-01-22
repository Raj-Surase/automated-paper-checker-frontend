# Paper Checker App

This Flutter application communicates with the backend to manage automated paper checking.

## Features
- **Authentication**: Login and Register.
- **Dashboard**: View statistics (Tests, Subjects, Students, Average Score).
- **Subjects**: Manage subjects (Create, Read, Update, Delete).
- **Students**: Manage students (Create, Read, Update, Delete).
- **Tests**:
  - Create Tests: Upload Question Paper (PDF) to parse questions automatically.
  - Assign Students and Subject.
  - Delete Tests.
  - View Test Details.
- **Results & Evaluation**:
  - Upload Answer Sheets (PDF/Image) for assigned students.
  - View calculated results and marks.
- **Profile**: Manage teacher profile.

## Setup
1. Ensure the Backend is running on `http://127.0.0.1:8000` (or `http://10.0.2.2:8000` for Android).
2. Run `flutter pub get` to install dependencies.
3. Run `flutter run`.

## Dependencies
- provider
- http
- shared_preferences
- file_picker
- mime
- intl
