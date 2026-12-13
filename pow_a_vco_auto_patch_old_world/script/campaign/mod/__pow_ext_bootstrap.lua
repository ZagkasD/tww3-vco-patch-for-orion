--[[
    POW Extended — Campaign Autoload Bootstrap (__pow_ext_bootstrap.lua)

    Single campaign-mod entry point loaded automatically by the game engine from
    `script/campaign/mod/`. Coordinates version-safe loading of hash-named scripts
    in `script/pow_ext_store/` via `__pow_ext_manifest.lua` and defers cleanly
    when another mod (eg. Old World Victory Conditions & Crisis by Prkenstein) already handles a human faction.

    Boot lifecycle:
      1. Autoload (file execution):
         - Initializes the global `pow_ext` namespace and diagnostic state.
         - Registers two first-tick callbacks:
             a) Save stamping: persists `MOD_VERSION` into campaign save data on
                new games so existing saves keep loading a compatible bucket.
             b) `dispatch()`: installs the external-trigger deference wrapper
                around `cm:trigger_custom_mission_from_string` and queues
                `resolve_and_load()` for post-first-tick.
      2. First-tick:
         - Any call to `cm:trigger_custom_mission_from_string` made outside
           `pow_ext._calling_self` increments `pow_ext.external_triggers[faction]`.
      3. Post-first-tick (`resolve_and_load`):
         - Loads `__pow_ext_manifest.lua` and resolves the best version bucket
           for the save's stamped version.
         - Legacy buckets (`major < NEW_STYLE_MIN_MAJOR`, e.g. 1.2.0) execute
           via `load_bucket_oldstyle()`, shimming first-tick callback registrars
           to run immediately.
         - New-style buckets (`major >= NEW_STYLE_MIN_MAJOR`, e.g. 2.0.0) build
           `pow_ext.active_factions` from human factions lacking external
           coverage. If none remain, the bucket is skipped completely (zero
           footprint); otherwise shared files and matching faction-tagged stubs
           are loaded.
--]]

-- =============================================================================
-- Configuration & Constants
-- =============================================================================

local MOD_VERSION = "2.0.0";           -- substituted at pack time
local STAMP_KEY = "pow_ext_mod_version_at_start"; -- campaign saved-value key recording the mod build at campaign start
local STORE_DIR = "script/pow_ext_store/";        -- base path for hash-named store scripts
local MANIFEST_PATH = STORE_DIR .. "__pow_ext_manifest"; -- manifest module path (resolved without .lua extension)
local NEW_STYLE_MIN_MAJOR = 2;   -- buckets with major >= this use post-first-tick deference & faction filtering; older buckets use the run-now legacy shim

local DEV = true; -- enables verbose [POW_EXT_BOOT] logging and records faction-skipped hashes in dispatch_info

-- =============================================================================
-- Shared Global State
-- =============================================================================

pow_ext = pow_ext or {};
pow_ext.dispatch_info = pow_ext.dispatch_info or {};         -- telemetry populated during resolve_and_load (save_version, bucket, mod_build, loaded, failed, deferred, skipped)
pow_ext.mod_version = MOD_VERSION;                           -- active build version exposed to runtime/store modules
pow_ext.external_triggers = pow_ext.external_triggers or {}; -- map<faction_key, number> of custom missions triggered by other mods
pow_ext.active_factions = pow_ext.active_factions or {};     -- set<faction_key, true> of human factions managed by POW Extended
pow_ext._calling_self = pow_ext._calling_self or false;      -- re-entrancy guard set by pow_ext.trigger_our_missions to avoid self-counting

-- =============================================================================
-- Logging & Execution Environment
-- =============================================================================

--- Always emits a `[POW_EXT_BOOT]` line to `ModLog` (used for fatal/load errors).
---@param msg any
local function bootlog(msg)
    if ModLog then ModLog("[POW_EXT_BOOT] " .. tostring(msg)) end
end

--- Emits a `[POW_EXT_BOOT]` diagnostic line to `ModLog` only when `DEV` is true.
---@param msg any
local function devlog(msg)
    if DEV and ModLog then ModLog("[POW_EXT_BOOT] " .. tostring(msg)) end
end

-- Capture the campaign script environment (Lua 5.1) so dynamically loaded
-- store chunks share globals such as `cm`, `ModLog`, and `pow_ext`.
local KERNEL_ENV = getfenv(1);

