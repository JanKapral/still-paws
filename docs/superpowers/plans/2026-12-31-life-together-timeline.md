# Life Together Timeline Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a pet-specific timeline for adoption days, birthdays, trips, and other meaningful moments, with optional local reminders.

**Architecture:** Store date-only timeline events in SQLite, separate from free-form memory entries. Keep reminders local and disabled by default; request notification permission only after a person enables a reminder, and provide both per-event control and a global pause.

**Tech Stack:** Flutter/Dart, `material_ui`, `sqflite`, `flutter_local_notifications`, `timezone`, Flutter widget tests, `sqflite_common_ffi`.

**Spec:** `docs/superpowers/specs/2026-12-30-still-here-design.md` plus the requested life-together timeline scope.

**Integration order:** For a combined rollout, add timeline after keepsakes and media, and before garden customization. Reuse one ordered SQLite upgrade chain; rituals are independent.

## Global Constraints

- Persist journal data only on the device; do not require network access or sign-in.
- Do not send journal content or usage analytics over the network.
- Reminders are optional, off by default, easy to pause, and scheduled locally rather than through push services.
- Keep event dates independent of the pet's optional birth and passing dates.
- Keep notification text generic so a locked screen does not expose a pet name or private event details.

## Review Focus

- Events never appear under another pet; test repository filtering and the timeline screen.
- Date-only events do not shift by one day across timezone or daylight-saving changes; test serialization and date rendering.
- Notification permission denial leaves the event saved with reminders off and a clear retry path; test with a fake scheduler.
- Pausing reminders cancels scheduled notices and resuming schedules only enabled future events; test scheduler calls.
- An annual Feb. 29 event has a stable next occurrence in a non-leap year; pin the chosen date rule in the scheduler test.

---

### Task 1: Add timeline event storage

**Files:**
- Create: `lib/models/timeline_event.dart`
- Modify: `lib/data/journal_database.dart`
- Modify: `lib/data/journal_repository.dart`
- Modify: `test/data/journal_repository_test.dart`
- Modify: `test/support/fake_journal_repository.dart`

**Interfaces:**
- Produces: `enum TimelineEventKind { adoption, birthday, trip, first, custom }`.
- Produces: `TimelineEvent({int? id, required int memorialId, required TimelineEventKind kind, required String title, required DateTime occurredOn, bool repeatsAnnually = false, bool reminderEnabled = false})`.
- Produces: `JournalRepository.listTimelineEvents(int memorialId) -> Future<List<TimelineEvent>>`, `saveTimelineEvent(TimelineEvent event) -> Future<int>`, and `deleteTimelineEvent(int id) -> Future<void>`.

- [ ] **Step 1: Write repository tests** for event create/edit/delete, date-only round-trip, stable chronological ordering, and pet isolation.
- [ ] **Step 2: Run** `flutter test test/data/journal_repository_test.dart`; expect the event API tests to fail.
- [ ] **Step 3: Add `timeline_events` and the shared settings table.** For the combined rollout after the keepsake and media plans, add both as schema v4; the generic `app_settings` key/value table stores reminder pause state and can be reused by garden customization. Include both tables in new-database creation, persist date-only values, and default reminders to false.
- [ ] **Step 4: Implement event model and repository methods** and update the fake repository.
- [ ] **Step 5: Verify** repository tests, including reopening a file-backed database, then commit.

### Task 2: Build the timeline and event form

**Files:**
- Create: `lib/screens/timeline_screen.dart`
- Create: `lib/screens/timeline_event_form_screen.dart`
- Modify: `lib/screens/memorial_screen.dart`
- Modify: `test/screens/memorial_screen_test.dart`
- Create: `test/screens/timeline_screen_test.dart`

**Interfaces:**
- Produces: `TimelineScreen({required JournalRepository repository, required Memorial memorial})`.
- Produces: `TimelineEventFormScreen({required JournalRepository repository, required int memorialId, TimelineEvent? event})`.
- Consumes: `TimelineEvent` and the repository methods from Task 1.

- [ ] **Step 1: Write widget tests** for empty-state copy, adding/editing/deleting events, required title/date validation, event ordering, and a timeline button scoped to the current memorial.
- [ ] **Step 2: Run** `flutter test test/screens/timeline_screen_test.dart test/screens/memorial_screen_test.dart`; expect new-flow tests to fail.
- [ ] **Step 3: Implement the form and timeline.** Offer adoption, birthday, trip, first, and custom labels; show a quiet chronological list and no streaks or completion counts.
- [ ] **Step 4: Verify** add/edit/delete, invalid dates, empty state, and two-pet isolation; commit the screen work and tests.

### Task 3: Add opt-in local reminders

**Files:**
- Create: `lib/data/reminder_scheduler.dart`
- Create: `lib/data/local_reminder_scheduler.dart`
- Modify: `lib/data/journal_database.dart`
- Modify: `lib/data/journal_repository.dart`
- Modify: `lib/screens/timeline_event_form_screen.dart`
- Modify: `lib/screens/timeline_screen.dart`
- Create: `test/data/local_reminder_scheduler_test.dart`
- Modify: `test/screens/timeline_screen_test.dart`
- Modify: `ios/Runner/Info.plist` only if required by the selected plugin.
- Modify: `android/app/src/main/AndroidManifest.xml` only if required by the selected plugin.

**Interfaces:**
- Produces: `ReminderScheduler.schedule(TimelineEvent event) -> Future<void>`, `cancel(int eventId) -> Future<void>`, and `cancelAll() -> Future<void>`.
- Produces: `JournalRepository.remindersPaused() -> Future<bool>` and `setRemindersPaused(bool paused) -> Future<void>`, defaulting to false.
- Produces: `NotificationPermissionGateway.requestPermission() -> Future<bool>` so permission behavior can be tested without native dialogs.
- Consumes: local event records from Tasks 1–2.

- [ ] **Step 1: Write fake-scheduler tests** proving reminders default off, enabling one requests permission and schedules it, denial leaves it off, and global pause cancels notices until resumed. Add a fake permission gateway so widget tests never invoke native permission prompts.
- [ ] **Step 2: Implement scheduling** for the selected date and optional annual recurrence. Use 9:00 a.m. local time as the proposed default and “A day you chose to remember is today” as generic notice text. For Feb. 29 annual events, use Feb. 28 in non-leap years.
- [ ] **Step 3: Run** `flutter test test/data/local_reminder_scheduler_test.dart test/screens/timeline_screen_test.dart test/data/journal_repository_test.dart`.
- [ ] **Step 4: Verify on iOS and Android** that permission is not requested before opt-in and that a person can pause/resume reminders from the app. Add only required platform configuration in `ios/Runner/Info.plist` and `android/app/src/main/AndroidManifest.xml`; commit.
