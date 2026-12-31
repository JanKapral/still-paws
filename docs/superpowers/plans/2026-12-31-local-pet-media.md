# Local Pet Photos, Audio, and Video Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let a person attach, view/play, export, and remove selected photos, videos, and audio keepsakes stored only on the device.

**Architecture:** Keep media bytes in the app's private support directory and store attachment metadata in SQLite. Add a picker/recorder boundary so widget tests can fake platform access; copy selected media into app storage and provide explicit share/export and delete actions.

**Tech Stack:** Flutter/Dart, `sqflite`, `path_provider`, `image_picker`, `record`, `audioplayers`, `video_player`, `share_plus`, Flutter widget tests, `sqflite_common_ffi`.

**Spec:** `docs/superpowers/specs/2026-12-30-still-here-design.md` plus the requested local-media scope. This is a follow-on after the initial text-only version, not a change to that version's “No photo or video attachments” boundary.

**Integration order:** For a combined rollout, add this after the keepsake-kind migration and before timeline/garden persistence. Keep all schema changes in one ordered SQLite upgrade chain; rituals are independent.

## Global Constraints

- Persist data only on the device; do not require network access, accounts, or sync.
- Do not send journal content, media, or usage analytics over the network.
- Ask for platform permissions only when the person starts the related action; explain photo-library and microphone use.
- Keep existing text-only memories valid and usable when no media permission is granted.
- Do not store media in a public gallery by default; export/share only after an explicit user action.

## Review Focus

- Denied or unavailable permissions leave existing memories unchanged and show a useful recovery path; test the picker/recorder boundary with fakes.
- Unsupported or corrupt selections are rejected without a partial attachment; test service validation.
- App restart resolves attachments from their private relative paths; test with a temporary file-backed store.
- Deleting a memory or memorial removes its attachment metadata and schedules/removes its local files; test the fake store and database cascade.
- Share/export cancellation does not delete or move the original; test in the widget flow.

---

### Task 1: Model and persist attachment metadata and files

**Files:**
- Create: `lib/models/memory_attachment.dart`
- Create: `lib/data/local_media_store.dart`
- Modify: `lib/data/journal_database.dart`
- Modify: `lib/data/journal_repository.dart`
- Modify: `test/data/journal_repository_test.dart`
- Create: `test/data/local_media_store_test.dart`
- Modify: `test/support/fake_journal_repository.dart`

**Interfaces:**
- Produces: `enum AttachmentKind { image, video, audio }`.
- Produces: `MemoryAttachment({int? id, required int memoryId, required AttachmentKind kind, required String relativePath, required String mimeType, required String fileName, required DateTime createdAt})`.
- Produces: `LocalMediaStore.copyIntoJournal({required String sourcePath, required String attachmentKey}) -> Future<String>`, `resolve(String relativePath) -> Future<File>`, and `delete(String relativePath) -> Future<void>`.
- Produces: `JournalRepository.listAttachments(int memoryId) -> Future<List<MemoryAttachment>>`, `saveAttachment(MemoryAttachment attachment) -> Future<int>`, and `deleteAttachment(int id) -> Future<void>`.
- Produces: `SqfliteJournalRepository.open({String? databasePath, LocalMediaStore? mediaStore}) -> Future<SqfliteJournalRepository>`, with a private app-support-directory store by default.

- [ ] **Step 1: Write failing tests** for metadata round-trip, isolated attachment lists per memory, copying into a temporary private directory, resolving a relative path after reopening, and deleting a file.
- [ ] **Step 2: Run** `flutter test test/data/journal_repository_test.dart test/data/local_media_store_test.dart`; expect the new APIs and migration tests to fail.
- [ ] **Step 3: Add the attachment table and migration.** The recommended combined rollout follows the keepsake plan (schema v2); add `attachments` in schema v3 and include it in new-database creation. Store relative paths, never absolute device paths.
- [ ] **Step 4: Implement the store and repository APIs.** Delete file bytes and metadata through the repository's injected store; add orphan-file cleanup for files no longer referenced by metadata, and surface file/database failures instead of reporting a successful save or delete.
- [ ] **Step 5: Verify** legacy memory rows, attachment isolation, file-backed reopen, and cleanup tests; then commit.

### Task 2: Add media selection, audio capture, playback, and export

**Files:**
- Create: `lib/data/media_capture_service.dart`
- Create: `lib/screens/media_attachment_controls.dart`
- Modify: `lib/screens/memory_form_screen.dart`
- Modify: `lib/screens/memory_book_screen.dart`
- Modify: `pubspec.yaml`
- Modify: `ios/Runner/Info.plist`
- Modify: `android/app/src/main/AndroidManifest.xml`
- Modify: `test/screens/memory_book_screen_test.dart`
- Create: `test/support/fake_media_capture_service.dart`

**Interfaces:**
- Produces: `MediaCaptureService.pickImageOrVideo() -> Future<XFile?>`, `startAudioRecording() -> Future<void>`, `stopAudioRecording() -> Future<String?>`, and `shareAttachment(MemoryAttachment attachment) -> Future<void>`.
- Consumes: `MemoryAttachment`, `JournalRepository` attachment methods, and `LocalMediaStore` from Task 1.

- [ ] **Step 1: Write widget tests** for adding a picked image/video, recording then replaying an audio keepsake, removing an attachment, and opening the explicit share/export action.
- [ ] **Step 2: Run** `flutter test test/screens/memory_book_screen_test.dart`; expect new attachment controls to be absent.
- [ ] **Step 3: Add platform packages and permission explanations.** Use the system photo picker for existing photos/videos and the microphone only for audio recording; do not request camera, location, or network permissions. Add the iOS photo-library and microphone usage descriptions in `ios/Runner/Info.plist`, and the Android microphone permission in `android/app/src/main/AndroidManifest.xml`.
- [ ] **Step 4: Implement the capture boundary and UI.** Copy accepted files into private storage, show image/video/audio previews in the pet-specific book, and share a copy without moving the journal original.
- [ ] **Step 5: Verify** permission denial, cancellation, successful selection/recording, deletion, and share cancellation using fakes; run `flutter test test/screens/memory_book_screen_test.dart test/data/journal_repository_test.dart`.
- [ ] **Step 6: Commit** platform configuration, dependencies, media services, UI, and tests.

### Task 3: Verify device behavior and lifecycle cleanup

**Files:**
- Verify: `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`
- Verify: `lib/data/local_media_store.dart`, `lib/data/journal_repository.dart`
- Test: `test/data/journal_repository_test.dart`
- Test: `test/data/local_media_store_test.dart`
- Test: `test/screens/memory_book_screen_test.dart`

**Interfaces:**
- Consumes: the media capture, store, and repository interfaces from Tasks 1–2.
- Produces: tested lifecycle behavior for deleting a memory with attachments and deleting a memorial with memories and attachments.

- [ ] **Step 1: Add regression tests** for memory deletion, memorial cascade deletion, partial file-cleanup failure, and startup orphan cleanup.
- [ ] **Step 2: Run** `flutter test test/data/journal_repository_test.dart test/data/local_media_store_test.dart test/screens/memory_book_screen_test.dart`.
- [ ] **Step 3: Exercise on iOS and Android** with media permission granted, denied, and revoked; confirm all originals remain app-private unless explicitly shared.
- [ ] **Step 4: Commit** any lifecycle fixes and tests.
