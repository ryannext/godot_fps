# Project Structure Guidelines

This document defines the default directory structure for Godot projects in this workspace.
Future projects should start from this structure unless a specific project has a clear reason to diverge.

The goal is to keep the layout usable across 2D, 3D, board games, card games, action games, RPGs, prototypes, and production projects.

## Core Principle

Organize by responsibility first, then by game-specific domain.

The shared responsibility model is:

```text
app      Application flow and global entry points
game     Rules, game modes, match state, win/loss logic
world    Maps, levels, boards, rooms, arenas, and scene space
actors   Active entities such as players, enemies, NPCs, AI agents
objects  Interactive or usable objects such as cards, pieces, items, weapons
ui       Menus, HUD, panels, dialogs, and reusable UI components
effects  Visual, audio, feedback, particles, highlights, transitions
tools    Development-only scenes, tests, previews, importers, generators
```

## Recommended Root Layout

```text
res://
  scenes/
    app/
    game/
    world/
    actors/
    objects/
    ui/
    effects/
    tools/

  scripts/
    app/
    game/
    world/
    actors/
    objects/
    ui/
    effects/
    tools/

  resources/
    configs/
    definitions/
    data/
    themes/

  assets/
    art/
    audio/
    fonts/
    materials/
    textures/

  addons/
  tools/
  docs/
  tests/
```

## Directory Responsibilities

### `scenes/`

Stores `.tscn` scene files.

Use the same top-level responsibility folders as `scripts/` so scene and script locations are easy to predict.

Examples:

```text
scenes/app/startup.tscn
scenes/game/match.tscn
scenes/world/board.tscn
scenes/actors/player.tscn
scenes/objects/card.tscn
scenes/ui/pause_menu.tscn
scenes/tools/animation_test.tscn
```

### `scripts/`

Stores `.gd` gameplay, UI, tool, and application scripts.

Scripts should generally mirror the scene they support.

Examples:

```text
scripts/app/game_flow.gd
scripts/game/rule_engine.gd
scripts/world/board_state.gd
scripts/actors/player.gd
scripts/objects/chess_piece.gd
scripts/ui/hud.gd
scripts/tools/board_test.gd
```

### `resources/`

Stores Godot data resources such as `.tres` and `.res`.

Use this for configuration and data that should not be hardcoded in scripts.

Examples:

```text
resources/configs/game_config.tres
resources/definitions/card_defs.tres
resources/definitions/piece_defs.tres
resources/data/mission_data.tres
resources/themes/main_theme.tres
```

### `assets/`

Stores art, audio, fonts, materials, textures, and imported content used by the game.

For large projects, prefer grouping assets by ownership inside these folders.

Examples:

```text
assets/art/characters/player/
assets/art/environments/training_range/
assets/art/ui/icons/
assets/audio/sfx/
assets/audio/music/
assets/fonts/
assets/materials/
assets/textures/
```

### `addons/`

Stores third-party or local Godot plugins.

Do not mix plugin code with project gameplay code.

### `tools/`

Stores external scripts and helper utilities that are not Godot scenes or runtime scripts.

Examples:

```text
tools/import/
tools/generation/
tools/validation/
```

### `docs/`

Stores project documentation, design notes, technical decisions, asset pipeline notes, and team conventions.

This file is the first project convention document. Add related docs here as the project grows.

### `tests/`

Stores automated tests, manual test plans, and validation scenes/scripts where applicable.

## Scene and Script Pairing

Prefer predictable scene/script pairs:

```text
scenes/actors/player.tscn
scripts/actors/player.gd

scenes/ui/pause_menu.tscn
scripts/ui/pause_menu.gd

scenes/world/board.tscn
scripts/world/board.gd
```

Avoid duplicate scene locations for the same concept.

Prefer:

```text
scenes/actors/player.tscn
```

Avoid:

```text
scenes/player.tscn
scenes/player/player.tscn
```

## Naming Conventions

Use `snake_case` for files and folders:

```text
pause_menu.tscn
player_appearance.gd
test_range_builder.gd
```

Use `PascalCase` for `class_name`:

```gdscript
class_name PauseMenu
class_name PlayerAppearance
class_name TestRangeBuilder
```

Use clear root node names:

```text
Startup
Game
Player
PauseMenu
Board
Card
```

## Game Logic Boundaries

Keep rules separate from presentation.

For board, card, and turn-based games:

```text
scripts/game/rule_engine.gd
scripts/game/turn_manager.gd
scripts/world/board_state.gd
scripts/objects/card.gd
```

`RuleEngine`, `TurnManager`, and `BoardState` should own logic.
`Card`, `ChessPiece`, or `Tile` scenes should mainly handle display, selection, animation, and input forwarding.

For action and RPG games:

```text
scripts/game/game_mode.gd
scripts/world/level_state.gd
scripts/actors/player.gd
scripts/objects/weapon.gd
```

`GameMode` and world state should own objectives and victory conditions.
Actor and object scripts should own movement, interaction, and local behavior.

## Development Tools

Development-only screens belong under `tools`.

Examples:

```text
scenes/tools/animation_test.tscn
scenes/tools/appearance_preview.tscn
scenes/tools/board_test.tscn

scripts/tools/animation_test.gd
scripts/tools/appearance_preview.gd
scripts/tools/board_test.gd
```

If a tool becomes part of the shipped game, move it from `tools` to the appropriate runtime folder.

For example, an appearance preview tool can become:

```text
scenes/ui/appearance_editor.tscn
scripts/ui/appearance_editor.gd
```

or:

```text
scenes/game/appearance_room.tscn
scripts/game/appearance_room.gd
```

depending on how it is used.

## When to Add a New Folder

Do not create a specialized folder for a single file unless the domain is certain to grow.

Create a new domain folder when:

- The domain has at least three related files.
- The domain has its own scenes and scripts.
- The domain has clear ownership separate from existing folders.
- Keeping it inside a generic folder makes navigation confusing.

Examples of valid project-specific folders:

```text
weapons/
inventory/
dialogue/
quests/
cards/
pieces/
vehicles/
abilities/
network/
save/
```

## Project-Specific Overrides

Each project may add a short section to this document or create a companion document when it needs extra structure.

Examples:

```text
docs/asset_pipeline.md
docs/ui_guidelines.md
docs/code_style.md
docs/gameplay_architecture.md
docs/networking.md
```

When a convention changes, update the documentation in the same change as the code or asset movement.
