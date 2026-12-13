# VCO Patch for Orion — Old World Campaign

A minimal patch that adds a missing victory route for **Orion (Wood Elves)** on the **Old World** campaign map in *Total War: Warhammer III*, using the **POW (Patch for Old World)** auto-loading system.

## Download & Installation

1. Download the latest `.pack` file from the [Releases](https://github.com/ZagkasD/tww3-vco-patch-for-orion/releases/latest) page.
2. Copy `pow_a_vco_auto_patch_old_world.pack` into your game's `data` folder:
   `<Steam>\steamapps\common\Total War WARHAMMER III\data\`
3. Enable the mod in the Total War Launcher or your Mod Manager (replace or load above the base POW Auto-Patch pack if installed).
4. Start a **new campaign** as Orion on the Old World map (VCO missions are initialized at campaign start).

## Why VCO breaks on the Old World map

VCO defines all its victory missions against the default campaign map (`main_warhammer`). Every objective references concrete database keys:

- **Region keys** — e.g. `wh3_main_combi_region_the_oak_of_ages`.
- **Faction keys** — e.g. `wh_dlc05_bst_morghur_herd`.
- **Set-piece battle keys** — e.g. `wh_dlc05_qb_wef_grand_defense_of_the_oak`.

The Old World mod is a remade campaign with different keys for everything. VCO's missions point to keys that don't exist on the Old World map, so they fail to trigger.

## How POW fixes it

**POW (Patch for Old World)** provides Old World–corrected mission definitions. Its dispatcher automatically discovers missions in `pow_ext_routes/cr_oldworld/<faction>/missions.lua` for all active factions, and loads them on new game starts.

No manifest entry is needed — the dispatcher handles everything.

## The Orion-specific fix

Orion (the Wood Elves DLC faction) had no Route I victory defined for the Old World map. This patch adds **Route I — "Oak of Ages"** by placing a mission file in the routes directory, where POW's dispatcher auto-discovers it.

## What Changed
`script/pow_ext_routes/cr_oldworld/wh_dlc05_wef_wood_elves/missions.lua` | **New file** — Orion Route I 

## Dependencies

- **Victory Conditions Overhaul (VCO)** — required.
- **The Old World Campaign** (`cr_oldworld`) — required.

## Issues & Roadmap

Open bugs and remaining work are tracked in [GitHub Issues](https://github.com/ZagkasD/tww3-vco-patch-for-orion/issues).
