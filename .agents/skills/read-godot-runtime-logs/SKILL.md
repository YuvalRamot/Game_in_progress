---
name: read-godot-runtime-logs
description: Read this project's runtime logs when debugging Godot behavior. Use when Codex needs to inspect recent scene flow, viewport setup, rotation events, logger startup, or other runtime traces written by the DebugLog autoload.
---

# Read Godot Runtime Logs

## Purpose
Use this skill to inspect the project's runtime log files before guessing about a Godot bug. The project writes structured JSONL logs through the `DebugLog` autoload.

## Log Location
- Logs are written to `res://.godot/codex_logs/` through an absolute filesystem path.
- In this repository that means the project-local folder `.godot/codex_logs/`.
- Prefer `latest.jsonl` for the most recent run.
- If a bug spans multiple launches, inspect `session-*.jsonl` files sorted by newest first.

## File Format
- Each line is a single JSON object.
- Core fields are `ts`, `level`, `tag`, `message`, and `data`.
- The logs are append-only per session and intended for shell inspection, not GUI viewing.

## Workflow
1. Read `AGENTS.md` to understand the current scene flow.
2. Open the newest log file, usually `latest.jsonl`.
3. Look for recent `ERROR` or `WARN` entries first.
4. Then scan nearby `INFO` entries to reconstruct scene order and user actions.
5. Correlate log tags with the scripts under `scripts/`.

## PowerShell Patterns
- List the log folder:
```powershell
Get-ChildItem ".godot\\codex_logs"
```
- Read the latest log:
```powershell
Get-Content ".godot\\codex_logs\\latest.jsonl"
```
- Filter warnings and errors:
```powershell
Get-Content ".godot\\codex_logs\\latest.jsonl" | Select-String '"level":"WARN"|"level":"ERROR"'
```
- Filter one subsystem:
```powershell
Get-Content ".godot\\codex_logs\\latest.jsonl" | Select-String 'scene.mock_combat|scene.mock_board_3d|scene.main_menu|debug_log'
```

## Current Useful Tags
- `debug_log`
- `scene.main_menu`
- `scene.mock_combat`
- `scene.mock_board_3d`

## Expectations
After using this skill, Codex should be able to state:
- which scenes ran
- whether the board bound successfully
- whether viewport resize happened
- which rotation events were triggered
- whether the failure happened before or after scene setup
