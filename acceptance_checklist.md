# Acceptance Checklist

Use this checklist for final manual acceptance on Windows x64.

## Environment

- [ ] Flutter SDK is available.
- [ ] Windows desktop support is enabled.
- [ ] Visual Studio C++ desktop build tools are installed.
- [ ] `flutter pub get` completes successfully.

## Automated Verification

- [ ] `flutter analyze` completes with no issues.
- [ ] `flutter test` passes all tests.
- [ ] `flutter build windows --debug` succeeds.
- [ ] `flutter build windows --release` succeeds.

## M1 Prototype

- [ ] App starts on Windows.
- [ ] Split view is visible on a wide window.
- [ ] Project sidebar shows at least one project.
- [ ] Sidebar can collapse or be hidden on compact layout.
- [ ] Selecting a task shows its details.
- [ ] Creating a task persists after restart.
- [ ] SQLite task table includes `id`, `title`, `notes`, `due_at`, `is_done`, and `project_id`.

## M2 MVP

- [ ] Quick add creates a task.
- [ ] Quick add can choose `紧急`, `高级`, or `普通` priority.
- [ ] Task details can update title and notes.
- [ ] Task details can update priority, deadline, and planned duration using hours/days/weeks/months.
- [ ] Manual delay can postpone a deadline using hours/days/weeks/months.
- [ ] Delaying a high-priority or urgent task can push lower-priority deadlines back.
- [ ] List order shows higher-priority tasks before lower-priority tasks.
- [ ] Adding a higher-priority task pushes lower-priority deadlines back by the higher-priority task duration.
- [ ] Task completion state persists.
- [ ] Right swipe toggles completed/open.
- [ ] Left swipe deletes a task.
- [ ] Undo restores a deleted task.
- [ ] Search filters tasks in real time.
- [ ] `All`, `Open`, `Today`, and `Overdue` filters show expected tasks.
- [ ] `Ctrl+N` creates a task.
- [ ] `Ctrl+F` focuses search.
- [ ] `Space` toggles the selected task completion state.
- [ ] Setting a future reminder and saving triggers an in-app reminder banner when due.
- [ ] Windows notification appears when allowed by system settings.
- [ ] Clicking or opening a reminder selects the corresponding task.

## M3 Delivery

- [ ] README explains setup, verification, and build commands.
- [ ] User manual is present.
- [ ] Acceptance report is present.
- [ ] Release build folder is present.
- [ ] Installer package is generated if MSIX/MSI tooling and signing certificate are available.
- [ ] Installer installs, launches, and uninstalls successfully.
