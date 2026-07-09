# PGold Wallet

A Flutter take-home app for viewing wallet balance, browsing transactions, and reporting suspicious activity. The API is mocked — no real network calls — but report flags and PIN attempt counts are saved locally so they survive app restarts.

## How to run

**Requirements:** Flutter SDK 3.9+ (Dart 3.9+)

```bash
# Install dependencies
flutter pub get

# Generate MobX store files (only needed after changing @observable/@action/@computed)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run

# Run unit tests
flutter test

# Build the app 
flutter build apk
```

On first launch the dashboard loads automatically. Sample transactions are already seeded — tap one to see details, or report a `successful` / `pending` transaction that doesn't already have an active report.

**Test PIN:** `1234`

**Debug failures:** tap the bug icon in the dashboard AppBar to simulate individual API errors (dashboard load, transaction not found, report submission) without breaking the rest of the app.

---

## Packages

Only these were added beyond the default Flutter SDK:

| Package | Role |
|---|---|
| `mobx` | Reactive state primitives (`@observable`, `@action`, `@computed`) for stores |
| `flutter_mobx` | `Observer` widget that rebuilds when store observables change |
| `mobx_codegen` | Dev-time code generator that produces the `.g.dart` part files for stores |
| `build_runner` | Runs `mobx_codegen` when you need to regenerate store boilerplate |
| `go_router` | Declarative routing with path params (`/transaction/:id`, `/report/:transactionId`) |
| `get_it` | Lightweight service locator — wires shared services and stores without passing them through every constructor |
| `shared_preferences` | Persists transaction report flags and PIN attempt counts across app restarts |

`flutter_lints` is in dev_dependencies from the default project template.

---

## Folder structure

```
lib/
├── main.dart                          # App entry, kicks off dashboard load
├── app/
│   ├── locator.dart                   # GetIt setup for services + stores
│   └── router.dart                    # go_router route definitions
├── core/services/
│   ├── wallet_service.dart            # Mock wallet/transaction/report API
│   ├── pin_service.dart               # Mock PIN verification
│   ├── local_storage_service.dart     # shared_preferences wrapper for persistence
│   ├── debug_config.dart              # Flags to force simulated failures
│   └── exceptions.dart                # ServerException, DuplicateReportException, etc.
├── data/models/
│   ├── transaction.dart
│   ├── user_wallet.dart
│   ├── report.dart
│   └── report_reason.dart
├── stores/
│   ├── dashboard_store.dart
│   ├── transaction_detail_store.dart
│   ├── report_store.dart
│   └── pin_store.dart
├── screens/
│   ├── dashboard/
│   ├── transaction_details/
│   └── report_transaction/
└── widgets/                           # Shared UI: cards, PIN sheet, formatters, state views
```

Models are plain Dart classes. Business rules live in stores and services, not in widgets.

---

## MobX approach

One store per feature area. Widgets stay dumb — they wrap content in `Observer`, read observables, and call store actions.

| Store | Owns |
|---|---|
| `DashboardStore` | Wallet summary, transaction list, loading/error/empty state for the home screen |
| `TransactionDetailStore` | Single transaction fetch, report eligibility (`canReport`, `reportBlockReason`) |
| `ReportStore` | Report form fields, validation, submission flow (including PIN gate) |
| `PinStore` | PIN entry, verification state, attempt limiting — singleton via GetIt, attempts persisted locally |

Stores take services through constructor injection. GetIt registers everything once in `locator.dart` so screens and the router can resolve shared instances (especially `PinStore`, which must persist attempt counts across sheet opens and app restarts).

---

## Mock backend

**`WalletService`** holds a mutable `List<Transaction>` seeded with four sample transactions. Every method waits `Duration(seconds: 1)` to mimic network latency.

- `fetchDashboard()` / `fetchTransactions()` — return wallet + transaction list
- `fetchTransactionById(id)` — looks up by id, throws `TransactionNotFoundException` if missing
- `submitTransactionReport(...)` — flips `hasActiveReport` to `true` on success; throws `DuplicateReportException` if already reported

On startup, `WalletService.init()` loads the transaction list (and report counter) from `LocalStorageService`. If nothing is saved yet, it writes the seed data. After a successful report, the updated list is saved back.

**`LocalStorageService`** is a thin wrapper around `shared_preferences` that stores:

- The transaction list as JSON (so `hasActiveReport` survives restarts)
- The report counter
- `PinStore.attemptsRemaining`

**`PinService`** also delays 1 second, then returns `true` only when the pin is `"1234"`.

**`DebugConfig`** has three static flags checked at the top of the relevant service methods:

