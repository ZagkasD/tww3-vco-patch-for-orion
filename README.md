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

## TODOs

- Add the remaining mission route (Route III) as well as all Route I/II/III follow-up events, dilemmas, and quest battles adapted for `cr_oldworld`.
- Investigate and remove `game_victory;` in Route II (`missions.lua`): POW routes normally omit `game_victory;` (as in Route I and sibling POW Wood Elf routes) and rely on `vco_victory_payload_all_campaign_victory_dummy`; having `game_victory;` sends the game to the campaign victory screen upon completing Route II.
- Fix Route II's Castle Drachenfels follow-up chain for `cr_oldworld`:
  - **Invalid IE region in `vco_custom_mission_orion_drachenfels`:** VCO targets `GEN_CND_REGION = wh3_main_combi_region_blackstone_post` (`victory_conditions_overhaul/db/cdir_events_mission_option_junctions_tables/vco.tsv`), which does not exist on `cr_oldworld` (Castle Drachenfels is `cr_oldworld_region_castle_drachenfels`), so the `MOVE_TO_REGION` mission fails to resolve and blocks the quest battle unless patched.
  - **IE coordinates on `vco_custom_quest_orion_drachenfels`:** The quest battle marker in `victory_conditions_overhaul/db/missions_tables/vco.tsv` uses IE coordinates (`location_x = 311`, `location_y = 477`) and needs a `cr_oldworld` coordinate override in `pow_a_vco_auto_patch_old_world/db/missions_tables/__pow_ext.tsv`.
- Fix the vanilla `in_worldroots_invasions` bug on `cr_oldworld`: when a Worldroots ritual invasion triggers, `scroll_camera_for_intervention()` errors on the missing Immortal Empires region key `wh3_main_combi_region_the_oak_of_ages`, leaving `in_worldroots_invasions` permanently active and jamming `intervention_manager` so subsequent queued dilemmas (including Orion's Route II dilemma `vco_wef_ori_dilemma_darkling_spirit`) never pop up.
