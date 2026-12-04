
# FinWise

**FinWise** is a personal finance mobile application designed to help users improve their financial literacy, monitor currency exchange rates, convert currencies, and manage personal savings goals.

## Project Information

- **Project:** Mobile Development Final Project
- **Application:** FinWise
- **Version:** 1.1.0+2
- **Platform:** Android
- **Framework:** Flutter
- **Language:** Dart
- **Team Members:**
    - Өтеміс Алмас
    - Кенжебай Жарқын
- **Application ID:** `kz.kbtu.finwise`

## 1. Project Overview

FinWise is a mobile application that combines financial education and personal finance management in one place.

The main purpose of the application is to help students and other users understand basic financial concepts, follow exchange rates, calculate currency conversions, and track their savings progress.

The application uses external REST APIs for authentication, exchange rates, and savings goal management. Financial lessons are stored locally in JSON format.

## 2. Main Features

### 2.1 Authentication
- User login.
- Authentication through DummyJSON API.
- Secure storage of the session token.
- Session validation.
- Sign-out functionality.
- Session expiration handling.

### 2.2 Savings Goals
- Create new savings goals.
- View the list of goals.
- Open goal details.
- Edit existing goals.
- Delete goals.
- Add money to a goal.
- Track saved and target amounts.
- Display savings progress.
- Support for different currencies.

### 2.3 Currency Rates
- Load exchange rates from an external API.
- Select a base currency.
- Search for currencies.
- Display exchange-rate information.
- Cache the last successfully loaded rates.
- Show cached information when the device is offline.

### 2.4 Currency Converter
- Convert an amount between supported currencies.
- Use the currently loaded exchange-rate data.
- Display the calculated conversion result.

### 2.5 Financial Lessons
- Display financial education lessons.
- Open lesson details.
- Complete quizzes.
- Filter lessons by level.
- Save learning progress locally.

### 2.6 Settings
- Change application theme.
- Select the base currency.
- Manage onboarding settings.
- Sign out.
- Open the About screen.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application framework |
| Dart | Main programming language |
| REST API | Communication with external services |
| DummyJSON | Authentication |
| ExchangeRate-API | Currency exchange rates |
| MockAPI.io | Savings goals CRUD operations |
| Provider | State management and dependency access |
| HTTP | API requests |
| SharedPreferences | Local application settings and lesson progress |
| Flutter Secure Storage | Secure authentication token storage |
| Path Provider | Access to application storage directories |
| JSON | Local lesson data and API serialization |

## 4. APIs and Data Sources

| Service | Purpose | Endpoint |
|---|---|---|
| DummyJSON | Authentication | `https://dummyjson.com/auth/login` |
| DummyJSON | User validation | `https://dummyjson.com/auth/me` |
| ExchangeRate-API | Exchange rates | `https://open.er-api.com/v6/latest/{BASE}` |
| MockAPI.io | Savings goals | `https://6b1070aac997849d0c51ca16.mockapi.io/api/v1/goals` |
| Local JSON | Financial lessons | `assets/lessons/lessons.json` |

The Savings Goals resource uses the following fields:

- `id`
- `createdAt`
- `title`
- `targetAmount`
- `savedAmount`
- `currency`
- `deadline`
- `note`

The `deadline` and `note` fields may be optional.

## 5. Project Architecture

The project follows a feature-based architecture with three main layers.

```text
lib/
├── app/
│   ├── app.dart
│   ├── dependencies.dart
│   └── home_shell.dart
│
├── core/
│   ├── api/
│   ├── config/
│   ├── fake/
│   ├── state/
│   ├── storage/
│   ├── ui/
│   └── util/
│
└── features/
    ├── auth/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    ├── goals/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    ├── rates/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    ├── lessons/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │
    └── settings/
        ├── data/
        ├── domain/
        └── presentation/
```

### Architecture Layers

- **Domain:** Contains models, business logic, and repository contracts.
- **Data:** Contains API clients, repository implementations, local storage, and fake data sources.
- **Presentation:** Contains application screens and state management.

The `core` directory contains shared functionality such as API handling, exceptions, storage, application state, and reusable UI components.

