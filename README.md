# Stash Fire Selector

**Set the fire mode of individual weapons directly from your stash in Single Player Tarkov.**

Stash Fire Selector is an independent extension for [Better Tactical Devices Handling](https://github.com/Domanov/BetterTacticalDevicesHandling). It adds a single fire-mode row above the tactical-device controls in the weapon inspection window. Each weapon can have its own saved setting instead of forcing every weapon to full auto.

![SPT 4.1.6](https://img.shields.io/badge/SPT-4.1.6-blue) ![Release](https://img.shields.io/badge/version-0.1.0-blue) ![License](https://img.shields.io/badge/license-MIT-green)

## Features

- One fire-mode row per weapon, above the tactical-device controls.
- Only modes supported by the weapon are displayed (e.g. SEMI, AUTO, BURST).
- A single-mode weapon displays a read-only mode indicator.
- Works through the inspection panel, including weapons without tactical devices.
- Saves the selected mode to the individual weapon instance in the player's profile.
- Updates only the fire-mode field; does not intentionally modify favorites, locks, presets, attachments or other item attributes.
- Leaves the original Better Tactical Devices Handling files untouched.
- Does not force a fire mode during a raid or on weapon draw.

## Requirements

| Component | Version |
| --- | --- |
| SPT | 4.1.6 |
| Better Tactical Devices Handling | 1.1.1 |
| Stash Fire Selector | 0.1.0 |

Install both the client and server parts of Better Tactical Devices Handling first. Other versions are not verified. Avoid mods that forcibly change fire mode on weapon draw if you want your individual settings to be respected.

## Installation

1. Close the game and SPT server. Back up your profile.
2. Install Better Tactical Devices Handling 1.1.1 if it is not already installed.
3. Obtain the **compiled installation ZIP** from the repository's Releases page (if published), or build it using the instructions below. Do not extract GitHub's automatic source-code ZIP into the game directory.
4. Extract the installation ZIP into your SPT root, merging the existing folders.
5. Start the server, then the game.

The installed files should be located at:

```text
SPT/
├── BepInEx/plugins/StashFireSelector/StashFireSelector.Client.dll
└── SPT_Runtime/user/mods/StashFireSelector/StashFireSelector.Server.dll
```

The server log should list `StashFireSelector version: 0.1.0`. The BepInEx log should include `Stash Fire Selector attached to tactical inspect panel`.

## Usage

Inspect a weapon in your stash by double-clicking it. A `FIRE MODE` row appears above the tactical-device controls. Click the desired mode. The selected mode is highlighted in green after the server confirms the save. Each weapon is stored separately. No additional hotkeys are required.

The extension only changes fire mode out of raid through the stash inspection panel. Whether the base game or another mod changes the selected mode upon entering a raid is a separate compatibility concern.

## Build from source

Requirements: Windows PowerShell, .NET 10 SDK, and a local SPT 4.1.6 installation. The build references assemblies from your existing installation; no game or server assemblies are bundled in this repository.

From the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File .\Build.ps1 -GameRoot "C:\SPT"
```

Replace `C:\SPT` with your own game root. The script builds the netstandard2.1 client and net10.0 server, then creates `StashFireSelector-0.1.0-local.zip` in the repository root. It does not install the mod automatically. Both builds must succeed before packaging.

## How it works

The client adds a Harmony postfix to the existing tactical inspection panel's rebuild method, uses the panel's own row and text helpers, and checks that the inspected weapon is accessible in the stash. The server endpoint validates the item ID against the calling profile and the requested mode against the weapon template, writes `upd.FireMode`, and saves the profile. The client changes its local weapon component only after a successful server response.

The integration relies on private members of Better Tactical Devices Handling 1.1.1. Updates to that mod or SPT may require changes to this extension. No compatibility with other versions or multiplayer frameworks is claimed.

## Troubleshooting

- No fire-mode row: verify both client DLLs are installed and inspect the BepInEx log for missing dependencies or Harmony errors.
- A mode cannot be saved: verify that the server DLL is loaded and inspect client/server logs for rejected requests.
- Mode changes on entering a raid: check other fire-mode mods and the base game's behavior.
- To uninstall, close the game and server and remove only the two `StashFireSelector` directories listed above. Existing saved fire modes are ordinary profile fields; uninstalling does not reset them automatically.

Please include your SPT version, dependency version, reproduction steps and relevant log excerpts when reporting an issue. Remove personal profile data from logs before posting.

## Testing status

Version 0.1.0 was compiled successfully against a local SPT 4.1.6 installation, loaded by the server, and tested locally by the maintainer. Detailed test logs and broader compatibility results are not included. See [testing checklist](docs/TESTING.md) for reproducible checks.

## Credits and license

- Leon — Stash Fire Selector maintainer.
- [Dmnv / Better Tactical Devices Handling](https://github.com/Domanov/BetterTacticalDevicesHandling) — inspection-panel integration and server persistence reference (MIT).
- [maschine34675 / Default Auto Fire Mode](https://github.com/maschine34675/DefaultAutoFireMode) — reference for the fire-mode component API (MIT).
- SPT contributors — server and modding framework.

This project is an unofficial add-on for SPT, not affiliated with Battlestate Games or the referenced mod authors. It does not redistribute game or dependency binaries. Source code is released under the [MIT License](LICENSE); see [third-party notices](THIRD_PARTY_NOTICES.md).
