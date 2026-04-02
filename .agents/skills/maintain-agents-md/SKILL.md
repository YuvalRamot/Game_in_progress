---
name: maintain-agents-md
description: Keep this project's AGENTS.md accurate after structural work. Use when Codex changes project direction, scene flow, folder conventions, system ownership, milestone status, or any other decision that future tasks need to follow consistently.
---

# Maintain AGENTS.md

## Purpose
Use this skill whenever a task changes the project's working rules or current direction. `AGENTS.md` is the local instruction file and should stay aligned with the actual repository state.

## Workflow
1. Read `AGENTS.md` and the files changed by the current task.
2. Decide whether the task affects instructions, architecture, flow, milestones, or conventions.
3. Update only the sections that changed. Prefer small targeted edits over rewrites.
4. Keep `Current State` and `Next Build Slice` concrete and action-oriented.
5. If nothing material changed, leave `AGENTS.md` untouched.

## Update Triggers
Update `AGENTS.md` when a task changes:
- project direction, genre assumptions, or scope
- entry scenes, scene flow, or navigation rules
- folder layout or naming conventions
- major gameplay systems or ownership boundaries
- milestone status or the best next implementation slice

## Editing Rules
- Keep instructions short, specific, and rooted in the current repository.
- Do not document minor one-off implementation details.
- Do not promise future systems that do not exist yet.
- Preserve stable conventions unless the task explicitly changes them.

## Expected Result
After a qualifying task, `AGENTS.md` should give the next Codex run an accurate picture of:
- what this project is
- how the repository is organized
- which conventions matter
- what the current milestone is
- what should be built next
