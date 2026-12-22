# Knightmare: Abyssal Descent — Godot build

Castlevania-style side-scrolling descent, built clean on **Godot 4.8**
(GL Compatibility renderer, GDScript) + **Metroidvania System (MetSys)**
by KoBeWi. First playable slice: **Circle of Lilith**, end to end —
title screen, tree-tunnel rooms under a blood moon, witch and wood-demon,
Knightmare whisper triggers, Surrendered Key, chapel door marked
"K.I.S.A. Beyond", save points, minimap and pause map.

Decided by Adam, Dec 21, 2026. This replaces the old top-down Abyssal
Descent web game, hub, Descent Atlas, and dashboard — wiped from this
repo with no archive at Adam's order.

## Run it

After cloning, restore the full MetSys addon once (its binary map-theme
textures are not stored in this repo):

```
bash tools/fetch_metsys.sh
```

Open `project.godot` in Godot 4.8 (4.6+ should work; MetSys master
targets 4.8) and press Play, or from a terminal:

```
godot --path .
```

Headless verification:

```
godot --headless --path . res://tests/headless_test.tscn
# expect: KNIGHTMARE_TEST_PASS
```

## Controls

| Action | Keys |
|---|---|
| Move | A/D or ←/→ |
| Jump | Space / W / ↑ (coyote time + jump buffer, variable height) |
| Crouch | S / ↓ |
| Attack (Lilith) | J / X |
| Interact (door, save point) | E / K |
| Map (pause) | M / Tab |
| Pause-map | Esc / P |
| Begin / confirm | Enter |
| Continue (title, if save exists) | C |

## What MetSys does in this slice

- Addon in `addons/MetroidvaniaSystem/` (MIT, license kept), plugin enabled,
  `MetSys` autoload singleton.
- `rooms/MapData.txt`: 7 cells, 4 rooms, one layer ("Circle of Lilith"),
  passages between rooms. Edit visually in the editor's Metroidvania System
  database tab.
- `resources/MetSysSettings.tres`: Exquisite map theme, cell size 960×540,
  whole-room discovery.
- Room transitions via the template `RoomTransitions` module; camera limits
  from `RoomInstance`.
- Surrendered Key registered as a MetSys storable object with map marker
  (stable ID `circle_of_lilith/surrendered_key`), so it stays taken.
- Minimap (top-right) and pause map use the template Minimap node.
- Save/load via template `SaveManager` to
  `user://knightmare_descent_save.sav` (key, health, room, position,
  respawn point, completion, plus MetSys discovered/stored state).

## Placeholder art — swapping in Adam's images

Everything visual is drawn with shapes/colors in code. No third-party
sprites or music, and Adam's actual "Circle of Lilith" recording is
**not** embedded (release hold). Drop real art in piece by piece:

- `assets/player/` — MourningStar sprite sheet → replace
  `scripts/player_visual.gd` drawing (or swap `Visual` node for
  `AnimatedSprite2D` in `scenes/player.tscn`).
- `assets/enemies/` — witch / wood-demon → replace `_draw()` in
  `scripts/enemy.gd`.
- `assets/backgrounds/`, `assets/tiles/` — tree tunnel, chapel, ground →
  replace `_draw()` / platform polygons in `scripts/room.gd`; room geometry
  data stays put.
- `assets/ui/` — title/HUD art → `scripts/main.gd` `_build_ui()`.
- `assets/audio/` — Adam's tracks per area, when he lifts release holds.

## Layout

```
project.godot            Godot 4.8, GL Compatibility, input map
scenes/main.tscn         title + HUD + game node (extends MetSysGame)
scenes/player.tscn       MourningStar (CharacterBody2D + camera)
rooms/                   4 Circle of Lilith rooms + MapData.txt
scripts/                 main, player, enemy, room builder, interactables
resources/               MetSysSettings.tres
addons/MetroidvaniaSystem/  MetSys (MIT — see its LICENSE.txt)
assets/                  drop-in art/audio, by category
tests/headless_test.*    smoke test (rooms, transition, key/door, save)
tests/screenshot.*       renders title + gameplay PNGs into docs/
```

## Canon rules kept

- Knightmare whisper lines verbatim from the Nov 13, 2026 script
  (as filed in the Circle of Lilith chapter, Dec 12, 2026).
- The trapped are unnamed rooted silhouettes in the background —
  never fought, never freed.
- Nothing invented beyond the Black Hole; the chapel door ends the slice.

## Known gaps (next builds, in plan order)

1. Chapel interior (K.I.S.A. area) + Carnival of Sins — completes Lust.
2. The Road opening as tutorial.
3. Remaining Descent areas in storyline order.
4. Abilities/relics, bosses, inventory — only as Adam rules them.
5. Real art/animation, Adam's music, gamepad + touch, web/Windows export.

Feel/tuning (speed, jump, combat) is unjudged until Adam plays it.