- `forceDashboardError` — dashboard load throws `ServerException`
- `forceTransactionNotFound` — detail fetch always throws not-found
- `forceServerErrorOnReport` — report submit throws `ServerException`

Toggle them from the debug panel on the dashboard (bug icon in the AppBar).

---

## Validation

All report form rules are `@computed` properties on `ReportStore`:

- `isDescriptionValid` — description length between 20 and 250 (inclusive)
- `isFormValid` — a reason is selected **and** description is valid

The report screen reads these directly. The submit button stays disabled until `isFormValid` is true. Description errors only show once the user has typed something (`description.isNotEmpty && !isDescriptionValid`), so the field isn't red on first open.

---

## PIN flow

1. User taps **Submit Report** → `ReportStore.submit()` sets `isSubmitting` and opens `showPinBottomSheet()`
2. `PinBottomSheet` shows masked dot indicators and a numeric keypad — digits never appear as plain text
3. When 4 digits are entered, `PinStore.verifyPin()` runs against `PinService`
4. Wrong PIN: `attemptsRemaining` decrements, error message shows how many tries are left
5. Correct PIN: sheet closes with `true`, report submission continues
6. Dismissed sheet or failed PIN: submission aborts, `isSubmitting` resets
7. While verifying: full-screen semi-transparent overlay blocks all touch input
8. After 3 wrong attempts: `isBlocked` is true, keypad is replaced with a lockout message
9. `attemptsRemaining` persists across sheet opens **and app restarts** — saved to `shared_preferences` after each wrong attempt
10. `clearPin()` runs after every verification attempt so no completed PIN sits in state

---

## Edge cases

| # | Scenario | Handled? |
|---|---|---|
| 1 | Dashboard fails to load | ✅ Error view with retry |
| 2 | Empty transaction list | ✅ Dedicated empty state ("No transactions yet") |
| 3 | Pull-to-refresh on dashboard | ✅ `RefreshIndicator` calls `loadDashboard()` |
| 4 | Transaction ID not found | ✅ Error view with retry on detail screen |
| 5 | Transaction detail load failure | ✅ Same loading/error/retry pattern as dashboard |
| 6 | Report blocked — transaction `failed` | ✅ `canReport` false, specific banner message |
| 7 | Report blocked — transaction `reversed` | ✅ `canReport` false, specific banner message |
| 8 | Report blocked — already has active report | ✅ `canReport` false + service throws `DuplicateReportException` on submit |
| 9 | Report form submitted without valid reason/description | ✅ Submit disabled via `isFormValid`; inline description error when applicable |
| 10 | Duplicate report submission | ✅ Guarded in `WalletService` + `isSubmitting` double-tap guard |
| 11 | Report submission server error | ✅ Caught, user-friendly `errorMessage` shown on form |
| 12 | Wrong PIN | ✅ Attempt counter decrements, error feedback, PIN cleared |
| 13 | PIN locked after 3 failed attempts | ✅ Keypad hidden, lockout message persists across restarts until counter is cleared manually |
| 14 | PIN dismissed or failed — report not sent | ✅ `submit()` returns early; overlay/touch blocking during in-flight submit |

---

## Known trade-offs

- **Single hardcoded PIN** (`1234`) — fine for a mock, not a security model.
- **No real networking** — no `http`/`dio`, no retry backoff, no offline detection beyond what the mock throws.
- **GetIt singletons** — convenient for this scope, but stores outlive screens. `ReportStore.reset()` on screen enter/exit keeps form state from leaking between visits.
- **Artificial 1s delay on every service call** — makes loading states easy to demo, but would be stripped in production.
- **Debug flags are static** — they survive for the app session and aren't persisted; good enough for manual QA, not for automated test environments.

---

## What I'd improve with more time

- Add integration tests for the full report → PIN → success flow, not just store unit tests
- Reset or time-box PIN lockout (e.g. 15-minute cooldown) instead of locking indefinitely
- Extract a shared `AsyncScreenBody` widget — the loading/error/content pattern is repeated across three screens
- Hook up a real API client with typed error mapping, request cancellation, and timeout handling
- Add accessibility labels on the PIN keypad and screen-reader announcements for attempt warnings
- Dashboard could reflect `hasActiveReport` changes without a manual reload when returning from a successful report (reactive cache invalidation)

---

## Tests

Unit tests cover the three areas specified in the assignment — no widget tests:

```bash
flutter test
```

- `test/report_store_test.dart` — form validation + `reset()`
- `test/transaction_detail_store_test.dart` — `canReport` / `reportBlockReason` for each transaction status
- `test/pin_store_test.dart` — correct/wrong PIN, lockout, PIN clearing (uses a hand-written `FakePinService`, no mockito)
