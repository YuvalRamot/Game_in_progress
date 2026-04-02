---
name: godot-game-scene-builder
description: Create or update Godot scenes for this repository in a consistent way. Use when Codex adds a new `.tscn` scene, revises an existing scene, picks a root node, wires child nodes, connects scene scripts, or keeps scene work aligned with this project's AGENTS.md.
---

# Godot Game Scene Builder

## Purpose
Use this skill to build focused Godot scenes for this repository. Favor scenes that are easy to test, easy to replace, and clear about what they own.

## Required Reads
Before changing a scene, read:
- `AGENTS.md`
- `project.godot`
- the target scene and its paired scripts
- any parent scene that instantiates the target scene

## Workflow
1. Describe the scene's single responsibility in one sentence.
2. Choose the simplest root node that fits that responsibility.
3. Add only the nodes needed for the current task.
4. Keep behavior in the scene script only when the behavior belongs to that scene.
5. Update parent scenes and resource paths if references change.
6. If the scene changes project flow or architecture, update `AGENTS.md` in the same task.

## Root Node Heuristics
- Use `Node` or `Node2D` for orchestration or gameplay scenes.
- Use `Control` for UI-first scenes such as menus, overlays, inventory, or dialogue.
- Use specialized roots like `CharacterBody2D` only when the scene itself is that entity.
- If uncertain, choose the narrower root and keep composition flexible.

## Scene Rules
- One scene should serve one clear purpose.
- Prefer composition through child scenes over deep all-in-one trees.
- Use PascalCase node names and snake_case file names.
- Keep scene scripts thin and move shared logic into separate scripts.
- Avoid speculative child nodes, managers, or placeholder systems.
- Preserve `res://scenes/main.tscn` as the bootstrap entry scene unless a task explicitly changes project flow.

## Completion Checklist
A finished scene task should leave behind:
- a valid `.tscn` with the minimum required nodes
- any `.gd` script the scene actually needs
- consistent `ext_resource` paths and node names
- any required `AGENTS.md` update when the scene changes project direction or the next build slice
