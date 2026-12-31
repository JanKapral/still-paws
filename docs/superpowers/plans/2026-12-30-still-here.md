# Still Here Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Flutter app that lets people preserve text memories of deceased pets in an on-device journal styled after the supplied Figma.

**Architecture:** A Material Flutter app with a small SQLite-backed journal repository, immutable memorial and memory models, and screen-level forms for CRUD. The garden, memorial, memory book, and flower confirmation screens use exported Figma artwork and a shared theme; no network service or account is involved.

**Tech Stack:** Flutter/Dart, `sqflite` for iOS/Android persistence, `sqflite_common_ffi` for repository tests, Flutter widget tests.

**Spec:** `docs/superpowers/specs/2026-12-30-still-here-design.md`

**Design source:** https://www.figma.com/design/L4Z8Z4xMzCHJSBTaH9OgPz/Untitled?node-id=0-1&p=f&t=A7e05ZGIgu727d5v-0

## Global Constraints

- Start from the currently empty repository and create a Flutter iOS/Android project.
- Persist data only on the device; do not require network access or sign-in.
- Use the supplied Figma as the source for layout, copy, colors, typography, and decorative artwork.
- No accounts, cloud service, cross-device sync, public profiles, or social features.
- No photo or video attachments in this first version; the Figma's artwork is decorative rather than user content.
- Do not pre-populate a new user's journal with Maple as if Maple were their pet. Use Maple as design/sample content only; first launch should invite the person to add a memorial.
- Do not send journal content or usage analytics over the network.
- The reference frames are 390 × 844 px.

## Review Focus

- First launch must be genuinely empty, not a pre-filled Maple record; pin this in the Task 1 app smoke widget test.
- Blank or whitespace-only required pet names, memory titles, and memory bodies must not save; pin these in the Task 3 and Task 4 form tests.
- A birth date later than a death date must be rejected when both are supplied; pin this in the Task 3 memorial-form test.
- A memory must remain attached to its own pet when multiple memorials exist; pin this in the Task 4 memory-book widget test.
- Deleting a memorial must remove its memories as one operation; pin this in the Task 2 repository test.

---

### Task 1: Scaffold the Flutter app and Figma visual foundation

**Design source:** https://www.figma.com/design/L4Z8Z4xMzCHJSBTaH9OgPz/Untitled?node-id=0-1&p=f&t=A7e05ZGIgu727d5v-0

**Files:**
- Create: Flutter project files via `flutter create --platforms=android,ios .`
- Create: `lib/main.dart`
- Create: `lib/app.dart`
- Create: `lib/theme/app_theme.dart`
- Create: `assets/images/garden_scene.png`, `assets/images/memorial_scene.png`, `assets/images/sleeping_pet.png`
- Modify: `pubspec.yaml`
- Test: `test/app_test.dart`

**Interfaces:**
- Produces: a temporary `StillHereApp()` in `lib/app.dart` with a themed empty-garden smoke screen; Task 3 replaces the placeholder with the repository-backed `GardenScreen`.
- Produces: `AppTheme.light` in `lib/theme/app_theme.dart`.

- [ ] **Step 1: Scaffold and add the failing app smoke test**

Run `flutter create --platforms=android,ios .`, then add `test/app_test.dart` with `testWidgets('starts with an empty garden', ...)`. Pump the generated `MyApp`, assert the visible “The garden” heading and “Add a memorial” action, and assert there is no “Maple” record. The test should initially fail because the generated counter screen does not implement the garden.

- [ ] **Step 2: Run the smoke test and verify it fails**

Run: `flutter test test/app_test.dart --plain-name 'starts with an empty garden'`
Expected: FAIL because the starter app does not show the garden or its add action.

- [ ] **Step 3: Add the shared theme and temporary app entry point**

Implement `AppTheme.light` with the Figma's warm cream background, forest-green primary color, restrained terracotta labels, serif display typography, and rounded outlined surfaces. Implement `StillHereApp()` and a temporary empty-garden smoke screen so the scaffold is runnable before the repository exists. Update `main()` and `test/app_test.dart` to use `StillHereApp()`. Register the Figma artwork in `pubspec.yaml`; keep the first-run garden empty.

- [ ] **Step 4: Add the exported decorative Figma artwork**

Export the garden woodland, memorial stone, and sleeping-pet illustrations from the supplied Figma into `assets/images/`. Render them as bundled assets, not remote URLs. Add an asset loading assertion to `test/app_test.dart`.

- [ ] **Step 5: Run the smoke test**

Run: `flutter test test/app_test.dart`
Expected: PASS with an empty first-run garden and all referenced assets available.

- [ ] **Step 6: Commit**

```bash
git add pubspec.yaml lib/main.dart lib/app.dart lib/theme/app_theme.dart assets/images test/app_test.dart
git commit -m "feat: scaffold Still Here Flutter app" -m "Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>"
```

### Task 2: Implement local SQLite journal storage

