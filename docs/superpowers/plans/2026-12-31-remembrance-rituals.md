# Gentle Remembrance Rituals Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Offer a few quiet, private ways to remember a pet beyond leaving a flower, without tracking engagement or requiring a network service.

**Architecture:** Keep a bundled catalog of four ephemeral rituals—flower, candle, reflection, and favorite place—and route each to a calm confirmation/experience screen. Reuse the current flower flow; do not persist ritual counts, streaks, or location.

**Tech Stack:** Flutter/Dart, `material_ui`, Flutter widget tests.

**Spec:** `docs/superpowers/specs/2026-12-30-still-here-design.md` plus the requested gentle-remembrance-ritual scope.

**Integration order:** This plan does not change the database and can be implemented before or after the persistence-backed feature plans.

## Global Constraints

- Keep all ritual flows private and on-device.
- Do not add a backend, location permission, public post, or persistent flower/ritual count.
- Keep the existing “Leave a flower” flow working.
- Do not use streaks, quotas, guilt copy, or reminders to encourage ritual use.
- Keep every ritual optional and easy to leave.

## Review Focus

- Exiting a ritual leaves the memorial and memory repository unchanged; test with a fake repository.
- The favorite-place ritual never requests or reads location; verify platform manifests remain unchanged.
- Back navigation and the “I’m done” action return to the correct memorial/garden route; test widget navigation.
- Long pet names and large text do not overflow ritual cards or confirmation screens; test a narrow viewport and text scaling.
- Choosing a ritual is optional and the existing direct flower action remains reachable; test both entry points.

---

### Task 1: Add a local ritual catalog and chooser

**Files:**
- Create: `lib/models/ritual_kind.dart`
- Create: `lib/data/ritual_catalog.dart`
- Create: `lib/screens/ritual_chooser_screen.dart`
- Modify: `lib/screens/memorial_screen.dart`
- Create: `test/screens/ritual_chooser_screen_test.dart`
- Modify: `test/screens/memorial_screen_test.dart`

**Interfaces:**
- Produces: `enum RitualKind { flower, candle, reflection, favoritePlace }`.
- Produces: `RitualDefinition({required RitualKind kind, required String title, required String description})`.
- Produces: `RitualChooserScreen({required String petName, required ValueChanged<RitualKind> onChoose})`.
- Consumes: the current memorial-to-flower navigation.

- [ ] **Step 1: Write widget tests** for all four choices, direct flower access, pet-specific chooser copy, and returning without repository changes.
- [ ] **Step 2: Run** `flutter test test/screens/ritual_chooser_screen_test.dart test/screens/memorial_screen_test.dart`; expect chooser tests to fail.
- [ ] **Step 3: Implement the catalog and chooser** using the current theme and accessible cards. Retain the existing “Leave a flower” action and add a separate “More ways to remember” entry point.
- [ ] **Step 4: Verify** all choices and navigation, then commit the chooser and tests.

### Task 2: Implement quiet ritual experiences

**Files:**
- Create: `lib/screens/ritual_experience_screen.dart`
- Create: `test/screens/ritual_experience_screen_test.dart`
- Verify: `test/data/journal_repository_test.dart` remains unchanged by ritual flows.

**Interfaces:**
- Produces: `RitualExperienceScreen({required String petName, required RitualKind kind, required VoidCallback onDone})`.
- Consumes: `RitualKind` and `RitualDefinition` from Task 1.

- [ ] **Step 1: Write widget tests** for a digital candle, a brief optional reflection prompt, and a favorite-place reflection that asks the person to think of a place without collecting its name or location.
- [ ] **Step 2: Implement the experience screen.** Keep candle imagery symbolic and static, make every prompt skippable, and provide a clear “I’m done” return action.
- [ ] **Step 3: Test** narrow-phone layout, large text, back navigation, and repository immutability with `flutter test test/screens/ritual_chooser_screen_test.dart test/screens/ritual_experience_screen_test.dart test/screens/memorial_screen_test.dart`.
- [ ] **Step 4: Commit** the experience screen and tests.
