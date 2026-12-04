# Decisions

One line each: **decision** — why — rejected alternative — owner.

1. **Layers per feature: `domain/` (models + repository interfaces), `data/` (Http… and Fake…), `presentation/` (notifier + screens); `app/dependencies.dart` is the only file that wires data to presentation** — screens never see http and fakes swap in one place — rejected: one global `repositories/` folder — A.
2. **`ApiException` is a sealed class and every message comes from one exhaustive `switch`** — a new failure type does not compile until each screen handles it — rejected: string error codes — A.
3. **`ApiClient` gets the token reader only for our own backends (auth, goals), not for the rates API** — the bearer token must never reach a third-party host — rejected: one shared client with an interceptor for all hosts — A.
4. **A 401 is published on `SessionEvents` and `AuthNotifier` signs out; the app pops to the first route** — any client in any feature can end the session without knowing about auth — rejected: each screen checking for 401 — A.
5. **Goals use page/limit paging from MockAPI with infinite scroll; MockAPI's 404 on an empty page is treated as "no more"** — it is the API's own paging (F4), and MockAPI answers 404 instead of `[]` — rejected: fetch all and slice in memory — A.
6. **Every write returns `(value, ApiException?)` instead of throwing** — screens show the message without try/catch and buttons re-enable in `finally` — rejected: rethrowing to the widget — A.
7. **Notifiers are provided above `MaterialApp`, and `_notify()` is a no-op after dispose** — a request in flight when the user leaves a screen still updates the list and never calls a disposed listener — rejected: creating the notifier inside each screen — A.
8. **Rates: network first, on any `ApiException` fall back to the file cache and mark the data stale with its age** — the catalogue works offline (F9) — rejected: cache first then network (shows old rates even when online) — B.
9. **Cache is one JSON file per base currency with `savedAt` inside the file** — the age survives restarts and is parsed back without a package — rejected: Hive/sqflite for one document — B.
10. **Token in `flutter_secure_storage`, settings and lesson progress in `shared_preferences`, rates in a file** — secret vs small vs whole document — rejected: everything in SharedPreferences — B.
11. **Lessons are bundled as a JSON asset, not fetched** — they must work on the very first launch with no network — rejected: a second MockAPI resource for lessons — B.
12. **The join (goal × rates) lives in a domain model `GoalInBase`, not in a widget** — it is testable without Flutter and reused by the summary and the detail — rejected: computing it inside `build()` — A.
13. **`USE_FAKES` fakes share one `FakeNetwork` with fixed latency and an offline switch** — offline paths can be demonstrated on the exam machine with no Wi-Fi tricks — rejected: random delays/failures (not deterministic) — B.
14. **Domain uses its own `AppThemeMode`, mapped to Flutter's `ThemeMode` in `app.dart`** — keeps `domain/` free of Flutter imports so `tool/check_layers.sh` stays empty — rejected: storing `ThemeMode` directly — B.
15. **Adaptive breakpoint 600 px via `LayoutBuilder` on Home (rail), Goals (master-detail), Rates and Lessons (grid)** — one breakpoint is easy to explain and test — rejected: `MediaQuery` width checks per widget — B.