The `app/dependencies.dart` file connects the application components and selects real or fake repositories.

## 6. Team Responsibilities

| Student | Main Responsibilities |
|---|---|
| Өтеміс Алмас | Authentication, Savings Goals, API integration, application dependencies and release configuration |
| Кенжебай Жарқын | Currency Rates, Financial Lessons, Settings, local storage, shared UI and development tools |

Both students are responsible for understanding the overall application architecture and reviewing each other's work.

See [TEAM.md](TEAM.md) for the detailed responsibility distribution.

## 7. Installation and Setup

### Requirements

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Emulator or Android device
- Git

### Clone the repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd finwise
```

### Install dependencies

```bash
flutter pub get
```

### Run the application

```bash
flutter run
```

### Run with fake repositories

For an offline demonstration:

```bash
flutter run --dart-define=USE_FAKES=true
```

### Run with the real Savings Goals API

```bash
flutter run --dart-define=GOALS_API=https://6b1070aac997849d0c51ca16.mockapi.io/api/v1
```

For detailed Windows instructions, see [SETUP_RU.md](SETUP_RU.md).

## 8. Testing and Code Quality

The project contains automated tests for core functionality and individual features.

Run tests:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

Check Dart formatting:

```bash
dart format --output=none --set-exit-if-changed .
```

Check project layers:

```bash
bash tool/check_layers.sh
```

Record the actual results of these commands before submission. Do not report checks as passed unless they have been executed successfully.

## 9. Offline Demonstration

The application supports fake repositories through:

```bash
flutter run --dart-define=USE_FAKES=true
```

This mode is intended for demonstrations and testing without depending on external API availability.

## 10. Project Documentation

Additional project documentation:

- [TEAM.md](TEAM.md) — team members and responsibilities.
- [PROPOSAL.md](PROPOSAL.md) — project purpose, scope, and proposed solution.
- [CHANGELOG.md](CHANGELOG.md) — version history.
- [SETUP_RU.md](SETUP_RU.md) — setup and build instructions.
- [docs/decisions.md](docs/decisions.md) — architecture and design decisions.
- [docs/packages.md](docs/packages.md) — dependency review.
- [docs/trace.md](docs/trace.md) — stack trace exercise.
- [docs/README.md](docs/README.md) — screenshots and project evidence.

## 11. Final Release Checklist

Complete each item and attach the required evidence before submission.

- [ ] Verify the application version in `pubspec.yaml`.
- [ ] Run `flutter pub get`.
- [ ] Run `flutter analyze`.
- [ ] Run `dart format`.
- [ ] Run `flutter test`.
- [ ] Check the project architecture.
- [ ] Test authentication.
- [ ] Test Savings Goals CRUD operations.
- [ ] Test currency rates and offline cache.
- [ ] Test the currency converter.
- [ ] Test financial lessons and quizzes.
- [ ] Test application settings.
- [ ] Build the release APK.
- [ ] Verify release signing configuration.
- [ ] Install and test the final APK on a physical Android device.
- [ ] Add screenshots and API evidence to the repository.
- [ ] Update GitHub Releases.
- [ ] Verify both students' contributions in Git history.

## 12. Project Decisions

The project uses feature-based architecture to separate application functionality into independent modules.

Repository interfaces separate business logic from external API implementations.

Fake repositories make offline testing and demonstration possible.

Authentication tokens are stored using secure storage.

Exchange rates are cached locally to support offline access to previously loaded data.

Financial lessons are bundled with the application so that lesson content is available without an internet connection.

Savings goals are stored through MockAPI.io and support create, read, update, and delete operations.

Each major technical decision and its responsible owner is documented in [docs/decisions.md](docs/decisions.md).

## 13. Academic Defence

Both students should be able to:

- Explain the application architecture.
- Describe the API integration.
- Explain the repository pattern.
- Demonstrate error handling and loading states.
- Explain local and secure storage.
- Run the application in offline mode.
- Explain and modify code in their own area.
- Understand the main implementation decisions made by their teammate.

The final project should be demonstrated using the actual submitted source code.
