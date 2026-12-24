# VCO Patch for Orion — Old World Campaign

A compatibility patch extending **POW (Patch for Old World — VCO Auto-Patch)** to support **Orion (`wh_dlc05_wef_wood_elves`, Wood Elves)** on **The Old World** (`cr_oldworld`) campaign map in *Total War: Warhammer III*.

## Download & Installation

1. Download the latest `.pack` file from the [Releases](https://github.com/ZagkasD/tww3-vco-patch-for-orion/releases/latest) page.
2. Copy `pow_a_vco_auto_patch_old_world.pack` into your game's `data` folder:
   `<Steam>\steamapps\common\Total War WARHAMMER III\data\`
3. Enable the mod in the Total War Launcher or your Mod Manager (replace or load above the original POW Auto-Patch pack if installed).
4. Start a **new campaign** as Orion on the Old World map (VCO victory routes are triggered at campaign start).

## Why VCO Needs a Patch on the Old World Map

**Victory Conditions Overhaul (VCO)** defines all three victory routes per faction against vanilla Immortal Empires (`main_warhammer`). On **The Old World** (`cr_oldworld`), several things break without adaptation:

- **Province and region keys** — VCO references Immortal Empires keys (such as `wh3_main_combi_province_yn_edri_eternos`), while Old World uses `cr_oldworld_province_*` and `cr_oldworld_region_*`.
- **Map coordinates and scripted trackers** — Quest battle markers, spawns, and scripted region trackers expect Immortal Empires locations and region keys.
- **Old World's own victory scripts** — `cr_oldworld` registers vanilla Short/Long victory listeners and rewards that conflict with VCO routes unless suppressed.

## How POW Auto-Patch Works

**POW (Patch for Old World)** adapts VCO routes for `cr_oldworld` using two mechanisms:

- **Route missions** (`script/pow_ext_routes/cr_oldworld/<faction>/missions.lua`) — auto-discovered on new campaign starts with no manifest entry required.
- **Faction scripts** (`script/pow_ext_store/`, registered in `__pow_ext_manifest.lua` under the `2.0.0` list) — run after first-tick on both new campaigns and loaded saves, and are skipped when playing other factions.


## Changes & Testing Notes

- See [CHANGELOG.md](CHANGELOG.md) for the full list of changes and fixes.
- See [docs/findings.md](docs/findings.md) for verified WH3, Old World, and VCO testing findings.

## Dependencies

- **Victory Conditions Overhaul (VCO)** — required.
- **The Old World Campaign** (`cr_oldworld`) — required.

## Issues & Roadmap

Open bugs, route progress, and remaining work are tracked in [GitHub Issues](https://github.com/ZagkasD/tww3-vco-patch-for-orion/issues).
