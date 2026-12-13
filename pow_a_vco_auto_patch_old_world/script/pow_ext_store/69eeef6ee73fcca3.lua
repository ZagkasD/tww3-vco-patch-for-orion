--[[
    POW Extended — Shared Runtime Support Module (__pow_ext_runtime.lua / 69eeef6ee73fcca3.lua)

    First script loaded in the v2.0.0 manifest bucket (`__pow_ext_manifest.lua`).
    Populates runtime helper functions and shared state on the global `pow_ext`
    table initialized by `__pow_ext_bootstrap.lua`, consumed by the universal
    route dispatcher (`fd7396032b1c115b.lua`), generic framework listeners, and
    faction-specific stubs.

    Provided API on `pow_ext`:
      - `pow_ext.log(msg)`                          — `[POW_EXT]` logger wrapper around `ModLog`.
      - `pow_ext.for_each_active(section, fn)`      — Iterates config entries belonging to active human factions.
      - `pow_ext.trigger_our_missions(fk, missions)`— Fires custom mission strings once per faction under the deference guard.
      - `pow_ext.is_classic_campaign()`             — Cached check for Old World Classic (`cr_oldworldclassic`).
      - `pow_ext.is_debug()`                        — Checks `pow_ext_config.debug`.
      - `pow_ext.is_human_faction(faction_key)`     — Safe `pcall`-guarded check that a faction exists and is human-controlled.
      - `pow_ext.get_threshold(fk, key, fallback)`  — Campaign-aware (`classic` / `main`) threshold lookup with cross-variant fallback.
--]]

-- =============================================================================
-- Shared Global State
-- =============================================================================

pow_ext = pow_ext or {}
pow_ext.our_triggered = pow_ext.our_triggered or {}     -- set<faction_key, true> preventing duplicate mission firing per faction
pow_ext.notified = pow_ext.notified or {}               -- set<faction_key, true> preventing duplicate "Auto-Patch Applied" events
pow_ext._calling_self = pow_ext._calling_self or false  -- re-entrancy guard checked by bootstrap's deference wrap on trigger_custom_mission_from_string
pow_ext.active_factions = pow_ext.active_factions or {} -- set<faction_key, true> populated by bootstrap for uncovered human factions
pow_ext.mod_version = "2.0.0"

-- =============================================================================
-- Logging
-- =============================================================================

--- Emits a `[POW_EXT]` prefixed message to `ModLog` if available.
---@param msg any
local function pow_ext_log(msg)
    if ModLog then ModLog("[POW_EXT] " .. tostring(msg)) end
end
pow_ext.log = pow_ext_log

pow_ext_log("__pow_ext_runtime.lua sourcing")

-- =============================================================================
-- Active-Faction Iteration & Mission Triggering
-- =============================================================================

--- Invokes `fn(faction_key, value)` for each entry in a faction-keyed config
--- `section` whose `faction_key` is present in `pow_ext.active_factions`.
---@param section table<string, any>|nil Faction-keyed configuration table (e.g. `pow_ext_config.route_prereqs`).
---@param fn fun(faction_key: string, value: any)
function pow_ext.for_each_active(section, fn)
    if type(section) ~= "table" then return end
    local af = pow_ext.active_factions or {}
    for faction_key, value in pairs(section) do
        if af[faction_key] then
            fn(faction_key, value)
        end
    end
end

--- Fires every non-empty mission definition string in `missions` for
--- `faction_key` synchronously, at most once per faction per session.
--- Sets `pow_ext._calling_self = true` around the engine calls so bootstrap's
--- deference wrapper does not mistake our own triggers for an external mod.
---@param faction_key string
---@param missions string[] Ordered array of custom mission definition strings.
function pow_ext.trigger_our_missions(faction_key, missions)
    if pow_ext.our_triggered[faction_key] then return end
    pow_ext.our_triggered[faction_key] = true
    pow_ext._calling_self = true
    pow_ext_log("trigger_our_missions(" .. tostring(faction_key) ..
        "): firing " .. tostring(#missions) .. " missions")
    for _, mission in ipairs(missions) do
        if mission and mission ~= "" then
            cm:trigger_custom_mission_from_string(faction_key, mission)
        end
    end
    pow_ext._calling_self = false
end

-- =============================================================================
-- Campaign, Debug & Faction Queries
-- =============================================================================

--- Returns true if the current campaign is Old World Classic
--- (`"cr_oldworldclassic"`). Result is cached in `pow_ext._is_classic_cached`.
---@return boolean
function pow_ext.is_classic_campaign()
    if pow_ext._is_classic_cached ~= nil then
        return pow_ext._is_classic_cached
    end
    local result = false
    if cm and cm.model then
        local ok, campaign_name = pcall(function()
            return cm:model():world():campaign_name()
        end)
        if ok and type(campaign_name) == "string" then
            result = (campaign_name == "cr_oldworldclassic")
        end
    end
    pow_ext._is_classic_cached = result
    return result
end

--- Returns true when `pow_ext_config.debug` is explicitly set to `true`.
---@return boolean
function pow_ext.is_debug()
    return (pow_ext_config and pow_ext_config.debug) == true
end

--- Safely checks whether `faction_key` resolves to a valid, non-null,
--- human-controlled faction in the current campaign.
---@param faction_key string
---@return boolean
function pow_ext.is_human_faction(faction_key)
    if not (cm and cm.get_faction) then return false end
    local ok, fac = pcall(function() return cm:get_faction(faction_key) end)
    if not ok or not fac then return false end
    local ok_n, isnull = pcall(function() return fac:is_null_interface() end)
    if not ok_n or isnull then return false end
    local ok_h, h = pcall(function() return fac:is_human() end)
    return ok_h and h == true
end

-- =============================================================================
-- Configuration Threshold Lookup
-- =============================================================================

--- Looks up a numeric/config threshold `key` for `faction_key` from
--- `pow_ext_config.thresholds[faction_key]`.
--- Resolution order:
---   1. Active campaign variant (`"classic"` on `cr_oldworldclassic`, `"main"` otherwise).
---   2. Alternate campaign variant (`"main"` if active is `"classic"`, or vice versa).
---   3. Provided `fallback` value.
---@param faction_key string
---@param key string
---@param fallback any
---@return any
function pow_ext.get_threshold(faction_key, key, fallback)
    if not (pow_ext_config and pow_ext_config.thresholds) then
        return fallback
    end
    local by_campaign = pow_ext_config.thresholds[faction_key]
    if not by_campaign then return fallback end

    local is_classic = pow_ext.is_classic_campaign and pow_ext.is_classic_campaign()
    local active = is_classic and "classic" or "main"
    local alt = (active == "classic") and "main" or "classic"

    local function lookup(campaign_key)
        local params = by_campaign[campaign_key]
        if not params then return nil end
        local v = params[key]
        if v == nil then return nil end
        return v
    end

    local v = lookup(active)
    if v ~= nil then return v end
    v = lookup(alt)
    if v ~= nil then return v end
    return fallback
end
