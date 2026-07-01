# Scene Flow Guidelines

This document defines the default runtime scene flow for `godot_fps`.

## Main Flow

The official game flow is:

```text
Startup -> Login -> Lobby -> Loading -> Game -> Result -> Lobby
```

## Scene Responsibilities

### Startup

Path:

```text
res://scenes/app/startup.tscn
```

Responsibilities:

- Show the initial splash or logo.
- Initialize local settings and core services.
- Check updates when the project adds patching or hot update support.
- Attempt automatic login when account support exists.
- Route to `Login` when user authentication is required.

Current prototype behavior:

```text
Startup automatically routes to Login.
```

### Login

Path:

```text
res://scenes/app/login.tscn
```

Responsibilities:

- Handle account login, guest login, platform login, or server selection.
- Route to `Lobby` after login succeeds.

Current prototype behavior:

```text
Press Enter Lobby to route to Lobby.
```

### Lobby

Path:

```text
res://scenes/game/lobby.tscn
```

Responsibilities:

- Act as the main hub before entering gameplay.
- Host mode selection, character preview, loadout, settings, team, and matchmaking entry points.
- Route to `Loading` before entering gameplay.

Current prototype behavior:

```text
Press Start Game to route to Loading.
```

### Loading

Path:

```text
res://scenes/app/loading.tscn
```

Responsibilities:

- Show loading progress.
- Load the next scene or gameplay resources.
- Route to `Game` when ready.

Current prototype behavior:

```text
Loading automatically routes to the current Game scene.
```

### Game

Path:

```text
res://stages/game.tscn
```

Responsibilities:

- Own the active gameplay experience.
- Keep gameplay-specific nodes, world, player, camera, and game UI here.
- Route to `Result` when a round or mission ends.

Note:

The current project already has `res://stages/game.tscn`, so that scene is the official `Game` scene for now. Do not duplicate it into `scenes/game/` until we intentionally migrate paths.

### Result

Path:

```text
res://scenes/game/result.tscn
```

Responsibilities:

- Display win/loss state, score, rewards, and summary.
- Route back to `Lobby`.
- Optionally route to `Loading` for replay.

Current prototype behavior:

```text
Press Back To Lobby to route to Lobby.
Press Play Again to route to Loading.
```

## Development Tool Flow

Development and test scenes should not be part of the official player flow.

Use this side flow for tools:

```text
ToolsMenu -> AnimationTest / AppearancePreview / MapTest
```

Tool scenes belong under:

```text
res://scenes/tools/
res://scripts/tools/
```

## Transition Ownership

All formal scene transitions should go through:

```text
res://scripts/app/game_flow.gd
```

Avoid calling `get_tree().change_scene_to_file(...)` directly from many unrelated scripts unless the transition is temporary debug code.
