# The Last Hearth

A 2D dark fantasy pixel-art RPG made in **Godot 4.7** with **GDScript**.

## The game

- **Exploration:** The player moves freely through an open world in real time.
- **Combat start:** A fight begins only when the player attacks an enemy or triggers a fight. Enemies never pull the player into combat on their own just by being nearby, unless a scripted trigger says so.
- **Combat:** Once started, combat is turn-based.
  - On the player's turn, the player picks an action.
  - On the enemy's turn, the player can reduce or avoid damage with **timed blocking and dodging**. Pressing the right input at the right moment matters.

## Core mechanics

- **The flame:** Controls how much the player can see of enemy moves. A stronger flame reveals more, such as what attack is coming or when to block or dodge. A weak flame hides this information.
- **Oil:** A limited resource with two uses. The player can spend it to **heal**, or to **feed the flame**. This choice is a central tension of the game.
- **Mercy:** Some bosses can be saved instead of killed. Mercy should be a real gameplay path, not just a dialogue option.

## Rules

1. **No biblical names or references** anywhere in the game's text. This includes character names, place names, item names, dialogue, and descriptions. Invent original names instead.
2. **Keep scenes and scripts small.** One scene or script should do one job. Split large ones into smaller pieces.
3. **Keep files organized** in these folders:
   - `scenes/` for `.tscn` scene files
   - `scripts/` for `.gd` script files
   - `assets/` for art, sound, and fonts
   - Use subfolders inside these for each feature, such as `scenes/battle/` and `scripts/battle/`.
4. **Explain changes simply.** The developer is a beginner with Godot and programming. After making a change:
   - Say what was changed and why, in plain words.
   - Explain any new Godot idea the first time it appears, such as signals, nodes, or autoloads.
   - Say how to test the change in the Godot editor, step by step.
   - Avoid jargon. If a technical term is needed, define it.

## Coding style

- Use static typing in GDScript where it is easy, such as `var health: int = 10`.
- Use `snake_case` for files, variables, and functions. Use `PascalCase` for node names and `class_name`.
- Prefer signals to let nodes talk to each other, instead of nodes reaching deep into each other.
- Add short comments that explain *why* code does something, written for a beginner reader.

## Current goal

Build a **turn-based battle prototype** using **placeholder shapes**, such as colored rectangles for the player and enemy. No final art yet.

The prototype should show:
- Player and enemy taking turns.
- The player choosing actions on their turn, such as attack or use oil.
- Timed blocking and dodging during the enemy's turn.
- A simple version of the flame and oil, so their effect on combat can be tested.

Exploration, the open world, and Mercy can come later.
