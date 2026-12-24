--[[
    POW Extended — Orion Faction Script (pow_ext_wef_orion.lua)

    Faction-specific v2.0.0 store script for Orion (`wh_dlc05_wef_wood_elves`),
    loaded by `__pow_ext_bootstrap.lua` at post-first-tick via
    `resolve_and_load()` on both new campaigns and loaded saves.
--]]

local FACTION_KEY = "wh_dlc05_wef_wood_elves"

local function pow_ext_wef_orion_main()
    local pow = core and core:get_static_object("pow")
    if not (pow and pow:is_pow_campaign()) then
        return
    end
    if not (pow_ext and pow_ext.is_human_faction and pow_ext.is_human_faction(FACTION_KEY)) then
        return
    end

    local campaign = cm and cm.get_campaign_name and cm:get_campaign_name() or "unknown"
    if pow_ext.log then
        pow_ext.log("pow_ext_wef_orion.lua loaded (faction=" .. FACTION_KEY .. ", campaign=" .. tostring(campaign) .. ")")
    end
end

pow_ext_wef_orion_main()
