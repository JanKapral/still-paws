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

## Round 1 Review Fix

- The flower and memory-book controls now show immediate “coming soon” feedback without navigating or implementing Task 4.
- Garden load failures now show a recoverable error state with a retry action.
- Save failures now show an inline error and re-enable Save so the user can retry.

### Verification

Command:

```text
flutter test test/screens/garden_screen_test.dart test/screens/memorial_form_screen_test.dart test/screens/memorial_screen_test.dart && flutter analyze
```

Output:

```text
00:00 +0: loading /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/garden_screen_test.dart
00:00 +0: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/memorial_screen_test.dart: shows selected pet details and both memorial actions
00:00 +1: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/memorial_screen_test.dart: shows selected pet details and both memorial actions
00:00 +2: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/memorial_form_screen_test.dart: whitespace-only names are rejected and not saved
00:00 +3: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/memorial_form_screen_test.dart: whitespace-only names are rejected and not saved
00:00 +4: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/memorial_form_screen_test.dart: whitespace-only names are rejected and not saved
00:00 +5: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/memorial_form_screen_test.dart: whitespace-only names are rejected and not saved
00:00 +6: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/garden_screen_test.dart: adding a memorial shows its card in the garden
00:00 +7: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/garden_screen_test.dart: adding a memorial shows its card in the garden
00:00 +8: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/garden_screen_test.dart: adding a memorial shows its card in the garden
00:00 +9: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/memorial_form_screen_test.dart: editing pre-fills the memorial details
00:01 +10: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/garden_screen_test.dart: editing a memorial updates its garden card
00:01 +11: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/memorial_form_screen_test.dart: save errors are shown and a later save can succeed
00:01 +12: /Users/honza/Code/copilot-worktrees/still-paws/jankapral-animated-guacamole/test/screens/garden_screen_test.dart: deleting a memorial requires confirmation
00:01 +13: All tests passed!
Analyzing jankapral-animated-guacamole...
No issues found! (ran in 4.5s)
```