-- =============================================================================
-- External-Coverage Deference & Active Faction Detection
-- =============================================================================

--- Returns true if another mod has already triggered at least one custom
--- mission for `faction_key`.
---@param faction_key string
---@return boolean
function pow_ext.has_external_coverage(faction_key)
    return (pow_ext.external_triggers[faction_key] or 0) > 0;
end

--- Idempotently wraps `cm.trigger_custom_mission_from_string` to count custom
--- missions triggered by external mods (any call where `pow_ext._calling_self`
--- is false) before forwarding to the original engine method.
local function install_wrap()
    if pow_ext.wrap_installed or not (cm and cm.trigger_custom_mission_from_string) then return; end
    pow_ext.wrap_installed = true;
    devlog("deference wrap installed (first-tick)");
    local _orig = cm.trigger_custom_mission_from_string;
    cm.trigger_custom_mission_from_string = function(self, faction_key, ...)
        if not pow_ext._calling_self then
            pow_ext.external_triggers[faction_key] = (pow_ext.external_triggers[faction_key] or 0) + 1;
        end
        return _orig(self, faction_key, ...);
    end
end

--- Populates `pow_ext.active_factions` with all human factions that have not
--- received external mission coverage.
---@return integer count Number of active human factions requiring POW Extended.
local function compute_active_factions()
    pow_ext.active_factions = {};
    local n = 0;
    if not (cm and cm.get_human_factions) then return n; end
    local ok, humans = pcall(function() return cm:get_human_factions() end);
    if not ok or type(humans) ~= "table" then return n; end
    for _, fk in ipairs(humans) do
        if not pow_ext.has_external_coverage(fk) then
            pow_ext.active_factions[fk] = true;
            n = n + 1;
        end
    end
    return n;
end

-- =============================================================================
-- Semantic Version Parsing & Manifest Bucket Resolution
-- =============================================================================

--- Parses the leading `"major.minor.patch"` triplet from a version string.
--- Non-strings or malformed values fall back to `0, 0, 0`.
---@param s any
---@return integer maj, integer min, integer pat
local function parse_ver(s)
    local maj, min, pat = 0, 0, 0;
    if type(s) == "string" then
        local a, b, c = string.match(s, "^(%d+)%.(%d+)%.(%d+)");
        if a then maj, min, pat = tonumber(a), tonumber(b), tonumber(c); end
    end
    return maj, min, pat;
end

--- Lexicographical `<=` comparison between version tuples `(a1, a2, a3)` and `(b1, b2, b3)`.
---@param a1 integer
---@param a2 integer
---@param a3 integer
---@param b1 integer
---@param b2 integer
---@param b3 integer
---@return boolean
local function ver_le(a1, a2, a3, b1, b2, b3)
    if a1 ~= b1 then return a1 < b1; end
    if a2 ~= b2 then return a2 < b2; end
    return a3 <= b3;
end

--- Selects the best-matching manifest bucket for a save's stamped version.
--- Precedence order:
---   1. `best`:       same major & minor, highest patch (allows safe patch updates).
---   2. `best_le`:    same major and version <= `save_v`, highest such version.
---   3. `oldest_maj`: same major, lowest version (when all same-major buckets are newer).
---   4. `oldest`:     lowest version in the entire manifest (cross-major fallback).
---@param manifest table[] Array of `{ version = string, files = table }` entries.
---@param save_v string    Version stamped when the save was created.
---@return table|nil entry Selected manifest bucket entry, or nil if manifest is empty.
local function resolve_bucket(manifest, save_v)
    local smaj, smin, spat = parse_ver(save_v);
    local best, best_le, oldest_maj, oldest;
    for _, e in ipairs(manifest) do
        local emaj, emin, epat = parse_ver(e.version);
        -- Tier 1: exact major.minor match -> pick highest patch.
        if emaj == smaj and emin == smin then
            if not best or epat > best[4] then best = { e, emaj, emin, epat }; end
        end
        -- Tier 2: same major and <= save_v -> pick highest version <= save_v.
        if emaj == smaj and ver_le(emaj, emin, epat, smaj, smin, spat) then
            if not best_le or not ver_le(emaj, emin, epat, best_le[2], best_le[3], best_le[4]) then
                best_le = { e, emaj, emin, epat };
            end
        end
        -- Tier 3: same major -> track strictly oldest version in that major.
        if emaj == smaj then
            if not oldest_maj or (ver_le(emaj, emin, epat, oldest_maj[2], oldest_maj[3], oldest_maj[4])
                and not (emaj==oldest_maj[2] and emin==oldest_maj[3] and epat==oldest_maj[4])) then
                oldest_maj = { e, emaj, emin, epat };
            end
        end
        -- Tier 4: global fallback -> track strictly oldest version overall.
        if not oldest or (ver_le(emaj, emin, epat, oldest[2], oldest[3], oldest[4])
            and not (emaj==oldest[2] and emin==oldest[3] and epat==oldest[4])) then
            oldest = { e, emaj, emin, epat };
        end
    end
    local c = best or best_le or oldest_maj or oldest;
    return c and c[1] or nil;
