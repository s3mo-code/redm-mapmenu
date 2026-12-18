# redm-mapmenu

**The original map menu from Red Dead Redemption 2 - back in RedM.**

Hold `ALT` and the game's own prompts show the map menu at the bottom right: switch the minimap between compass,
expanded, regular and off, while the screen turns grey - just like in the original game. No custom UI, no framework:
only the prompts, keys and natives that RDR2 already has.

![In game: the map menu with the expanded minimap](preview_expanded.jpg)

![The map menu](preview.png)

## Modes

| Compass | Expanded |
|:---:|:---:|
| ![Compass](preview_compass.jpg) | ![Expanded](preview_expanded.jpg) |
| **Regular** | **Off** |
| ![Regular](preview_regular.jpg) | ![Off](preview_off.jpg) |

## Author

Developed by S3.

## Features

- Hold left `ALT`: the "Map" menu with the game's own prompts
- Compass, Expanded, Regular and Off - the current mode is greyed out
- The game's own radar keys, shown with the player's own key bindings
- Grey screen while the menu is open (without slow motion)
- Nothing runs while idle - only while `ALT` is held
- Standalone: works with every framework (VORP, RSG, RedEM:RP ...)

## Default Keybinding

| Key | Action |
|---|---|
| Hold left `ALT` | Open the map menu |
| `Z` | Compass (`Y` on a German keyboard) |
| `X` | Expanded |
| `C` | Regular |
| `V` | Off |

The `ALT` key can be changed in the game settings (Key Bindings → "Map Menu (hold)").

## Installation

1. Download this repository.
2. Put the folder `redm-mapmenu` into your `resources` folder.
3. Add `ensure redm-mapmenu` to your `server.cfg`.
4. Restart the server.

| Line | Meaning |
|---|---|
| `local HOLD_TIME = 300` | how long `ALT` must be held before the menu opens (ms) |
| `local SCREEN_EFFECT = "WheelHUDIn"` | screen effect while the menu is open |
| `local MENU_TITLE = "Map"` | title of the menu |
| `label = "Compass"` ... | text of each option |

## Notes

- The chosen mode is not saved: after a reconnect the minimap starts the way your server sets it.

## Credits

- Radar keys and input contexts: [femga/rdr3_discoveries](https://github.com/femga/rdr3_discoveries) (`Controls`).
- Screen effect name: [femga/rdr3_discoveries](https://github.com/femga/rdr3_discoveries) (`graphics/animpostfx`).
- Minimap modes: [draobrehtom/redm-uiapps](https://github.com/draobrehtom/redm-uiapps) (`docs/radar.md`).
