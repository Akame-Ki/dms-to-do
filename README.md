# DMS To-Do

A [DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell) plugin to manage a task list from the bar and from the launcher (`Super+Space`).

## Features

- Bar widget: `checklist` icon + remaining task count (hidden when zero).
- Popout: add, complete, reopen, and delete tasks.
- Bulk actions: **Complete all** and **Delete all** (with confirmation).
- Launcher: trigger `todo`
  - `todo` → task list and bulk actions
  - `todo buy bread` → add directly with Enter
  - select a task → complete / reopen
  - right-click a task → delete
- Colors come from the system theme (`Theme.*`), so light/dark and matugen palettes are supported.
- Data persists in `~/.local/state/dms/plugins/dmsToDo_state.json`.

## Installation

Copy this folder into `~/.config/dms/plugins/`, then reload DMS:

```bash
dms restart
```

Enable the plugin in **Settings → Plugins**, then add the **To-Do** widget to the bar in **Settings → Appearance → DankBar**.

## Configuration

| Setting | Default | Description |
|---|---|---|
| Launcher trigger | `todo` | Keyword used in the launcher. |
| Show completed tasks | on | Checked tasks stay visible, struck through, at the bottom. |
| Confirm delete all | on | Confirmation before **Delete all** from the bar. |

The trigger can also be changed in **Settings → Launcher → Plugins**.

## Structure

| File | Role |
|---|---|
| `plugin.json` | Composite manifest (widget + launcher). |
| `TodoWidget.qml` | Bar pill and popout. |
| `TodoLauncher.qml` | Launcher result provider. |
| `TodoSettings.qml` | Settings UI. |
| `Tasks.js` | Shared logic (add, sort, count, bulk actions). |

## No external dependencies

The plugin only uses the DMS/Quickshell APIs and requires no external process.