**Files:**
- Create: `lib/models/memorial.dart`
- Create: `lib/models/memory_entry.dart`
- Create: `lib/data/journal_database.dart`
- Create: `lib/data/journal_repository.dart`
- Modify: `pubspec.yaml`
- Test: `test/data/journal_repository_test.dart`

**Interfaces:**
- Produces: `Memorial({int? id, required String name, String? speciesOrBreed, DateTime? birthDate, DateTime? deathDate, String? remembrance})`.
- Produces: `MemoryEntry({int? id, required int memorialId, required String title, required DateTime occurredOn, required String body})`.
- Produces: `abstract interface class JournalRepository` with `Future<List<Memorial>> listMemorials()`, `Future<Memorial?> getMemorial(int id)`, `Future<int> saveMemorial(Memorial memorial)`, `Future<void> deleteMemorial(int id)`, `Future<List<MemoryEntry>> listMemories(int memorialId)`, `Future<int> saveMemory(MemoryEntry entry)`, and `Future<void> deleteMemory(int id)`.
- Produces: `SqfliteJournalRepository.open({String? databasePath})`, an implementation of `JournalRepository`.

- [ ] **Step 1: Write repository tests**

In `test/data/journal_repository_test.dart`, initialize `sqflite_common_ffi`'s `databaseFactoryFfi` and use an in-memory database for CRUD tests. Cover creating/listing a memorial, editing it, storing a memory for the correct memorial, reopening a temporary file-backed database and reading saved data, and deleting a memorial with its memories. Include two memorials and assert each `listMemories(id)` returns only that pet's entries.

- [ ] **Step 2: Run the repository tests and verify they fail**

Run: `flutter test test/data/journal_repository_test.dart`
Expected: FAIL because the models and repository are not implemented.

- [ ] **Step 3: Add models and SQLite schema**

Add the model fields and value conversion methods plus the `JournalRepository` interface. In `journal_database.dart`, create `memorials` and `memories` tables; make `memories.memorial_id` a foreign key with `ON DELETE CASCADE`, and enable SQLite foreign keys.

- [ ] **Step 4: Implement `JournalRepository` CRUD**

Implement `SqfliteJournalRepository.open`, inserts and updates in `saveMemorial` and `saveMemory`, ordered list queries, lookup by ID, and deletes. Ensure all reads/writes use the same initialized database and all record values are encoded/decoded consistently.

- [ ] **Step 5: Run repository tests**

Run: `flutter test test/data/journal_repository_test.dart`
Expected: PASS, including persistence after reopening and cascade deletion.

- [ ] **Step 6: Commit**

```bash
git add pubspec.yaml lib/models lib/data test/data/journal_repository_test.dart
git commit -m "feat: persist pet memorials and memories locally" -m "Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>"
```

### Task 3: Build the garden and memorial screens

**Files:**
- Create: `lib/screens/garden_screen.dart`
- Create: `lib/screens/memorial_form_screen.dart`
- Create: `lib/screens/memorial_screen.dart`
- Create: `lib/widgets/memorial_card.dart`
- Create: `test/support/fake_journal_repository.dart`
- Create: `test/screens/garden_screen_test.dart`
- Create: `test/screens/memorial_screen_test.dart`
- Create: `test/screens/memorial_form_screen_test.dart`
- Modify: `lib/app.dart`, `lib/main.dart`, `test/app_test.dart`

**Interfaces:**
- Consumes: `JournalRepository` from Task 2.
- Produces: `GardenScreen({required JournalRepository repository})`, `MemorialFormScreen({required JournalRepository repository, Memorial? memorial})`, and `MemorialScreen({required JournalRepository repository, required int memorialId})`.

- [ ] **Step 1: Write garden and memorial-form widget tests**

Assert an empty repository displays an inviting empty garden and an add action; adding a named pet creates a visible garden card; editing updates that card; deleting after confirmation removes it. Assert whitespace-only names and birth-after-death dates show validation and are not saved. In `memorial_screen_test.dart`, verify the selected pet's details and both memorial actions.

- [ ] **Step 2: Run the focused widget tests and verify they fail**

Run: `flutter test test/screens/garden_screen_test.dart test/screens/memorial_screen_test.dart test/screens/memorial_form_screen_test.dart`
Expected: FAIL because the garden and memorial form do not exist.

- [ ] **Step 3: Implement the garden list and empty state**

Build the 390 × 844 reference composition using `AppTheme` and `garden_scene.png`: “Still Here,” “The garden,” the quiet-place subtitle, memorial cards, and footer. Show “Add a memorial” when empty and a compact add control when the garden has records. Render each card's name, species/breed, dates, and a route to its memorial. Replace the Task 1 placeholder with `StillHereApp({required JournalRepository repository})` and update `main()` to open `SqfliteJournalRepository`; update the app smoke test to inject `FakeJournalRepository`.

- [ ] **Step 4: Implement memorial create/edit/delete and detail**

