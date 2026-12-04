
# FinWise — Team Information

## 1. Project Team

The FinWise project is developed by two students:

| No. | Student Name | Main Responsibility |
|---|---|---|
| 1 | Өтеміс Алмас | Authentication, Savings Goals, API integration and application configuration |
| 2 | Кенжебай Жарқын | Exchange Rates, Financial Lessons, Settings and local storage |

> Note: This responsibility distribution describes the proposed division of work. Update it if the actual contributions of the team members were different.

## 2. Responsibilities

### Student 1 — Өтеміс Алмас

Main areas of responsibility:

- Authentication feature.
- Login and user session management.
- Savings Goals feature.
- Create, read, update and delete savings goals.
- Shared API infrastructure.
- Application dependency configuration.
- Integration of assigned features with the application.
- Assistance with testing and release preparation.

Related project directories:

```text
lib/
├── app/
├── core/
│   └── api/
└── features/
    ├── auth/
    └── goals/
```

### Student 2 — Кенжебай Жарқын

Main areas of responsibility:

- Exchange Rates feature.
- Financial Lessons feature.
- Settings feature.
- Local storage functionality.
- Shared UI components.
- Offline data handling where supported.
- Assistance with testing and documentation.

Related project directories:

```text
lib/
├── core/
│   ├── storage/
│   └── ui/
└── features/
    ├── rates/
    ├── lessons/
    └── settings/
```

## 3. Project Features

FinWise includes the following main features:

| Feature | Description |
|---|---|
| Authentication | User login and session management |
| Savings Goals | Managing personal savings goals |
| Exchange Rates | Viewing currency exchange rates |
| Currency Converter | Converting amounts between currencies |
| Financial Lessons | Learning basic financial concepts |
| Quizzes | Testing knowledge of financial topics |
| Settings | Managing application preferences |

## 4. API Integrations

The application uses external APIs and local resources.

| Service | Purpose | Endpoint |
|---|---|---|
| DummyJSON | User authentication | `https://dummyjson.com/auth/login` |
| DummyJSON | Current user information | `https://dummyjson.com/auth/me` |
| ExchangeRate-API | Currency exchange rates | `https://open.er-api.com/v6/latest/{BASE}` |
| MockAPI | Savings Goals data | `https://6b1070aac997849d0c51ca16.mockapi.io/api/v1/goals` |
| Local JSON | Financial lessons data | `assets/lessons/lessons.json` |

`{BASE}` represents the selected base currency, such as USD or EUR.

## 5. Development Tools

The project uses:

- Flutter — cross-platform application framework.
- Dart — main programming language.
- Android Studio / Visual Studio Code — development environments.
- Git and GitHub — version control and collaboration.
- REST APIs — communication with external services.
- JSON — data exchange and local lesson storage.

## 6. Team Collaboration Rules

To keep development organized, the team should follow these rules:

1. Each student should work mainly in their assigned feature directories.
2. Before making changes, synchronize the local repository with the latest version.
3. Use meaningful commit messages.
4. Do not commit generated build files or private credentials.
5. Test changes before pushing them to GitHub.
6. Inform the other team member about changes to shared files.
7. Review integration changes before merging them into the main branch.

## 7. Git Workflow

Recommended workflow:

```bash
# Get the latest changes
git pull origin main

# Check changed files
git status

# Add changes
git add .

# Commit changes
git commit -m "Describe your changes"

# Push changes
git push origin main
```

For larger tasks, team members can use separate branches and merge their changes through pull requests.

## 8. Project Information

| Property | Value |
|---|---|
| Project Name | FinWise |
| Version | 1.1.0+2 |
| Framework | Flutter |
| Language | Dart |
| Android Application ID | `kz.kbtu.finwise` |
| Architecture | Feature-based architecture with domain, data and presentation layers |
| Repository | Add the team's GitHub repository URL |

---

**FinWise** is a student project focused on helping users manage savings goals, explore exchange rates and improve their financial knowledge.
