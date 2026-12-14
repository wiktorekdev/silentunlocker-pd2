# Contributing

Small fixes are welcome. Keep behavior changes and refactors separate.

## Before opening an issue

Include the game platform, mod and SuperBLT versions, selected mode, affected item or contract, reproduction steps, and relevant lines from `mods/logs/`. Do not post account or session data.

## Pull requests

- Keep Lua 5.1 compatible and guard optional hooks.
- Mirror the game verifier where possible; label uncertain Epic behavior as uncertain.
- Update the README for visible changes and add an Unreleased changelog entry.
- Test the mod loading, Mod Options, persisted settings, and one known risky item in all three modes.

## Source layout

- `src/core/` contains shared Lua code. The builder loads `init.lua` first and
  appends the remaining modules in filename order. Each module has its own local scope.
- `src/hooks/` and `src/ui/` contain game hooks and menu scripts. Use their
  filenames in `src/mod.txt` because the builder puts them next to `core.lua`.
- `src/assets/logo.png` ships with the mod. Images in `docs/images/` are for the README.

## Build and test

Build with Python 3.9 or newer from the repository root.

```sh
python3 scripts/build_release.py
```

Extract the `SilentDLCUnlocker/` folder from `SilentDLCUnlocker.zip` into
`PAYDAY 2/mods/`. Copying `src/` directly skips the step that builds `core.lua`.

The tests need Lua 5.1 (`luac5.1`) and LuaJIT. They build a fresh package, check
the ZIP and run the Lua tests against the extracted files in a temporary folder.

```sh
python3 -m unittest discover -s tests -v
```

To verify an existing archive, run the following command.

```sh
python3 scripts/build_release.py --check SilentDLCUnlocker.zip
```

Before publishing, test the packaged mod in PAYDAY 2.
