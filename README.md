# Hplates

**Lightweight nameplates for World of Warcraft 3.3.5a (WotLK, build 12340) that show only your debuffs.**

Hplates is the nameplates module from [HUI](https://github.com/helinhof/HUI) as a standalone addon. It restyles the default nameplates with a flat health bar, a cast bar and timers for the debuffs you applied. It works with or without the [awesome_wotlk](https://github.com/FrostAtom/awesome_wotlk) nameplate API and detects it automatically.

<p align="center">
  <img src="screenshots/rotface.png" alt="Hplates on Rotface, with a Slime Spray cast">
</p>

## Features

- **Only your debuffs:** Up to 6 icons above the plate, with time left and stacks. Debuffs from other players are not shown.
- **Works with or without awesome_wotlk:** Nothing to configure.
- **Health bar:** Name and health percentage inside the bar, with custom hostile and neutral colors.
- **Aggro color:** Mobs attacking you change color.
- **Cast bar:** Spell icon, name and time left. Kickable, not kickable and interrupted casts have different colors.
- **Hide what you don't need:** Hide debuffs by spell name or ID, and whole nameplates by NPC name or ID.
- **Settings window with live preview:** Change sizes, colors, font and bar texture. SharedMedia fonts and textures are listed if you have LibSharedMedia loaded.
- **Lightweight:** Three small Lua files, no libraries and no dependencies. Debuffs and plates update 10 times per second instead of every frame.
- **Translated:** English, Portuguese, Russian, German, French, Spanish, Chinese (simplified and traditional) and Korean, picked from your client language.

## Settings

<p align="center">
  <img src="screenshots/settings.png" alt="Hplates settings window">
</p>

## Installation

1. Download this repo (**Code > Download ZIP**) or clone it.
2. Copy the inner `Hplates` folder into your AddOns folder, so you have `<WoW folder>\Interface\AddOns\Hplates\Hplates.toc`.
3. Make sure the addon is enabled on the character selection screen.

Disable other nameplate addons, or the nameplates module of your UI, so two addons don't restyle the same plates.

## Usage

| Command | What it does |
|---|---|
| `/hplates` or `/hpl` | Opens the settings window. You can also click the minimap button. |
| `/hplates minimap` | Shows or hides the minimap button. |
