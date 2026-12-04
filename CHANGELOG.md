
# FinWise — Changelog

All notable changes to the FinWise project are documented in this file.

The project follows a simple versioning format:

`MAJOR.MINOR.PATCH`

## [1.1.0+2] — Current Project Version

### Added

- User authentication using DummyJSON API.
- Savings Goals management using MockAPI.
- Exchange Rates feature using ExchangeRate-API.
- Currency Converter functionality.
- Financial Lessons section.
- Financial quizzes.
- Settings section.
- Local JSON file for storing lesson content.
- Offline caching support for previously retrieved exchange-rate data.

### Architecture

- Organized the application using a feature-based structure.
- Separated features into domain, data and presentation layers.
- Added shared API, storage and UI components.
- Configured application dependencies in `lib/app/dependencies.dart`.

### Configuration

- Added support for selecting fake repositories through `USE_FAKES=true`.
- Configured Android application ID: `kz.kbtu.finwise`.

### External Services

- DummyJSON — authentication.
- ExchangeRate-API — currency exchange rates.
- MockAPI — savings goals.

## Project Structure

The project contains the following main directories:

```text
lib/
├── app/
├── core/
└── features/
    ├── auth/
    ├── goals/
    ├── rates/
    ├── lessons/
    └── settings/

assets/
└── lessons/
    └── lessons.json
```

## Notes

- This changelog describes the current project version.
- Future updates should be added at the top of this file.
- Record only changes that have actually been implemented and tested.
