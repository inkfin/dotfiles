-- ~/.config/nvim.mini/lua/util.lua
-- Lightweight shared helpers for keymap conflict tracking and theme-safe
-- highlights. Kept intentionally small so every module can use it without
-- adding startup overhead.

local M = {}

-- ─── Keymap registry & quiet conflict tracking ──────────────────────────────
--
-- Tracks global keymaps registered through `util.map()` so accidental
-- silent overwrites across modules are caught without spamming startup UI.
-- When a conflict happens:
--   - It is recorded in `_conflicts` (the later mapping still wins so editor
--     behavior is never broken unexpectedly).
--   - At VimEnter, if any conflict exists, a SINGLE summary notification is
--     emitted pointing to `:KeymapConflicts`. Zero conflicts = completely quiet.
--   - Pass `override = true` in `opts` to explicitly acknowledge an intentional
--     override and suppress conflict recording.

local _keymaps = {}    -- [mode][normalized_lhs] = { lhs, source, desc }
local _conflicts = {}  -- list of conflict records
local _vim_enter_hooked = false

local function caller_source(level)
    local info = debug.getinfo(level, "Sl")
    if not info then return "unknown" end
    local src = info.source or ""
    -- Trim leading '@' and shorten path to the part after `lua/` when possible.
    src = src:gsub("^@", "")
    local short = src:match("lua/(.+)$") or src
    if info.currentline and info.currentline > 0 then
        return string.format("%s:%d", short, info.currentline)
    end
    return short
end

local function ensure_conflict_hooks()
    if _vim_enter_hooked then return end
    _vim_enter_hooked = true

    vim.api.nvim_create_user_command("KeymapConflicts", function()
        if #_conflicts == 0 then
            vim.notify("No keymap conflicts detected.", vim.log.levels.INFO, { title = "nvim.mini" })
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
        vim.notify(table.concat(lines, "\n"), vim.log.levels.WARN, { title = "nvim.mini" })
    end, { desc = "Show keymap conflicts detected during startup" })

    vim.api.nvim_create_autocmd("VimEnter", {
        group = vim.api.nvim_create_augroup("nvim_mini_keymap_conflicts", { clear = true }),
        once = true,
        callback = function()
            if #_conflicts == 0 then return end
            vim.schedule(function()
                vim.notify(
                    string.format(
                        "%d keymap conflict(s) detected — run :KeymapConflicts",
                        #_conflicts
                    ),
                    vim.log.levels.WARN,
                    { title = "nvim.mini" }
                )
            end)
        end,
    })
end

--- Register a keymap with `silent = true` by default and lightweight conflict
--- tracking for global mappings.
---
--- Extra `opts` fields consumed by this helper (not passed to vim.keymap.set):
---   - `override` (boolean): explicitly allow replacing an existing mapping
---     without recording a conflict.
---   - `_source_level` (integer): internal stack depth override for wrappers.
---@param mode string|string[]
---@param lhs string
---@param rhs string|function
---@param opts? table
function M.map(mode, lhs, rhs, opts)
    ensure_conflict_hooks()

    local map_opts = vim.tbl_extend("force", { silent = true }, opts or {})
    local allow_override = map_opts.override == true
    local source_level = map_opts._source_level or 3
    map_opts.override = nil
    map_opts._source_level = nil

    -- Only track global keymaps; buffer-local mappings are scoped to a buffer
    -- and intentionally shadow global defaults (e.g. LspAttach, FileType).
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

--- Inspect recorded conflicts programmatically (useful for headless checks).
---@return table[]
function M.conflicts()
    return _conflicts
end

-- ─── Theme-safe highlight registration ──────────────────────────────────────
--
-- Applies highlight overrides immediately AND replays them on every ColorScheme
-- event so `:colorscheme` (which runs `hi clear`) can never silently wipe
-- plugin-defined highlight groups regardless of load order.

---@param name string Unique group identifier (used for augroup deduplication)
---@param fn fun() Callback that calls `vim.api.nvim_set_hl(...)`
function M.hl(name, fn)
    fn()
    vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("nvim_mini_hl_" .. name, { clear = true }),
        pattern = "*",
        callback = fn,
    })
end

return M
