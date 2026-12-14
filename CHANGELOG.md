# Changelog

Notable changes to Silent DLC Unlocker are documented here. The project follows [Semantic Versioning](https://semver.org/) where practical.

## Unreleased

### Added

- GitHub Actions now checks the release ZIP, Lua syntax, startup, menu settings and DLC selection.

### Changed

- Moved the mod sources into `src/` and split `core.lua` into smaller modules. The ZIP keeps the same file layout.
- New horizontal logo and a shorter guide to installation and multiplayer settings.

## 1.6.2 - 2026-10-27

### Added

- Optionally unlock selected DLCs by Steam app ID using `mods/saves/silent_dlc_unlocker_dlcs.txt`, without deleting previously granted items.

## 1.6.1 - 2026-10-07

### Fixed

- Mark weapon mods and skins by their own DLC instead of the crafted weapon's. An unowned DLC skin no longer tags every mod on the weapon as CHEATER. Fixes #8.
- Don't mark a weapon's default parts or parts included with its skin; peers never verify them.
- Check Crime.Net Quickplay joins in Safe and Normal modes. Quickplay previously bypassed the join check.
- Check hosting risks before buying a premium contract or starting a multiplayer Crime Spree. Previously, a block or a declined confirmation came after the game had taken the offshore money or coins.
- Refresh the Blackmarket after a Normal-mode confirmation, so the confirmed equip or attachment shows immediately.
- On Epic, check ownership with Epic product IDs. Owned DLC heists and characters were marked as risky.
- Log each reward removed by the progression repair. The package report that follows used to discard the list.

### Changed

- Attaching a weapon's default part or a part included with its skin no longer asks for confirmation; peers never verify those parts.
- Match items to DLCs the same way the game does. Removed fallbacks that the game's verification never uses.

## 1.6.0 - 2026-10-04

### Fixed

- Preserve stock achievement, milestone, and parent-package unlock conditions.
- Repair unearned achievement and milestone rewards saved by older versions, including inventory, installed weapon parts, masks, cosmetics, and saved profiles. Wait for a successful achievement fetch, preserve alternative unlock sources, and write a recovery snapshot before making changes. Addresses #7, including Tombstone Slug.
- Respect level requirements when granting package upgrades; remove premature grants only from the affected package identifier.
- Check the displayed shop weapon instead of the purchase destination's crafted weapon when marking DLC risk.
- Persist unfinished loot grants and retry missing data or failed additions without repeating completed quantities or rerolling random rewards.
- Restore icon colors only where the mod applied its own tint; preserve original alpha, asynchronously loaded colors, and untouched safe slots.

### Changed

- Allow equipping items and attaching weapon parts offline in every mode; retain multiplayer preflight and online equipment protection.
- Show the affected item or component and localized DLC name in equipment warnings, with wording that describes a possible CHEATER tag.
- Separate platform ownership queries from local DLC verification flags, reuse ownership caches during automatic refreshes, and force a new query through Refresh ownership.
- Remove unused helpers and ownership-check results while retaining old settings migration and platform-check side effects.

### Packaging

- Restore a standalone release builder with a ZIP-header and CRC check for SuperBLT. No CI or test suite is included.

## 1.5.2 - 2026-08-31

### Fixed

- Detect DLC color skins through their DLC ownership data instead of treating unlockable skins as safe.
- Preserve stock icon tints after a BlackMarket texture finishes loading.
- Do not show the DLC-risk kick notice for authentication failures; message 0 now makes clear that manual kicks are also possible.
- Remove two obsolete hook targets and the unused Epic matchmaking wrapper.
- Keep `_check_dlc_data` results out of the real-ownership cache.

### Changed

- Add TDVS-aware Epic ownership checks. Epic behavior is not tested in-game.

## 1.5.1 - 2026-07-21

### Fixed

- Safe mode blocks now show a modal dialog explaining which items caused the block, instead of only a chat-feed line that was easy to miss ("can't connect" from the menu with no visible reason).
- Mask blueprints are now scanned slot-by-slot exactly like the game's own peer verifier: unknown blueprint slots (for example legacy `color` entries from pre-rework saves) are flagged as risky, because remote clients fail their verification and tag or kick the wearer.
- Restored the 1.4.1 inventory-grid rescan that kept CHEATER marks correct after menu grid rebuilds. It now hooks the current game's `BlackMarketGuiTabItem:select_slot` (the old `BlackMarketGui.select_slot` no longer exists) and also clears stale marks on reused slots.

### Added

- A deterministic SuperBLT-compatible release builder and CI archive validation, plus a local `lupa`-based Lua check runner for Windows development.
- A disconnect notice: when you are kicked while wearing CHEATER-risk items, a dialog explains that the host's game detected unowned DLC and auto-kicked you (PAYDAY 2 re-verifies real platform ownership on every client, including asynchronously after the Steam ticket check completes minutes into a heist).

### Documentation

- Troubleshooting now covers mid-game disconnects caused by remote ownership checks and host auto-kick.

## 1.5.0 - 2026-07-15

- Added a new shushing-dog project logo.
- Reworded heist warnings to explain the hosting risk and show localized DLC names instead of internal identifiers.
- Added a heist-name fallback when PAYDAY is missing a DLC localization string.
- Fixed empty and locked weapon slots being incorrectly marked as `CHEATER`.
- Added persistent `CHEATER` badges to risky Contract Broker heist rows before selection.

### Fixed

- Clear stale CHEATER badges and red tints when PAYDAY 2 reuses an inventory slot for safe content.
- Match PAYDAY 2's verifier handling for `skip_cheat_verification`, invalid items, DLC lists, global values, default mask parts, skin-supplied weapon parts, and color skins.
- Verify all three mask color channels through the same category mapping used by the game.
- Preserve the `loading` argument when guarding weapon modifications.
- Stop clearing DLC package state every session, which could grant duplicate inventory quantities.
- Load the Crime.Net marker hook from `crimenetmanager`.

### Added

- Full equipped-loadout preflight before joining or hosting multiplayer.
- Host-only checks and equip protection for unowned DLC characters.
- Steam ownership queries cached by application ID.
- Package grant and repair reporting in Mod Options and the SuperBLT log.
- Verifier parity tests covering DLC precedence, ignored global values, skip flags, invalid items, skin blueprints, color skins, mask defaults, `color_c`, characters, contracts, and Epic outfit behavior.

### Changed

- Removed the full inventory-grid rescan that previously ran on every slot selection.

### Documentation

- Reworked installation, configuration, warning, limitation, and troubleshooting guidance.
- Added contribution guidance, issue forms, and automated repository validation.

## 1.4.1 - 2026-07-15

- Made Normal mode the default.
- Added the in-game preview image and expanded usage documentation.

## 1.4.0 - 2026-07-15

- Replaced the previous modes with Safe, Normal, and Risky behavior.
- Added confirmation prompts in Normal mode.

## 1.3.0 - 2026-07-15

- Added risky-heist markers, host guards, and the Crime.Net hide filter.
- Added SuperBLT update metadata.

## 1.2.1 - 2026-07-15

- Published the initial Silent DLC Unlocker implementation.
