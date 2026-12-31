# Task 3 Report: Garden and memorial screens

## Delivered

- Replaced the scaffold placeholder with a repository-backed garden, including the empty state, memorial cards, and add flow.
- Added create/edit memorial form validation and persistence, plus a detail screen with pet information, remembrance, flower/memory controls, and confirmed deletion.
- Wired `main()` to open `SqfliteJournalRepository`; the app smoke test now injects an in-memory fake repository.
- Covered the garden, form, and detail flows with widget tests.
- Covered the memorial artwork's fixed “MAPLE” engraving with the selected pet's name so it is not shown as another pet's name.

The flower and memory-book controls are present but intentionally not navigated yet; those flows belong to Task 4.

## Verification

- Focused: `flutter test test/screens/garden_screen_test.dart test/screens/memorial_screen_test.dart test/screens/memorial_form_screen_test.dart` — passed.
- Full suite: `flutter test` — passed.
- Static analysis: `flutter analyze` — passed with no issues.