end

-- =============================================================================
-- Store Script Execution & Bucket Loaders
-- =============================================================================

--- Compiles and executes a Lua file inside `KERNEL_ENV` under `pcall`.
--- Tries `path .. ".lua"` first, then `path` directly.
---@param path string Relative VFS path (with or without `.lua` suffix).
---@return boolean ok
---@return any result_or_err Return value from the chunk on success, or error message on failure.
local function run_store_file(path)
    local f = loadfile(path .. ".lua") or loadfile(path);
    if not f then return false, "loadfile returned nil for " .. tostring(path); end
    setfenv(f, KERNEL_ENV);
    return pcall(f);
end

--- Normalizes a manifest `files` entry into `(hash, optional_faction_key)`.
--- Supports bare hash strings (unconditional scripts) and `{ hash, faction }`
--- tables (faction-gated scripts).
---@param e string|{ hash: string, faction: string|nil }
---@return string hash
---@return string|nil faction
local function entry_parts(e)
    if type(e) == "table" then
        return e.hash, e.faction;
    end
    return e, nil;
end

--- Executes all eligible store scripts listed in a manifest bucket `entry`.
--- Faction-tagged scripts whose faction is absent from `pow_ext.active_factions`
--- are skipped (and logged to `pow_ext.dispatch_info.skipped` when `DEV` is true).
---@param entry { version: string, files: table }
---@return integer loaded, integer failed, integer skipped
local function load_bucket(entry)
    local loaded, failed, skipped = 0, 0, 0;
    for _, e in ipairs(entry.files) do
        local hash, faction = entry_parts(e);
        if faction and not pow_ext.active_factions[faction] then
            skipped = skipped + 1;
            if DEV then
                pow_ext.dispatch_info.skipped = pow_ext.dispatch_info.skipped or {};
                table.insert(pow_ext.dispatch_info.skipped, hash);
            end
        else
            local ok, err = run_store_file(STORE_DIR .. hash);
            if ok then loaded = loaded + 1; else failed = failed + 1; bootlog("load FAILED " .. tostring(hash) .. ": " .. tostring(err)); end
        end
    end
    return loaded, failed, skipped;
end

--- Legacy compatibility loader for buckets with `major < NEW_STYLE_MIN_MAJOR`.
--- Because `resolve_and_load` runs at post-first-tick, first-tick lifecycle
--- callbacks registered by older scripts would never fire. Temporarily shims
--- `cm`'s first-tick callback registrars to invoke callbacks immediately, runs
--- `load_bucket(entry)` inside `pcall`, and guarantees restoration afterward.
---@param entry { version: string, files: table }
---@return integer loaded, integer failed, integer skipped
local function load_bucket_oldstyle(entry)
    if not cm then return load_bucket(entry); end
    local saved = {};
    local names = { "add_first_tick_callback", "add_pre_first_tick_callback", "add_post_first_tick_callback" };
    for _, n in ipairs(names) do
        if cm[n] then
            saved[n] = cm[n];
            cm[n] = function(_self, fn) if fn then fn() end end;
        end
    end
    local ok, loaded, failed, skipped = pcall(load_bucket, entry);
    for n, fn in pairs(saved) do cm[n] = fn; end   -- restore even on error
    if not ok then
        bootlog("old-style bucket load error: " .. tostring(loaded));
        return 0, 0, 0;
    end
    return loaded, failed, skipped;
end

-- =============================================================================
-- Post-First-Tick Resolution & Dispatch
-- =============================================================================

