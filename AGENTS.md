# Game In Progress

## Purpose
- This repository hosts a Godot 4 game project built iteratively in small, testable slices.
- The current direction is a dark fantasy roguelike deckbuilder with tactical grid encounters and an upgradeable battle market.

## Source Of Truth
- Read this file, `project.godot`, and the relevant scene/script files before making structural changes.
- Keep `project.godot` entry points and scene paths consistent with the actual files on disk.
- When architecture or workflow changes, update this file in the same task.

## Project Layout
- `scenes/`: `.tscn` scene files. Keep each scene focused on one responsibility.
- `scripts/`: scene scripts and shared gameplay logic in GDScript.
- `assets/`: art, audio, fonts, and imported source assets.
- `.agents/skills/`: repo-local Codex skills that define project-specific workflows.
- `.godot/codex_logs/`: runtime JSONL logs written by the `DebugLog` autoload for debugging scene flow and runtime issues.

## Local Skills
- `maintain-agents-md`: updates `AGENTS.md` after structural or directional changes.
- `godot-game-scene-builder`: creates or revises scenes using this repository's conventions.
- `read-godot-runtime-logs`: explains how to locate and inspect the game's runtime logs.

## Plugin Guidance
- Use the `Game Studio` plugin instructions and relevant `Game Studio:` skills when they help with game planning, gameplay implementation, UI, assets, or playtesting.
- Treat `Game Studio` guidance as a quality aid, not as a replacement for this repository's local conventions.
- If plugin guidance conflicts with the current repository structure or Godot-specific constraints, follow this file and the actual project files.

## Game Concept
- The game is a dark fantasy warband roguelike deckbuilder with grid-based tactical encounters.
- The player controls one persistent run-level hero leader and supports that hero with encounter-only recruited units.
- The deck is split into two main classes: `gold` cards and `support` cards.
- Most encounters revolve around building tempo through tactical positioning, mid-battle recruiting, and support-card timing rather than pure direct damage racing.

## Encounter Pillars
- Battles take place on a small tactical grid with visible allied and enemy units.
- The player directly controls the hero leader.
- Recruited allied units should mostly follow simple role logic rather than requiring full manual control every turn.
- A visible side market exists during battle and can offer combat resources while the encounter is in progress.
- Most encounters should end when the enemy leader is defeated.
- The default defeat condition is the player hero dying or the encounter otherwise resolving against the player objective.

## Deck Economy
- `Gold` cards are mostly non-castable in hand. Their main purpose is to provide spending power for recruiting and market purchases during battle.
- `Support` cards are castable tactical effects such as healing, direct damage, buffs, debuffs, repositioning, discounts, and other combat manipulation.
- Rare hybrid cards that both generate value and produce an immediate tactical effect are allowed later, but they are not part of the baseline design.
- Support cards consume `Action Points (AP)` rather than using a fixed number of support plays per turn.
- Prototype defaults: hand size is `5`, the player starts each turn with `2 AP`, most support cards cost `1 AP`, and stronger support cards may cost `2 AP`.

## Battle Market Progression
- The side market is a core combat system, not just a flavor element.
- During battle, market purchases primarily spend `gold`, not `AP`.
- The prototype battle market should show `3` visible offers by default.
- New recruits should deploy near the hero or on clearly designated allied deployment tiles.
- The market is upgradeable between encounters using a separate in-run currency earned from battles and events.
- Market upgrades are run-scoped and affect future encounters in the same run only.
- Early market-upgrade focus should improve inventory breadth and quality before deep stat-enhancement systems.
- The first upgrade families should include `+1` offer slot, reroll access or cheaper rerolls, better odds for higher-tier units, unlocked non-unit offer categories, and cost reduction for recruits or market purchases.
- The battle market can eventually become a mixed offer surface rather than a unit-only shop.
- Long-term offer categories may include units, temporary buffs, consumables, support-card offers, and discount or economy offers.

## Run Progression
- The run uses a node-based structure with normal fights, elite fights, events, shops or rests, and bosses.
- Recruited units are encounter-only and do not persist as a permanent roster between battles.
- Long-term run growth should come from deck upgrades, relics, hero development, and market upgrades.
- `Outside of battle currency` means between-encounter currency within the current run, not permanent meta-progression.
- The first market-upgrade layer should emphasize inventory and quality, not permanent cross-run unlocks.

## Godot Conventions
- Use Godot 4 and GDScript unless a task explicitly requires something else.
- Prefer small composition-first scenes over oversized all-in-one scene trees.
- Use PascalCase for node names and snake_case for file names.
- Keep scene scripts thin. Move shared logic into separate scripts when behavior is reused.
- Avoid speculative systems. Build only what the current slice needs.
- Keep the `DebugLog` autoload in place and add focused runtime logs when new systems are hard to reason about from static code alone.

## Scene Workflow
- The entry scene is `res://scenes/main.tscn` unless a task explicitly changes project flow.
- Use `Node` or `Node2D` roots for orchestration scenes and `Control` roots for UI-first scenes.
- When a new scene changes navigation, ownership, or the game loop, document that change here.
- Favor separate scenes for the node-map flow, encounter board, side market, and between-encounter upgrade flow instead of one oversized root scene.

## Instruction Update Policy
- Update this file when any of the following change: project direction or genre assumptions, scene flow or main entry points, folder structure or naming conventions, major gameplay systems or ownership boundaries, the battle market model or progression rules, or the current milestone or next recommended build slice.
- Do not rewrite the whole file for minor implementation details. Make the smallest accurate update.

## Current State
- `res://scenes/main.tscn` is now a real main menu scene with `Start`, `Options`, and `Quit`.
- `Start` currently opens `res://scenes/mock_combat.tscn`, which is a visual-only combat layout mock for evaluating board angle, UI footprint, and shop placement.
- The mock combat scene includes an animated rotatable 3D battlefield viewport, a compact side market panel, placeholder resource readouts, and a working return-to-menu flow.
- The board mock now uses a real 3D scene so future terrain props, trees, rocks, elevation, and camera work can be added without replacing the entire board approach.
- Runtime logging now exists through the `DebugLog` autoload and writes structured logs to `.godot/codex_logs/latest.jsonl` plus timestamped session logs.
- No actual combat, deck, recruiting, node-map, or market-upgrade systems are implemented yet.

## Next Build Slice
- Turn `res://scenes/mock_combat.tscn` from a visual mock into the first interactive encounter prototype.
- The next implementation slice should add basic board state, hero and enemy occupancy, a mock hand with gold and support cards, data-driven market offers, and tile or deploy selection.
- Keep the market sidebar and board scene separate enough that layout tweaks stay cheap while systems are still fluid.
