# Verified Testing & Engine Findings

Verified Total War: Warhammer III, Old World (`cr_oldworld`), and VCO behaviors discovered during testing and debugging. Keep entries concise and only record confirmed facts (not unverified hypotheses).

---

## Quest Battles & Teleport

### `wh_dlc05_qb_wef_grand_defense_of_the_oak` — Teleport requires Orion (Faction Leader)
- **Behavior:** Although `wh_dlc05_qb_wef_grand_defense_of_the_oak` leaves `quest_character` empty (`""`) in `missions_tables` and uses `GEN_TARGET_NONE` in `cdir_events_mission_option_junctions_tables` (so any generic lord can physically walk onto the Old World battle marker `(481, 742)` / logical `[720, 962]` to start the battle), the **Teleport** button requires **Orion (Faction Leader)** to be alive and commanding an army on the map (out of garrison, Default stance, >= 500 gold).
- **Testing gotcha:** If Orion is wounded or off-map, generic lords (e.g. Glade Lord, Ancient Treeman) cannot use the Teleport button even when all other teleport conditions are met.
- **References:** `cr_oldworld_campaign/db/missions_tables/cr_oldworld_misc_narrative__char_id_and_coordinates.tsv` (line 37), `cr_oldworld_campaign/script/campaign/cr_oldworld/mod/oldworld_wh2_dlc16_wef_worldroots.lua` (line 34).

---

## Wood Elves Worldroots & Ritual of Rebirth

### Stage-2 invasion markers spawn silently (no event-feed announcement)
- **Behavior:** In vanilla `script/campaign/wh2_dlc16_wef_worldroots.lua` (`Worldroots:set_up_ritual`), each coordinate in `forest.invasion_spawn_coords` rolls `cm:random_number(3, 1)`:
  - Rolling `1` or `3` spawns `countdown_marker_stage_1`, which fires the event-feed "invasion mustering" notification and spawns the army after 3 turns.
  - Rolling `2` spawns `countdown_marker_stage_2`, which has **no spawn event-feed notification** (`add_spawn_event_feed_event` is only registered on Stage 1 and Stage 3). It silently advances to Stage 3 and spawns its army after 2 turns.
- **Testing gotcha:** Seeing fewer initial invasion notifications than entries in `invasion_spawn_coords` (e.g. 3 of 4 for Oak of Ages) is normal vanilla CA behavior, not a failed spawn.
