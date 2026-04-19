# TodoList

TodoList is a Windows x64 desktop ToDo application built with Flutter. It uses a Cupertino-inspired split view, local SQLite storage, search/filter tools, keyboard shortcuts, and local reminders.

## Features

- Split view layout with a project sidebar, task list, and task details panel.
- Local-only SQLite persistence; no user data is uploaded.
- Task create, edit, complete/reopen, delete, and undo-delete flows.
- Task priorities: `紧急`, `高级`, and `普通`.
- Deadline planning with priority-aware insertion: higher-priority tasks can push lower-priority deadlines back by the inserted task's planned duration. The UI supports hours, days, weeks, and months; one month is calculated as 30 days.
- Manual delay for tasks with deadlines, using the same hours/days/weeks/months unit selector.
- Quick add input, live search, and filters for all/open/today/overdue tasks.
- Keyboard shortcuts: `Ctrl+N`, `Ctrl+F`, and `Space`.
- Local reminder scheduling with a Windows notification attempt and an in-app reminder fallback.
- Rounded cards, glass-like panels, gradients, and lightweight animations.

## Requirements

- Windows 10/11 x64.
- Flutter SDK 3.x with Windows desktop enabled.
- Visual Studio 2022 with Desktop development with C++ workload.
- Git and PowerShell.

The current development environment was verified with Flutter `3.41.7`.

## Setup

If Flutter is not visible in the current shell, add it for the session:

```powershell
$env:Path = "C:\Users\a1251\AppData\Local\Programs\FlutterSDK\flutter\bin;$env:Path"
```

Fetch dependencies:

```powershell
flutter pub get
```

Run the app:

```powershell
flutter run -d windows
```

## Verification

Run static analysis:

```powershell
flutter analyze
```

Run tests:

```powershell
flutter test
```

Build a debug Windows binary:

```powershell
flutter build windows --debug
```

Build a release Windows binary:

```powershell
flutter build windows --release
```

The release executable is generated under:

```text
build\windows\x64\runner\Release\todo_list.exe
```

Create a portable release ZIP:

```powershell
$releaseDir = Resolve-Path "build\windows\x64\runner\Release"
New-Item -ItemType Directory -Force dist | Out-Null
Compress-Archive -Path "$releaseDir\*" -DestinationPath "dist\TodoList-windows-x64-release.zip" -Force
```

## Packaging

The project currently produces a Windows release folder through Flutter. To create an MSIX/MSI installer, use your organization's preferred packaging tool and signing certificate.

Example release build command:

```powershell
flutter build windows --release
```

Example signing command for an existing MSIX:

```powershell
signtool sign /fd SHA256 /a /f <certificate.pfx> app.msix
```

MSIX/MSI generation and code signing require local tooling and certificate material that are not stored in this repository.

Current generated portable package:

```text
dist\TodoList-windows-x64-release.zip
```

## Data Location

The SQLite database is stored under the app support directory in a `TodoList` folder. Data remains local to the Windows machine.

## Project Documents

- `todo_workorder.json`: implementation plan and progress tracker.
- `acceptance_checklist.md`: manual acceptance checklist.
- `acceptance_report.md`: verification and delivery report.
- `USER_MANUAL.md`: end-user operation guide.
