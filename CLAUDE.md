# CLAUDE.md

`Tainted_Options` is the in-game configuration panel for the `Tainted` UI addon. It is a separate
addon that depends on `Tainted`; players install both. The player changes values of Tainted's `C` settings in the panel, clicks **Apply**,
the UI reloads (`ReloadUI()`), and Tainted starts with the new values.

**Status:** freshly created from the `lua-wow/addon` template.

## Architecture (decided, don't re-litigate)

- **Tainted stays config-free.** Tainted's "no configuration" philosophy still holds. This addon is
  the only configuration surface. Tainted only gets the minimal hooks needed to support it.
- **Tainted owns the storage.** Tainted declares a `## SavedVariablesPerCharacter` variable that
  holds only overrides, meaning values that differ from the defaults in Tainted's
  `config/settings.lua`. Tainted applies them over `C` at load, before its modules read `C`.
  Tainted_Options stores no data of its own; it only edits that table.
- **Per-character** through `SavedVariablesPerCharacter`, not a `[realm][name]` table inside one
  account-wide variable. No profiles.
- **Load on demand:** `## LoadOnDemand: 1` and `## RequiredDeps: Tainted`. Tainted loads it, for
  example from a slash command.
- **Exposes all of `C`.**
- **Changes apply on reload only.** The panel never changes `C` or live frames; Apply saves the
  overrides and calls `ReloadUI()`.
- Supports the same clients as Tainted, with a single TOC.

## Tainted dependency and issues

- `../Tainted` is **read-only** from this project. Read it to understand `C`, load order and
  exposed APIs; never edit it.
- Reach Tainted only through what it exposes. Today that is just the global `_G.Tainted`, which is
  `E` (`Tainted/core/init.lua`). `C` lives in Tainted's private `ns` and isn't exposed yet. Saved
  data is initialized in `E:ADDON_LOADED` → `E:InitDatabase()` (`core/core.lua`,
  `core/database.lua`).
- When something needed is missing or broken in Tainted, don't work around it here. Describe it in
  [docs/issues.md](docs/issues.md) with a title, the problem, the proposed change in Tainted and the
  affected Tainted files. I review these and open the issues on the Tainted repository myself.
- Never create GitHub issues or PRs, and never comment on them.

## Philosophy

**Minimalism.** No frameworks, abstractions, compatibility layers, helper systems or libraries
(e.g. Ace3) unless they solve a real problem. 30 understandable lines beat a 300-line generic
system. Don't copy another addon's architecture just because it uses it.

**Efficiency.** Load on demand means no cost until the panel is opened. Even then, avoid repeated
work, redundant event registrations and building widgets that aren't shown.

**Style.** Lua 5.1 / WoW runtime. Small focused functions, locals, minimal shared mutable state,
no new globals beyond what the TOC requires. Use the addon namespace (`local addon, ns = ...`).
Match Tainted's conventions (prototype style, `E`/`C`/`A`/`L` naming) where they apply.

## Changing code

- Smallest correct change. No unrelated refactors, reformatting or modernization.
- Keep Tainted's visual design: check UI work against `../Tainted/docs/design.md`.

## Compatibility

- One TOC serves every client; client-specific files are tagged per line with `[AllowLoadGameType ...]`.
- Never assume an API exists on every client, or that Retail and Classic behave the same.
- Never invent an API. Mark anything you can't verify as "unverified".
- Blizzard `wow-ui-source` is the API authority. Tainted's recorded decisions:
  `../Tainted/docs/compatibility.md`.
- The addon must work whether `loadDeprecatedFallbacks` is enabled or disabled.

## References

- Reference repositories live in `../refs` and are read-only. Use targeted searches, not broad
  exploration. Addon references and their rules: private notes (`CLAUDE.local.md`).

## Git & GitHub

I review and test changes in-game, then group them into commits myself.

- Read freely: git status/diff/log/show/blame, branches; `gh` issues, PRs and repo info.
- Edit files in the working tree and leave changes uncommitted.
- Never mutate the repository or its history: no commit, add, push, pull, fetch, merge, rebase,
  checkout/switch, reset, restore, stash, cherry-pick or tag. A finished task is not permission to commit.
- Never add `Co-authored by Claude Code` on commits, PRs or issues.

## Verifying

- After Lua changes, run `mise exec -- make luacheck` and report the result.
- Claude can't run the game. Tell me what to verify in-game (`/reload`) and on which clients;
  I'll paste Lua errors back.