--- Records summary metadata from a completed or deferred dispatch into
--- `pow_ext.dispatch_info`.
---@param save_v string
---@param entry table|nil
---@param loaded integer
---@param failed integer
---@param deferred boolean
local function record_dispatch(save_v, entry, loaded, failed, deferred)
    pow_ext.dispatch_info.save_version = save_v;
    pow_ext.dispatch_info.bucket = entry and entry.version or nil;
    pow_ext.dispatch_info.mod_build = MOD_VERSION;
    pow_ext.dispatch_info.loaded = loaded;
    pow_ext.dispatch_info.failed = failed;
    pow_ext.dispatch_info.deferred = deferred and true or false;
end

--- Post-first-tick dispatcher: loads the manifest, reads the save's version
--- stamp, selects the matching bucket, and executes it using either the legacy
--- run-now shim (`emaj < NEW_STYLE_MIN_MAJOR`) or new-style faction deference.
local function resolve_and_load()
    local ok_m, manifest = run_store_file(MANIFEST_PATH);
    if not ok_m or type(manifest) ~= "table" then
        bootlog("FATAL: manifest missing/invalid at " .. MANIFEST_PATH .. " (" .. tostring(manifest) .. ")");
        return;
    end
    -- Default to current MOD_VERSION if no stamp exists yet (e.g. new game or missing saved value).
    local save_v = MOD_VERSION;
    if cm and cm.get_saved_value then
        local ok_s, s = pcall(function() return cm:get_saved_value(STAMP_KEY) end);
        if ok_s and s then save_v = s; end
    end
    local entry = resolve_bucket(manifest, save_v);
    if not entry then bootlog("FATAL: no bucket for save_version=" .. tostring(save_v)); return; end

    local emaj = parse_ver(entry.version);
    if emaj < NEW_STYLE_MIN_MAJOR then
        local loaded, failed = load_bucket_oldstyle(entry);
        record_dispatch(save_v, entry, loaded, failed, false);
        devlog("dispatch[old-style/post-first-tick run-now]: save=" .. tostring(save_v) .. " -> bucket=" .. tostring(entry.version)
            .. "; loaded " .. loaded .. (failed > 0 and (", " .. failed .. " FAILED") or ""));
        return;
    end

    -- New-style deference: skip loading completely if every human faction is already covered.
    local active = compute_active_factions();
    if active == 0 then
        record_dispatch(save_v, entry, 0, 0, true);
        devlog("dispatch[new-style]: save=" .. tostring(save_v) .. " -> bucket=" .. tostring(entry.version)
            .. "; all human faction(s) externally covered -> bucket NOT loaded (deferred, zero footprint)");
        return;
    end
    -- Pre-populate dispatch metadata before loading, so store/diagnostic modules can inspect it at load time.
    pow_ext.dispatch_info.save_version = save_v;
    pow_ext.dispatch_info.bucket = entry.version;
    pow_ext.dispatch_info.mod_build = MOD_VERSION;
    pow_ext.dispatch_info.deferred = false;
    local loaded, failed, skipped = load_bucket(entry);
    pow_ext.dispatch_info.loaded = loaded;
    pow_ext.dispatch_info.failed = failed;
    devlog("dispatch[new-style/post-first-tick]: save=" .. tostring(save_v) .. " -> bucket=" .. tostring(entry.version)
        .. "; " .. active .. " active faction(s); loaded " .. loaded
        .. (skipped > 0 and (", " .. skipped .. " faction-skipped") or "")
        .. (failed > 0 and (", " .. failed .. " FAILED") or ""));
end

--- Schedules the first-tick deference wrap and queues `resolve_and_load` for
--- post-first-tick once all first-tick callbacks (including external mods) finish.
local function dispatch()
    if not (cm and cm.add_first_tick_callback) then return; end
    cm:add_first_tick_callback(function()
        install_wrap();
        cm:add_post_first_tick_callback(resolve_and_load);
    end);
end

-- =============================================================================
-- Autoload Entry Point
-- =============================================================================

-- Stamp new campaigns with the starting mod version so future updates keep
-- routing this save to a compatible manifest bucket.
if cm and cm.add_first_tick_callback then
    cm:add_first_tick_callback(function()
        if cm:is_new_game() and not cm:get_saved_value(STAMP_KEY) then
            cm:set_saved_value(STAMP_KEY, MOD_VERSION);
            devlog("stamped " .. STAMP_KEY .. " = " .. MOD_VERSION);
        end
    end);
end

devlog("kernel autoload (mod build=" .. MOD_VERSION .. ")");
dispatch();
