--TODO: Investigate game_victory in route 2. POW routes normally omit `game_victory;` (as in Route I and sibling POW Wood Elf routes) and rely on `vco_victory_payload_all_campaign_victory_dummy`. Need to remove it. After completing route 2, the game goes to victory screen, instead of playing the dilemma.

--TODO: Fix 1. **Invalid IE region in `vco_custom_mission_orion_drachenfels`:** VCO targets `GEN_CND_REGION = wh3_main_combi_region_blackstone_post` ([vco.tsv](file:///C:/Users/dimos/Mod%20Development/tww3-vco-patch-for-orion/victory_conditions_overhaul/db/cdir_events_mission_option_junctions_tables/vco.tsv#L34)). That region does not exist on `cr_oldworld` (Castle Drachenfels is `cr_oldworld_region_castle_drachenfels`), so the `MOVE_TO_REGION` mission will fail to generate/resolve and block the quest battle unless patched. Immortal Empires coordinates on `vco_custom_quest_orion_drachenfels`:** The quest battle marker in [vco.tsv](file:///C:/Users/dimos/Mod%20Development/tww3-vco-patch-for-orion/victory_conditions_overhaul/db/missions_tables/vco.tsv#L64) uses IE coordinates (`location_x = 311`, `location_y = 477`) and does not yet have a `cr_oldworld` coordinate override in [__pow_ext.tsv](file:///C:/Users/dimos/Mod%20Development/tww3-vco-patch-for-orion/pow_a_vco_auto_patch_old_world/db/missions_tables/__pow_ext.tsv).

local missions = {
[[
 		mission
	{
		victory_type vco_victory_type_wef_ori_1_oak_of_ages;
		key wh_main_short_victory;
		issuer VCO_ISSUER_IME_1;
		primary_objectives_and_payload
		{
			objective
			{
				override_text mission_text_text_vco_wef_ori_1_oak_of_ages;
				type SCRIPTED;
				script_key vco_dummy;
			}

                objective
                {
                    type CONSTRUCT_BUILDING_IN_PROVINCES;
                    faction wh_dlc05_wef_wood_elves;
                    province cr_oldworld_province_yn_edri_eternos;
                    building_level wh_dlc05_wef_oak_of_ages_5;
                }

                objective
                {
                    override_text mission_text_text_pow_ext_wef_orion_1_defend_oak;
                    type FIGHT_SET_PIECE_BATTLE;
                    set_piece_battle wh_dlc05_qb_wef_grand_defense_of_the_oak;
                }

                objective
                {
                    type DESTROY_FACTION;
                    faction wh2_dlc11_vmp_the_barrow_legion;
                    faction wh2_dlc15_grn_broken_axe;
                    faction wh2_main_skv_clan_skryre;
                    faction wh_dlc05_bst_morghur_herd;
                    confederation_valid;
                }

                payload
                {
                    effect_bundle
                    {
                        bundle_key vco_victory_payload_wef_ori_1_oak_of_ages;
                        turns 1;
                    }

                    text_display vco_text_display_orion_unique_glade_lord;

                    effect_bundle
                    {
                        bundle_key vco_victory_payload_all_campaign_victory_dummy;
                        turns 0;
                    }
                }
            }
        }
    ]],
    [[
        mission
        {
            victory_type vco_victory_type_wef_ori_2_laurelorn_forest;
            key wh_main_long_victory;
            issuer VCO_ISSUER_IME_2;
            primary_objectives_and_payload
            {
                objective
                {
                    override_text mission_text_text_vco_wef_ori_2_laurelorn_forest;
                    type SCRIPTED;
                    script_key vco_dummy;
                }

                objective
                {
                    type CONSTRUCT_BUILDING_IN_PROVINCES;
                    faction wh_dlc05_wef_wood_elves;
                    province cr_oldworld_province_laurelorn_forest;
                    building_level wh2_main_special_salzenmund_laurelorn_wef_1;
                }

                objective
                {
                    override_text mission_text_text_vco_wef_ori_2_laurelorn_forest_1;
                    type CONTROL_N_REGIONS_FROM;
                    total 5;
                    region cr_oldworld_region_oldenlitz;
                    region cr_oldworld_region_vorbegwerk;
                    region cr_oldworld_region_aarnau;
                    region cr_oldworld_region_drachenhohle;
                    region cr_oldworld_region_dietershafen;
                }

                payload
                {
                    effect_bundle
                    {
                        bundle_key vco_victory_payload_wef_ori_2_laurelorn_forest;
                        turns 1;
                    }

                    effect_bundle
                    {
                        bundle_key vco_victory_payload_all_campaign_victory_dummy;
                        turns 0;
                    }

                    game_victory;
                }
            }
        }
    ]]
};

return missions;
