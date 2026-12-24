# Changelog

All notable changes and fixes to this patch are documented in this file.

## [Unreleased]

### Added
- Added Orion's faction script (`pow_a_vco_auto_patch_old_world/script/pow_ext_store/pow_ext_wef_orion.lua`) and registered it in the `2.0.0` list of `__pow_ext_manifest.lua` to host Orion-only Old World victory cleanup—preparing to stop duplicate Short/Long victory popups, a duplicate Glade Lord spawn, and disabled mission rewards without running for other factions (#21, part of #19).
- Added `docs/findings.md` to record verified WH3, Old World (`cr_oldworld`), and VCO testing findings so confirmed engine behaviors (such as *Defence of the Oak* teleport requiring Orion as faction leader, and silent Stage-2 Worldroots invasion markers) do not need to be re-investigated (#15).

### Changed
- Reordered Orion Route I objectives in `pow_a_vco_auto_patch_old_world/script/pow_ext_routes/cr_oldworld/wh_dlc05_wef_wood_elves/missions.lua` so *Defence of the Oak* (`wh_dlc05_qb_wef_grand_defense_of_the_oak`) appears before Oak of Ages Tier 5 (`wh_dlc05_wef_oak_of_ages_5`), matching the in-game unlock order after the Ritual of Rebirth (#14).
- Moved remaining TODO tracking from `README.md` to GitHub Issues to keep open work in one place and avoid duplicate lists.

## [v.0.1.0] - 2026-12-13

### Added
- Implemented **Orion Route I — *The Season of Revelation*** (`vco_victory_type_wef_ori_1_oak_of_ages`, `issuer VCO_ISSUER_IME_1`) for `cr_oldworld` in `pow_a_vco_auto_patch_old_world/script/pow_ext_routes/cr_oldworld/wh_dlc05_wef_wood_elves/missions.lua`, because VCO's default Immortal Empires keys do not exist on the Old World map:
  - Mapped Oak of Ages Tier 5 (`wh_dlc05_wef_oak_of_ages_5`) to Old World province `cr_oldworld_province_yn_edri_eternos`.
  - Configured *Defence of the Oak* (`wh_dlc05_qb_wef_grand_defense_of_the_oak`) and `DESTROY_FACTION` targets (The Barrow Legion, Broken Axe, Clan Skryre, Morghur's Shadowgave).
  - Configured Route I payload rewards (`vco_victory_payload_wef_ori_1_oak_of_ages`, `vco_text_display_orion_unique_glade_lord`, and `vco_victory_payload_all_campaign_victory_dummy`).
- Added custom localized objective text `mission_text_text_pow_ext_wef_orion_1_defend_oak` in `pow_a_vco_auto_patch_old_world/text/db/!!zzz_pow_extended_dialog.loc.tsv` (with corrected color tags and cleaned wording) so the *Defence of the Oak* objective displays clearly in the victory panel.
- Added download/installation steps and dependency notes (`VCO` and `The Old World Campaign`) to `README.md` so players know how to install and load the pack.

### Changed
- Moved Orion Route I from the legacy store script (`orion_route1.lua`) into POW Extended v2.0.0's route auto-discovery path (`script/pow_ext_routes/cr_oldworld/wh_dlc05_wef_wood_elves/missions.lua`) so missions load automatically without extra manifest entries.
- Changed Orion Route I's mission key to `wh_main_short_victory` so it replaces Old World's Turn-1 vanilla victory mission, prevents missions from being dropped when triggered together, and keeps base POW `vco_dummy` completion working.
- Reused VCO's `vco_victory_type_wef_ori_1_oak_of_ages` victory type key instead of maintaining duplicate custom rows in `victory_types_tables` and localization tables.
- Documented POW Extended core files (`__pow_ext_bootstrap.lua`, `__pow_ext_manifest.lua`, `69eeef6ee73fcca3.lua`, `00ef4596665c164f.lua`) with inline comments to make the hash-named store scripts easier to understand and maintain.

[Unreleased]: https://github.com/ZagkasD/tww3-vco-patch-for-orion/compare/v.0.1.0...HEAD
[v.0.1.0]: https://github.com/ZagkasD/tww3-vco-patch-for-orion/releases/tag/v.0.1.0