Implement form validation for the required name and date order. Persist via the repository; reload the garden after returning. In `MemorialScreen`, show the bundled stone artwork, pet details, optional remembrance, “Leave a flower” and “Read memories” actions, and edit/delete controls with a confirmation before deletion.

- [ ] **Step 5: Run the focused widget tests**

Run: `flutter test test/screens/garden_screen_test.dart test/screens/memorial_screen_test.dart test/screens/memorial_form_screen_test.dart`
Expected: PASS for empty, create, edit, validation, and confirmed deletion behavior.

- [ ] **Step 6: Commit**

```bash
git add lib/app.dart lib/main.dart lib/screens/garden_screen.dart lib/screens/memorial_form_screen.dart lib/screens/memorial_screen.dart lib/widgets/memorial_card.dart test/app_test.dart test/support/fake_journal_repository.dart test/screens/garden_screen_test.dart test/screens/memorial_screen_test.dart test/screens/memorial_form_screen_test.dart
git commit -m "feat: add garden and memorial management" -m "Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>"
```

### Task 4: Build memory-book and flower flows

**Files:**
- Create: `lib/screens/memory_book_screen.dart`
- Create: `lib/screens/memory_form_screen.dart`
- Create: `lib/screens/flower_confirmation_screen.dart`
- Create: `test/screens/memory_book_screen_test.dart`
- Create: `test/screens/flower_confirmation_screen_test.dart`
- Modify: `lib/screens/memorial_screen.dart`

**Interfaces:**
- Consumes: `JournalRepository`, `MemoryEntry`, `MemorialScreen`, and the `AppTheme` from earlier tasks.
- Produces: `MemoryBookScreen({required JournalRepository repository, required Memorial memorial})`, `MemoryFormScreen({required JournalRepository repository, required int memorialId, MemoryEntry? entry})`, and `FlowerConfirmationScreen({required String petName, required VoidCallback onReadMemories})`.

- [ ] **Step 1: Write memory-book and flower-flow widget tests**

Cover an empty memory book, adding a dated title/body, editing and deleting an entry after confirmation, and a two-pet case where one pet's memories never appear in the other's book. Assert “Leave a flower” opens the pet-named confirmation, “Return to the garden” returns to the garden without creating a flower count, and “Read memories” opens that same pet's memory book.

- [ ] **Step 2: Run the focused widget tests and verify they fail**

Run: `flutter test test/screens/memory_book_screen_test.dart test/screens/flower_confirmation_screen_test.dart`
Expected: FAIL because these screens and actions do not exist.

- [ ] **Step 3: Implement memory entry create/edit/delete**

Add a form with required, non-whitespace title and body plus a date defaulted to today. Save through the repository using the selected memorial ID; provide an empty-state prompt and ordered cards showing the date, title, and body. Confirm before deleting.

- [ ] **Step 4: Implement the Figma memory book and flower confirmation**

Recreate “Memory book,” its subtitle and keepsake cards, using `sleeping_pet.png` and the shared theme. Implement the daisy tribute confirmation with the selected pet's name, “Return to the garden,” and “Read memories”; wire `onReadMemories` to push that pet's memory book and return-to-garden to pop to the root garden route. Connect the memorial actions to these screens.

- [ ] **Step 5: Run the focused widget tests**

Run: `flutter test test/screens/memory_book_screen_test.dart test/screens/flower_confirmation_screen_test.dart`
Expected: PASS, including pet isolation and navigation.

- [ ] **Step 6: Commit**

```bash
git add lib/screens/memorial_screen.dart lib/screens/memory_book_screen.dart lib/screens/memory_form_screen.dart lib/screens/flower_confirmation_screen.dart test/screens/memory_book_screen_test.dart test/screens/flower_confirmation_screen_test.dart
git commit -m "feat: add memory books and flower tribute" -m "Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>"
```

### Task 5: Verify integrated mobile app

**Files:**
- Modify only files exposed by integration fixes.
- Test: `test/`

**Interfaces:**
- Consumes: completed screens, models, repository, and assets from Tasks 1–4.
- Produces: integrated iOS/Android app behavior with a clean test and analysis run.

- [ ] **Step 1: Run all tests and static analysis**

Run: `flutter test && flutter analyze`
Expected: all tests pass and analysis reports no errors.

- [ ] **Step 2: Build both mobile targets**

Run: `flutter build apk --debug && flutter build ios --simulator`
Expected: both builds complete successfully. If the environment still has no Flutter SDK or simulator tooling, report the exact unavailable command and do not claim a successful build.

- [ ] **Step 3: Check the app at phone sizes**

Run the app on an available simulator or device, verify navigation and saved data after relaunch, and compare the four implemented screens with the 390 × 844 Figma references. Correct only directly related visual or interaction defects, then rerun the affected tests.

- [ ] **Step 4: Commit any integration fixes**

```bash
git add <changed-files>
git commit -m "test: verify Still Here mobile flows" -m "Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>"
```
