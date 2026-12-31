# Personal Garden Customization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let people personalize the garden background and each pet's memorial artwork, palette, and plant using bundled, accessible choices.

**Architecture:** Use curated local appearance catalogs rather than arbitrary color input. Persist artwork/palette/plant IDs on each `Memorial` and one shared garden-background ID in a SQLite settings row; render those IDs through the existing garden, card, and memorial artwork widgets.

**Tech Stack:** Flutter/Dart, `material_ui`, `sqflite`, bundled Flutter assets, Flutter widget tests, `sqflite_common_ffi`.

**Spec:** `docs/superpowers/specs/2026-12-30-still-here-design.md` plus the requested personal-garden scope.

**Integration order:** For a combined rollout, add this after keepsakes, media, and timeline. Reuse the timeline plan's `app_settings` table when present; keep all schema changes in one ordered SQLite upgrade chain.

## Global Constraints

- Keep appearance data and artwork on-device; do not require network access or sign-in.
- Preserve the warm, quiet visual language and accessible controls of `AppTheme`.
- Use bundled assets and curated preset IDs; do not fetch remote images or upload personal data.
- Existing memorials receive the current “classic” look after migration.
- Individual pet appearance is per memorial; the garden background is shared across the user's garden.

## Review Focus

- Existing version-1 memorials load with the classic appearance and remain editable; test database migration/reopen.
- Appearance selection for one pet does not change another pet's choices; test repository and garden widgets.
- Unknown stored preset IDs fall back to classic bundled choices instead of causing an asset error; test catalog resolution.
- Every palette keeps readable text contrast; test all registered palette pairs against a 4.5:1 body-text contrast threshold.
- A background or artwork selection remains after app restart; test file-backed repository persistence.

---

### Task 1: Add appearance catalogs and local persistence

**Files:**
- Create: `lib/models/garden_settings.dart`
- Create: `lib/data/garden_appearance_catalog.dart`
- Modify: `lib/models/memorial.dart`
- Modify: `lib/data/journal_database.dart`
- Modify: `lib/data/journal_repository.dart`
- Modify: `test/data/journal_repository_test.dart`
- Modify: `test/support/fake_journal_repository.dart`

**Interfaces:**
- Produces: `Memorial.artworkId`, `paletteId`, and `plantId`, each defaulting to the current classic look.
- Produces: `GardenSettings({String backgroundId = 'woodland'})`.
- Produces: `ArtworkOption({required String id, required String label, required String assetPath})`, `PaletteOption({required String id, required String label, required Color surface, required Color foreground, required Color accent})`, `PlantOption({required String id, required String label, required IconData icon})`, and `BackgroundOption({required String id, required String label, required Color color, String? assetPath})`.
- Produces: `GardenAppearanceCatalog.artworks`, `.palettes`, `.plants`, `.backgrounds`, `resolveArtwork(String id) -> ArtworkOption`, `resolvePalette(String id) -> PaletteOption`, `resolvePlant(String id) -> PlantOption`, and `resolveBackground(String id) -> BackgroundOption`, each returning a classic fallback for unknown IDs.
- Produces: `JournalRepository.getGardenSettings() -> Future<GardenSettings>` and `saveGardenSettings(GardenSettings settings) -> Future<void>`.

- [ ] **Step 1: Write repository tests** for the classic defaults on old rows, round-trip appearance IDs, isolated per-pet settings, and the shared garden background.
- [ ] **Step 2: Run** `flutter test test/data/journal_repository_test.dart`; expect the new persistence cases to fail.
- [ ] **Step 3: Add the schema migration.** In the recommended combined rollout after keepsake, media, and timeline migrations, add per-memorial IDs as schema v5. Store the shared background in `app_settings` under `garden.background_id`; create the key/value table in this migration only if the timeline plan has not already created it.
- [ ] **Step 4: Implement curated catalogs.** Include only bundled asset IDs; validate palette foreground/background pairs meet the 4.5:1 body-text contrast threshold.
- [ ] **Step 5: Update the fake repository and verify** old database migration, unknown-ID fallback, and file-backed persistence; commit.

### Task 2: Build the appearance editor

**Files:**
- Create: `lib/screens/garden_appearance_screen.dart`
- Modify: `lib/screens/memorial_screen.dart`
- Modify: `lib/screens/garden_screen.dart`
- Create: `test/screens/garden_appearance_screen_test.dart`

**Interfaces:**
- Produces: `GardenAppearanceScreen({required JournalRepository repository, required Memorial memorial})`.
- Consumes: `GardenSettings`, `GardenAppearanceCatalog`, and repository methods from Task 1.

- [ ] **Step 1: Write widget tests** for preview/select/save of artwork, palette, plant, and shared background; verify cancel leaves persisted settings unchanged.
- [ ] **Step 2: Run** `flutter test test/screens/garden_appearance_screen_test.dart`; expect appearance selection tests to fail.
- [ ] **Step 3: Implement a preview-first editor** opened from the memorial screen, with separate per-pet and shared-background sections, curated options, and a visible restore-default action.
- [ ] **Step 4: Verify** saving, canceling, classic reset, and independent memorial settings; commit the editor and tests.

### Task 3: Apply appearance choices throughout the app

**Files:**
- Modify: `lib/widgets/memorial_artwork.dart`
- Modify: `lib/widgets/memorial_card.dart`
- Modify: `lib/screens/garden_screen.dart`
- Modify: `lib/screens/memorial_screen.dart`
- Modify: `test/screens/garden_screen_test.dart`
- Modify: `test/screens/memorial_screen_test.dart`

**Interfaces:**
- Produces: `MemorialArtwork` and `MemorialCard` rendering the selected catalog IDs with classic fallbacks.
- Consumes: persisted appearance settings from Tasks 1–2.

- [ ] **Step 1: Add widget tests** proving the selected background, per-pet artwork, palette, and plant are rendered and survive navigation away/back.
- [ ] **Step 2: Implement rendering** through catalog-resolved assets and palette values. Use the existing `assets/images/memorial_scene.png`, `assets/images/sleeping_pet.png`, and `assets/images/garden_scene.png` for the first bundled choices; use local plant icons and color presets rather than requiring new artwork files. Retain the current default when no customization exists.
- [ ] **Step 3: Run** `flutter test test/screens/garden_screen_test.dart test/screens/memorial_screen_test.dart test/screens/garden_appearance_screen_test.dart test/data/journal_repository_test.dart`.
- [ ] **Step 4: Verify** no network assets are used and all catalog asset paths exist; commit the renderer and regression tests.
