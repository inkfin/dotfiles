-- ~/.config/nvim.lazyvim/lua/config/util.lua
-- Lightweight shared helpers for keymap conflict tracking and theme-safe
-- highlights, mirroring nvim.mini/lua/util.lua while respecting lazy.nvim's
-- key handler.

local M = {}

-- ─── Keymap registry & quiet conflict tracking ──────────────────────────────

local _keymaps = {}    -- [mode][normalized_lhs] = { lhs, source, desc }
local _conflicts = {}  -- list of conflict records
local _hooks_installed = false

local function caller_source(level)
    local info = debug.getinfo(level, "Sl")
    if not info then return "unknown" end
    local src = (info.source or ""):gsub("^@", "")
    local short = src:match("lua/(.+)$") or src
    if info.currentline and info.currentline > 0 then
        return string.format("%s:%d", short, info.currentline)
    end
    return short
end

local function ensure_conflict_hooks()
    if _hooks_installed then return end
    _hooks_installed = true

    vim.api.nvim_create_user_command("KeymapConflicts", function()
        if #_conflicts == 0 then
            vim.notify("No keymap conflicts detected.", vim.log.levels.INFO, { title = "nvim.lazyvim" })
            return
        end

        local lines = { string.format("Keymap conflicts (%d):", #_conflicts) }
        for _, c in ipairs(_conflicts) do
            table.insert(lines, string.format(
                "  [%s] %s\n    first: %s (%s)\n    later: %s (%s)",
                c.mode,
                c.lhs,
                c.prev_source,
                c.prev_desc or "no desc",
                c.next_source,
                c.next_desc or "no desc"
            ))
        end
        vim.notify(table.concat(lines, "\n"), vim.log.levels.WARN, { title = "nvim.lazyvim" })
    end, { desc = "Show keymap conflicts detected during startup" })

    -- Surface at most ONE summary notification after VeryLazy plugins finish.
    vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("nvim_lazyvim_keymap_conflicts", { clear = true }),
        pattern = "VeryLazy",
        once = true,
        callback = function()
            vim.schedule(function()
                if #_conflicts == 0 then return end
                vim.notify(
                    string.format(
                        "%d keymap conflict(s) detected — run :KeymapConflicts",
                        #_conflicts
                    ),
                    vim.log.levels.WARN,
                    { title = "nvim.lazyvim" }
                )
            end)
        end,
    })
end

--- Register a keymap with LazyVim's lazy-key guard and quiet conflict tracking.
--- Extra `opts` fields consumed here (stripped before vim.keymap.set):
---   - `override` (boolean): explicitly allow replacing an existing mapping.
---   - `respect_lazy` (boolean): skip if lazy.nvim owns an active key handler
---     for this lhs (default false; set true in config/keymaps.lua).
---   - `_source_level` (integer): internal stack depth override for wrappers.
---@param mode string|string[]
---@param lhs string
---@param rhs string|function
---@param opts? table
function M.map(mode, lhs, rhs, opts)
    ensure_conflict_hooks()

    local map_opts = vim.tbl_extend("force", {}, opts or {})
    local allow_override = map_opts.override == true
    local respect_lazy = map_opts.respect_lazy == true
    local source_level = map_opts._source_level or 3
    map_opts.override = nil
    map_opts.respect_lazy = nil
    map_opts._source_level = nil

    if respect_lazy then
        local ok_handler, handler = pcall(require, "lazy.core.handler")
        if ok_handler and handler.handlers and handler.handlers.keys then
            local keys = handler.handlers.keys
            local modes = type(mode) == "table" and mode or { mode }
            for _, m in ipairs(modes) do
                if keys.active[keys.parse({ lhs, mode = m }).id] then
                    return
                end
            end
        end
    end

    map_opts.silent = map_opts.silent ~= false
    if map_opts.remap and not vim.g.vscode then
        map_opts.remap = nil
    end

    if map_opts.buffer == nil then
        local modes = type(mode) == "table" and mode or { mode }
        local norm_lhs = vim.keycode(lhs)
        local src = caller_source(source_level)

        for _, m in ipairs(modes) do
            _keymaps[m] = _keymaps[m] or {}
            local prev = _keymaps[m][norm_lhs]
            if prev and not allow_override then
                table.insert(_conflicts, {
                    mode = m,
                    lhs = lhs,
                    prev_source = prev.source,
                    prev_desc = prev.desc,
                    next_source = src,
                    next_desc = map_opts.desc,
                })
            end
            _keymaps[m][norm_lhs] = {
                lhs = lhs,
                source = src,
                desc = map_opts.desc,
            }
        end
    end

    vim.keymap.set(mode, lhs, rhs, map_opts)
end

---@return table[]
function M.conflicts()
    return _conflicts
end

-- ─── Theme-safe highlight registration ──────────────────────────────────────
--
-- Applies highlights immediately (important because LazyVim loads
-- config/autocmds.lua on VeryLazy, AFTER the initial ColorScheme event has
-- already fired) AND replays them on every subsequent ColorScheme event.

---@param name string Unique group identifier
---@param fn fun() Callback that calls `vim.api.nvim_set_hl(...)`
function M.hl(name, fn)
    fn()
    vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("nvim_lazyvim_hl_" .. name, { clear = true }),
        pattern = "*",
        callback = fn,
    })
end

return M
