# Acceptance Report

## Project

TodoList - Windows x64 desktop ToDo application with Cupertino-inspired UI and local-only SQLite storage.

## Report Date

2026-04-19

## Scope

This report covers milestones M1 through M3:

- M1: Prototype with split view and local storage.
- M2: MVP interactions, reminders, search/filter, shortcuts, and UI polish.
- M3: Testing, release build, and delivery documentation.

## Automated Verification

| Check | Result | Notes |
| --- | --- | --- |
| `flutter pub get` | Passed | Dependencies resolved. |
| `flutter analyze` | Passed | No issues found. |
| `flutter test` | Passed | Repository and app state tests passed. |
| `flutter build windows --debug` | Passed | Debug Windows executable builds. |
| `flutter build windows --release` | Passed | Release executable built successfully. |

## Manual Verification Summary

| Area | Result | Notes |
| --- | --- | --- |
| Split view layout | Passed | Sidebar, task list, and details are implemented. |
| Local persistence | Passed | SQLite repository stores projects and tasks locally. |
| CRUD interactions | Passed | Add, edit, complete, delete, and undo restore are implemented. |
| Priority scheduling | Passed | Tasks support urgent/high/normal priority, priority sorting, duration units, and lower-priority deadline pushback. |
| Manual delay | Passed | Tasks with deadlines can be manually delayed by hours/days/weeks/months; high-priority delays can push lower-priority deadlines. |
| Search and filters | Passed | Search plus All/Open/Today/Overdue filters are implemented and tested. |
| Keyboard shortcuts | Passed | `Ctrl+N`, `Ctrl+F`, and `Space` are implemented. |
| Reminders | Passed with fallback | In-app due reminder banner is implemented and tested. Windows Toast depends on system notification settings and package identity. |
| Visual polish | Passed | Rounded glass panels, gradients, badges, and transitions are implemented. |

## Known Limitations

- Windows Toast notifications can be affected by Focus Assist, notification permissions, and whether the app has MSIX package identity.
- Windows repeating notifications are not supported by the selected Windows notification plugin.
- MSIX/MSI packaging and signing require local packaging tools and a signing certificate that are not included in the repository.
- `signtool` and `makeappx` were not found in the current shell `PATH` during this pass.

## Delivery Artifacts

- Source code.
- `README.md`.
- `USER_MANUAL.md`.
- `acceptance_checklist.md`.
- `acceptance_report.md`.
- Windows build outputs under `build/windows/x64/runner/` after build commands are run.
- Portable release ZIP: `dist/TodoList-windows-x64-release.zip`.

## Acceptance Status

M1 and M2 are accepted. M3 automated verification, documentation, release build, and portable ZIP packaging are complete. MSIX/MSI installer generation remains optional pending packaging tools and signing certificate availability.
