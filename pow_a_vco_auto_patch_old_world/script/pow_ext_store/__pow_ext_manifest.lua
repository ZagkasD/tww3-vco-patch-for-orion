-- POW Extended manifest: lists all hash-named files grouped by version.
-- Each hash is an identifier for a .lua file in this directory.
-- Comments describe what each file does for easy identification.

return {
  { version = "1.2.0", files = {
    -- Shared runtime
    "5e8229540bd8fcdb",  -- __pow_ext_runtime.lua: Shared runtime support module

    -- Per-race extended-coverage loaders (auto-generated stubs)
    "0080408b937e5d7e",  -- old-world-bretonnia-extended loader
    "5a6b161e299d17de",  -- pow-beastmen-extended loader
    "8946b1240235eda9",  -- pow-cathay-extended loader
    "8cf70579ef478df9",  -- pow-chaos-dwarfs-extended loader
    "b3f99e2ef0b6bbd0",  -- pow-chaos-extended loader
    "556b7d0ea95471b7",  -- pow-daemons-extended loader
    "17e4ba4bb86b79c5",  -- pow-dark-elves-extended loader
    "57b9ea845d375316",  -- pow-dwarfs-extended loader
    "66dd79692d12dd6e",  -- pow-empire-extended loader
    "a5bfad34dad83778",  -- pow-greenskins-extended loader
    "8c35a0c82d81efa9",  -- pow-high-elves-extended loader
    "201d020acd80e273",  -- pow-khorne-extended loader
    "db8fe5784fee54f2",  -- pow-kislev-extended loader
    "bf9896e4431d5e7a",  -- pow-lizardmen-extended loader
    "a72ada8670c88ad4",  -- pow-ogres-extended loader
    "986638e2d2bcd612",  -- pow-nurgle-extended loader
    "eecbbc9a4dc0cc91",  -- pow-norsca-extended loader
    "504770fdd7f62876",  -- pow-skaven-extended loader
    "e8b979b44ca3fd09",  -- pow-slaanesh-extended loader
    "52ba6aeefb8af1ab",  -- pow-tombkings-extended loader
    "5963821e7a1001d2",  -- pow-tzeentch-extended loader
    "a66b6a0aa5848f53",  -- pow-vampire-coast-extended loader
    "1aa2d91f70854776",  -- pow-vampires-extended loader
    "2b2e053cca8cc64f",  -- pow-wood-elves-extended loader

    -- Faction-specific listener overrides
    "b349551ad311e79a",  -- pow_ext_listeners_cth_yua.lua: Yuan Bo R2/R3 listener
    "2ebc5553c2881de8",  -- pow_ext_listeners_dwf_grombrindal.lua: Grombrindal R2/R3 listener
    "c3574f8d6ce5c091",  -- pow_ext_listeners_lzd_nakai.lua: Nakai Wanderer counters
    "38ab28fbfbf0808f",  -- pow_ext_listeners_nur_epi.lua: Epidemius Land of Plagues counter
    "254eb0928704b27c",  -- pow_ext_listeners_nor_wul.lua: Wulfrik counter bypasses
    "9718f46e86fd3ef5",  -- pow_ext_listeners_skv_mdr.lua: Throt augments + Ariel QB trigger
    "a4a7fdfb67c1ab0c",  -- pow_ext_listeners_vmp_man.lua: Mannfred Books of Nagash + Ossified Portal
    "37334f9722efeda5",  -- pow_ext_listeners_wef_twi.lua: Sisters of Twilight Worldroots counter
  } },
  { version = "2.0.0", files = {
    -- Shared runtime & configuration
    "69eeef6ee73fcca3",  -- __pow_ext_runtime.lua: Shared runtime support module
    "af17e95d6cfdb27b",  -- pow_ext_config.lua: Central configuration data file

    -- Generic framework listeners
    "e4a66e8d7ede38f0",  -- complete_n_missions: Count completed vanilla missions
    "74218b74b946ae00",  -- count_corruption_regions: Count regions with dominant corruption
    "a25b6dee9397008b",  -- count_faction_regions: Count regions owned by target factions
    "7faf1074e0a57e0a",  -- count_vanilla_sv: Watch vanilla saved-values
    "3a562c1b4dbdffe5",  -- kill_n: Count kills of matching lords/characters
    "ce86c436883da1a4",  -- watch_incident: Watch incidents/dilemmas + hook dispatcher

    -- Entry point & routing
    "fd7396032b1c115b",  -- POW campaign entry point: loads missions for POW campaigns
    "00ef4596665c164f",  -- Route prerequisite forwarder: mission chaining

    -- Diagnostics
    "5119430b4c60d448",  -- Diagnostics utility: emit/handler bridge for debugging

    -- Faction-specific stubs
    { hash = "835d931e6094a9db", faction = "wh3_dlc24_cth_the_celestial_court" },  -- Celestial Court: Celestial Winds dilemma
    { hash = "28b0b24ea1d7e54e", faction = "wh_dlc08_nor_norsca" },                 -- Norsca: Chaos God favour progress
    { hash = "86c02259aab9ebe9", faction = "wh2_main_skv_clan_moulder" },           -- Clan Moulder: Flesh-augment purchases
    { hash = "af435d1a3c4e96f1", faction = "wh_main_vmp_vampire_counts" },          -- Vampire Counts: Ossified Portal dilemma
    { hash = "e5cbeae0323e1a5e", faction = "wh2_dlc16_wef_drycha" },               -- Drycha: Unlikely Alliance dilemma
    { hash = "pow_ext_wef_orion", faction = "wh_dlc05_wef_wood_elves" },           -- Orion: Old World victory cleanup
  } },
};
