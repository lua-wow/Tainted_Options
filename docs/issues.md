# Tainted issues

Changes Tainted needs before Tainted_Options can work. Each entry is meant to become one issue on the
Tainted repository.

## 1. Apply per-character setting overrides over `C` at load

### Problem

Tainted has nowhere to store per-character overrides of `C`, and nothing applies them. Adding that
store isn't enough on its own: WoW loads an addon's saved variables only after all of its files have
run, just before its `ADDON_LOADED`. Many Tainted files read `C` at file scope, so they would always
see the defaults:

- Module gates (`if not C.x then return end`): `modules/tooltips/tooltips.lua:37`,
  `modules/blizzard/{talkinghead,durability,mirror_timer,ui_widgets,swing_timer,ghost}.lua`,
  `modules/chat/history.lua:7`, `modules/miscellaneous/{dungeon_portals,taint,auto_keystone,threatbar}.lua`,
  `modules/auras/{classic,mainline}/aura.lua`,
  `modules/maps/{minimap,minimap_classic,minimap_mainline,addons,zonemap}.lua`.
- Values captured at file scope: `modules/blizzard/mirror_timer.lua:15`,
  `modules/blizzard/swing_timer.lua:13-22`, `modules/blizzard/experience.lua:744`,
  `modules/miscellaneous/threatbar.lua:103-122`, `modules/auras/mainline/aura.lua:17-18`,
  `core/install.lua:120`.
- Table references (`modules/miscellaneous/settings.lua:6`, `modules/unitframes/units/nameplate.lua:41`)
  still work only if overrides are written into the existing tables rather than replacing them.

Some `C` values can't be saved as they are: colors are `E:CreateColor(...)` objects, which are oUF
color mixins with methods (`core/colors.lua:256`).

### Proposed change

- Declare `## SavedVariablesPerCharacter: TaintedCharacterDB` in `Tainted.toc`. It holds only
  values that differ from `config/settings.lua`, in the same nested shape as `C`.
- In `E:ADDON_LOADED`, merge `TaintedCharacterDB` into `C` before anything else reads it:
  - Write leaf by leaf into the existing tables. Don't replace subtables.
  - Ignore keys that aren't in `C` or whose type differs from the default, so stale overrides left
    by older Tainted versions are harmless.
  - Store a color as `{ r, g, b, a }` and rebuild it with `E:CreateColor` when the default is a color.
  - Keep each replaced default value (sparse, same shape) so Tainted_Options can show the defaults
    and save only real differences. See issue 2.
- Move every file-scope read listed above to the module's `Init` (run from `E:InitModules` at
  `PLAYER_LOGIN`) or to the point of use. The early `return` gates become checks in `Init`.
- `/tainted reset` (`core/commands.lua`) also clears `TaintedCharacterDB`, as its description
  ("Reset Tainted settings") already says.

### Affected files

`Tainted.toc`, `core/core.lua`, `core/database.lua`, `core/install.lua`, `core/commands.lua`, and
the module files listed above.

## 2. Expose `C`, its defaults and the overrides to Tainted_Options

### Problem

`C` lives in Tainted's private `ns`. Tainted_Options can only reach `_G.Tainted` (`E`), so it can't
read the current values, the defaults or the overrides table. After issue 1 merges overrides into
`C`, the defaults for overridden keys are gone unless Tainted keeps them.

### Proposed change

Expose read access through `E`: `E.C` (the merged config) and `E.defaults` (the sparse table of
replaced defaults from issue 1). The default of a path is its value in `E.defaults` if present,
otherwise its value in `E.C`. Tainted_Options writes the new overrides to `TaintedCharacterDB` and
calls `ReloadUI()`. It never changes `C`.

### Affected files

`core/init.lua` or `core/core.lua`, plus wherever issue 1 does the merge.

## 3. Slash command to load Tainted_Options

### Problem

Tainted_Options is `LoadOnDemand`, and nothing loads it.

### Proposed change

Register `/tainted config` with `E:AddCommand` (`core/commands.lua:27`):

- In combat (`InCombatLockdown()`), print a message and do nothing.
- Otherwise load the addon with `C_AddOns.LoadAddOn`. It exists on every Tainted client
  (`AddOnsDocumentation.lua` in `wow-ui-source` live, classic_era, classic_anniversary,
  classic_titan, classic and forever), so no `_G.LoadAddOn` fallback is needed.
- If loading fails (missing or disabled), print a message.

### Affected files

`core/commands.lua`.

## 4. Settings applied only on install

### Problem

Some `C` values are used only by the install step (`E:PLAYER_LOGIN` when `db.installed` is not
set), so changing them in Tainted_Options and reloading does nothing:

- `general.turnStrafeStyle`: `E:SetupTurnStrafeStyle` (`core/install.lua:149`).
- `blizzard.swingtimer`: the `showSwingTimer` CVar in the install CVar table (`core/install.lua:120`).
  The swing timer module itself gates on this value at load, so the two can disagree.

`general.uiScale` and `general.taintLog` are fine: they are applied again on every login
(`E:ApplyUiScale`, `E:ApplyTaintLog`).

### Proposed change

Mark them install-only and expose the list through `E` (e.g. `E.installOnly` keyed by path:
`["general.turnStrafeStyle"] = true`, `["blizzard.swingtimer"] = true`; name open), so
Tainted_Options can hide them or show "applies on reinstall".

`blizzard.swingtimer` is split: the module honors the value on every load, but only install sets
the `showSwingTimer` CVar. Either apply that CVar at load too, or keep the whole key install-only.

### Affected files

`core/install.lua`, `core/core.lua`.
