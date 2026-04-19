# TodoList User Manual

## Overview

TodoList is a local Windows desktop task manager. It keeps data on the current computer and does not sync or upload tasks.

## Main Screen

- The left pane shows projects.
- The center pane shows tasks for the selected project.
- The right pane shows editable details for the selected task on wide screens.
- On smaller windows, selecting a task opens the details page.

## Creating Tasks

Use one of these methods:

- Type a task title in the quick add field and press `Enter`.
- Select `紧急`, `高级`, or `普通` in the quick priority chips before quick-adding.
- Click `Add Task`.
- Press `Ctrl+N`.

New tasks are saved locally immediately.

## Editing Tasks

1. Select a task from the list.
2. Edit `Title` or `Notes` in the details panel.
3. Choose a priority: `紧急`, `高级`, or `普通`.
4. Set a deadline and planned duration. Duration units support hours, days, weeks, and months.
5. Click `Save Changes`.

Reminder changes are applied only after saving.

## Priority Scheduling

Tasks are displayed with higher priority first:

- `紧急`: highest priority.
- `高级`: medium priority.
- `普通`: default priority.

When a higher-priority unfinished task has a deadline, it can insert ahead of lower-priority unfinished tasks in the same project. Lower-priority tasks with deadlines at or after the inserted task's deadline are pushed back by the inserted task's planned duration.

Duration units:

- `小时`: hours.
- `天`: days.
- `周`: weeks.
- `月`: months, calculated as 30 days.

Example:

- A normal task is due at 12:00.
- A high-priority task is inserted at 11:00 with a 2-hour duration.
- The normal task deadline moves to 14:00.

## Delaying Overdue Tasks

Tasks with a deadline can be manually delayed from the details panel.

1. Select the task.
2. Click `延期`.
3. Enter a duration and choose `小时`, `天`, `周`, or `月`.
4. Confirm the delay.

If the delayed task is high priority or urgent, lower-priority unfinished tasks in the same project may be pushed back using the same priority scheduling rule.

## Completing And Deleting

- Click the circular checkbox to complete or reopen a task.
- Swipe right on a task to complete or reopen it.
- Swipe left on a task to delete it.
- Use `Undo` in the snackbar to restore a recently deleted task.
- Use the `Delete` button in the details panel for a confirmation-based delete flow.

## Searching And Filtering

- Use the search box to filter by task title or notes.
- Use filter chips:
  - `All`: all tasks.
  - `Open`: unfinished tasks.
  - `Today`: unfinished tasks due today.
  - `Overdue`: unfinished tasks past their due time.

## Keyboard Shortcuts

- `Ctrl+N`: create a new task.
- `Ctrl+F`: focus the search box.
- `Space`: toggle the selected task complete/open.

## Reminders

Set a future reminder time in the task details panel and click `Save Changes`.

At the reminder time:

- TodoList attempts to show a Windows notification.
- If Windows blocks the notification in a development or unpackaged environment, TodoList also shows an in-app reminder banner at the top of the window.
- The in-app banner can be opened or dismissed.

Important notes:

- The app must be running for the in-app reminder fallback.
- Completed tasks do not trigger reminders.
- Past reminder times are ignored.
- Windows system notification behavior can depend on Focus Assist, notification permissions, and package identity.

## Local Data

Task data is stored in a local SQLite database in the app support directory. To preserve data, do not delete the TodoList app support folder.
