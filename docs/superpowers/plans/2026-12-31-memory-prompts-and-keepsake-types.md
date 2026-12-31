# Memory Prompts and Keepsake Types Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Help people start and organize memories with optional prompts and keepsake types, stored only on-device.

**Architecture:** Add a `MemoryKind` value to the existing SQLite-backed `MemoryEntry`, with a default that keeps existing records readable. Keep prompt text in a bundled Dart catalog; the form displays prompts as optional inspiration and does not insert or overwrite the user's writing.

**Tech Stack:** Flutter/Dart, `material_ui`, `sqflite`, Flutter widget tests, `sqflite_common_ffi`.

**Spec:** `docs/superpowers/specs/2026-12-30-still-here-design.md` plus the requested memory-prompt and keepsake-type scope.

**Integration order:** For a combined rollout, use prompts, media, timeline, then garden customization; rituals are independent. Keep all schema changes in one ordered SQLite upgrade chain.

## Global Constraints

- Persist data only on the device; do not require network access or sign-in.
- Do not send journal content or usage analytics over the network.
- Keep title and body required, and preserve the existing whitespace validation.
- This is a follow-on to the initial text-journal version; keep existing memories and the current memory-book flow working.

## Review Focus

- A version-1 database row with no kind reads as `MemoryKind.story`; test migration and reopening in `test/data/journal_repository_test.dart`.
- An unrecognized stored kind does not crash the memory book; test decoding in `test/data/journal_repository_test.dart`.
- Selecting a prompt never overwrites text already entered; test in `test/screens/memory_book_screen_test.dart`.
- Editing an existing entry retains its kind; test in `test/screens/memory_book_screen_test.dart`.
- Prompt selection is optional and does not weaken required title/body validation; test empty submission in `test/screens/memory_book_screen_test.dart`.

---

### Task 1: Persist a keepsake kind

**Files:**
- Modify: `lib/models/memory_entry.dart`
- Modify: `lib/data/journal_database.dart`
- Modify: `lib/data/journal_repository.dart`
- Modify: `test/data/journal_repository_test.dart`
- Modify: `test/support/fake_journal_repository.dart`

**Interfaces:**
- Produces: `enum MemoryKind { story, letter, recipe, note }`.
- Produces: `MemoryEntry.kind`, defaulting to `MemoryKind.story`.
- Consumes: the existing `MemoryEntry` and `JournalRepository` CRUD interfaces.

- [ ] **Step 1: Write repository tests** for persisting each kind, decoding a legacy row without `kind`, and falling back to `story` for an unknown stored value.
- [ ] **Step 2: Run the focused repository tests** with `flutter test test/data/journal_repository_test.dart`; expect the new cases to fail.
- [ ] **Step 3: Add the kind column and migration.** The current schema is version 1; include `kind TEXT NOT NULL DEFAULT 'story'` in new databases and add the version-1-to-2 upgrade for existing ones. Encode/decode enum names in `MemoryEntry`.
- [ ] **Step 4: Update the fake repository** to preserve `kind` on saves, then rerun the focused repository tests and expect them to pass, including file-backed reopen.
- [ ] **Step 5: Commit** the model, migration, repository, fake, and tests.

### Task 2: Add the local prompt catalog and form controls

**Files:**
- Create: `lib/data/memory_prompts.dart`
- Modify: `lib/screens/memory_form_screen.dart`
- Modify: `test/screens/memory_book_screen_test.dart`

**Interfaces:**
- Produces: `MemoryPrompt({required String id, required MemoryKind kind, required String text})`.
- Produces: `List<MemoryPrompt> promptsFor(MemoryKind kind)`.
- Consumes: `MemoryKind` from Task 1.

- [ ] **Step 1: Write widget tests** for choosing a keepsake kind, seeing relevant prompts for funny habits, favorite places, sounds, routines, and firsts, and saving a written entry without choosing a prompt.
- [ ] **Step 2: Run** `flutter test test/screens/memory_book_screen_test.dart`; expect the new controls and cases to fail.
- [ ] **Step 3: Implement the bundled catalog and form.** Show kind choices and “Try a prompt” suggestions. Selecting a prompt changes only the displayed inspiration; it must not modify the title or body controller.
- [ ] **Step 4: Verify** prompt selection, kind persistence after save/edit, and existing required-field errors with the focused widget test.
- [ ] **Step 5: Commit** the prompt catalog, form, and tests.

### Task 3: Make keepsake types visible in the memory book

**Files:**
- Modify: `lib/screens/memory_book_screen.dart`
- Modify: `test/screens/memory_book_screen_test.dart`
- Verify: `test/data/journal_repository_test.dart`

**Interfaces:**
- Consumes: `MemoryKind` and `MemoryPrompt` from Tasks 1–2.
- Produces: a visible, accessible keepsake-kind label on each memory card.

- [ ] **Step 1: Add widget tests** that distinguish a letter, recipe, and ordinary story in the book and verify pet-specific memory filtering remains unchanged.
- [ ] **Step 2: Run** `flutter test test/screens/memory_book_screen_test.dart`; expect the kind-label assertions to fail.
- [ ] **Step 3: Render the kind label** on each card without changing its date/title/body ordering or empty state.
- [ ] **Step 4: Run** `flutter test test/screens/memory_book_screen_test.dart test/data/journal_repository_test.dart`; expect all existing and new cases to pass.
- [ ] **Step 5: Commit** the memory-book display and tests.
