<h1><img src="docs/images/silent-banner.png" width="100%" alt="Silent DLC Unlocker"></h1>

[![Release](https://img.shields.io/github/v/release/wiktorekdev/silentunlocker-pd2?style=flat&label=release&color=3f3f46&labelColor=27272a)](https://github.com/wiktorekdev/silentunlocker-pd2/releases/latest)
[![GitHub stars](https://img.shields.io/github/stars/wiktorekdev/silentunlocker-pd2?style=flat&label=stars&color=3f3f46&labelColor=27272a)](https://github.com/wiktorekdev/silentunlocker-pd2/stargazers)
[![Total downloads](https://img.shields.io/github/downloads/wiktorekdev/silentunlocker-pd2/total?style=flat&label=downloads&color=3f3f46&labelColor=27272a)](https://github.com/wiktorekdev/silentunlocker-pd2/releases)

Silent DLC Unlocker lets you play PAYDAY 2 with all the DLC or [just the packs you want](#choosing-dlc-packs).

You can jump straight into a DLC heist, but you still have to earn rewards tied to
achievements, levels or milestones.

## Install

You'll need [SuperBLT](https://modworkshop.net/mod/58342). If you're using another DLC unlocker, remove it first.

[Download the ZIP](https://github.com/wiktorekdev/silentunlocker-pd2/releases/latest/download/SilentDLCUnlocker.zip),
extract the `SilentDLCUnlocker` folder into `PAYDAY 2/mods/` and start the game.

## Multiplayer

The mod only unlocks DLC on your computer. Steam and Epic still show which packs you own,
so other players may see a **CHEATER** tag next to your name. The Epic version hasn't
been tested in-game.

The mod checks your loadout before you join or host a game and whenever you change
gear online. To change the warning mode, open **Mod Options** and select **Silent DLC Unlocker**.

| Mode | When the mod flags an item or contract |
| --- | --- |
| Safe | Blocks the action. Recommended for public lobbies. |
| **Normal** (default) | Asks you first. |
| Risky | Lets you continue without a warning. |

You can also hide flagged contracts in Crime.Net. Offline, you can equip items in any mode.
Safe and Normal still show the warning labels.

<details>
<summary>See the labels in-game</summary>

![PAYDAY 2 menu showing flagged items](docs/images/preview.png)

</details>

## Choosing DLC packs

All packs are on by default. To enable only a few, create `mods/saves/silent_dlc_unlocker_dlcs.txt`,
put one Steam app ID per line and restart the game. Lines starting with `#` are comments.

- To turn everything back on, clear the file or comment out every entry.
- If an ID is wrong, check the SuperBLT log. A list of invalid IDs won't unlock everything.
- You keep access to free DLC and packs you own. Items already in your save may stay there.

If the mod needs to fix rewards from an older version, it backs up your save in `mods/saves/` first.

## Reporting a problem

If the mod flags something you own, [open an issue](https://github.com/wiktorekdev/silentunlocker-pd2/issues)
with the item or contract, DLC, platform and mode you used. Include the relevant lines from
`mods/logs/` and remove any account or session details first.

[Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [MIT license](LICENSE)

Inspired by [DLC-Unlocker-PD2](https://github.com/pd2-stuff/DLC-Unlocker-PD2).
