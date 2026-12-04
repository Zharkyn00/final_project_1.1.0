
# FinWise — Project Proposal

## 1. Project Title

**FinWise: Personal Finance Management Application**

## 2. Introduction

FinWise is a mobile application developed using Flutter and Dart. Its main purpose is to help users manage their personal finances, monitor savings goals, check currency exchange rates and improve their financial knowledge.

The application combines financial management tools and educational materials in one place.

## 3. Problem Statement

Many people, especially students and young adults, have difficulties managing their personal finances.

Common problems include:

- Lack of financial planning.
- Difficulty tracking savings goals.
- Limited understanding of currency exchange rates.
- Lack of accessible financial education.
- Difficulty developing responsible financial habits.

FinWise aims to address these problems by providing simple and accessible financial tools.

## 4. Project Objectives

The main objectives of FinWise are:

1. Develop a mobile application using Flutter.
2. Provide user authentication.
3. Allow users to create and manage savings goals.
4. Display current currency exchange rates using an external API.
5. Provide a currency conversion feature.
6. Include financial lessons and quizzes.
7. Provide application settings and support a convenient user experience.

## 5. Target Audience

The application is primarily designed for:

- University students.
- Young adults.
- People who want to improve their financial habits.
- Users who want to track savings goals.
- People interested in currency exchange information.

## 6. Main Features

### 6.1 Authentication

Users can log in through the authentication service. The application manages the user session and provides access to the main features.

### 6.2 Savings Goals

Users can manage their personal savings goals.

The feature supports:

- Creating savings goals.
- Viewing existing goals.
- Updating goal information.
- Deleting goals.

### 6.3 Exchange Rates

Users can view currency exchange rates retrieved from ExchangeRate-API.

The application also supports offline access to previously cached rate information where available.

### 6.4 Currency Converter

Users can convert an amount from one currency to another using available exchange-rate data.

### 6.5 Financial Lessons and Quizzes

The application provides educational materials about personal finance.

Users can study financial lessons and test their knowledge through quizzes.

Lesson content is stored locally in a JSON file.

### 6.6 Settings

The settings section provides application preference and configuration options.

## 7. Technologies

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile development |
| Dart | Main programming language |
| DummyJSON API | Authentication |
| ExchangeRate-API | Currency exchange rates |
| MockAPI | Savings Goals data |
| JSON | Local lesson data and data exchange |
| Git / GitHub | Version control and collaboration |

## 8. System Architecture

FinWise follows a feature-based architecture with separation into three main layers:

- **Presentation Layer:** User interface and interaction with users.
- **Domain Layer:** Business logic and application rules.
- **Data Layer:** Repositories, API communication and data sources.

Shared functionality is organized in the `core` directory, while application initialization and dependency configuration are organized in the `app` directory.

## 9. Expected Results

At the end of development, the team expects to deliver:

- A working Flutter mobile application.
- Authentication functionality.
- Savings Goals management.
- Exchange-rate information.
- Currency conversion.
- Financial lessons and quizzes.
- Application settings.
- Project documentation and source code.

## 10. Conclusion

FinWise aims to make personal finance management easier and more accessible.

By combining savings management, currency information and financial education, the application can help users develop better financial habits and improve their understanding of personal finance.
