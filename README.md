# OSTIM Navigation Keys

Source for the patched `OStim.dll` used by **OSTIM Navigation Keys** (Nexus: https://www.nexusmods.com/skyrimspecialedition/mods/174667), by tonycubed2.

This is OStim Standalone by VersuchDrei (https://github.com/VersuchDrei/OStimNG), version **7.5.2a**, with these changes:

- Arrow-key navigation override, driven by the Part 1 MCM through the `OControlExt` Papyrus functions
- The scene-start key does nothing while a game menu is open
- Bleedout (downed) no longer counts as death, so scenes are not stopped for downed followers
- Combat no longer stops a scene; only real death does
- When OStim rejects an actor, the log and the on-screen message say why
- Null guards in the alignment menu against a crash when a scene ends while the menu is open

All changes are in `OStimNavKeys.patch`, applied on top of the official 7.5.2a source.

## Files on Nexus

- **Part 1**: the MCM, esp and `OControlExt` script (does not change between OStim versions)
- **Part 2**: this `OStim.dll`, which must match your OStim version (this build: 7.5.2a)

## License

OStim is licensed under the GNU GPL v3 (see `LICENSE`). This modified version is under the same license, and this repository is its source.
