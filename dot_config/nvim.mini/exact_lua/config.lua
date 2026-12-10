-- ~/.config/nvim.mini/lua/config.lua
-- Single configuration entrypoint for nvim.mini.
--
-- Merges repository defaults below with per-machine overrides from
-- `lua/local.lua` (if present) once at startup. Every other module reads
-- `require("config")` instead of requiring `local` directly, so defaults,
-- missing keys, and machine overrides follow one deterministic rule:
--
--   defaults (this file) < per-machine overrides (lua/local.lua)
--
-- For rare post-plugin overrides (tweaking a keymap or option after all
-- plugins have loaded), `lua/local.lua` may define `M.post_setup = function(cfg)`.
-- `init.lua` invokes it once at the very end of startup.

local defaults = {
    -- Project root markers (used by root_lcd autocmd, picker, and explorer).
    -- Keep this intentionally small: explicit overrides first, then VCS, then
    -- editor / workspace-local markers that can stand in for project roots.
    root_patterns = {
        ".root", -- explicitly override root

        -- Version control
        ".git",
        ".jj",
        ".svn",
        ".hg",

        -- Editor / local workspace config
        ".lazy.lua",
        ".editorconfig",
        ".nvim.lua",
        ".vscode",
        ".zed",
        ".vs",
        ".vim",
        ".idea",
        ".direnv",
    },

    -- Per-filetype indent widths.
    -- Any filetype not listed falls back to the global shiftwidth in options.lua.
    indent = {
        -- 2-space filetypes
        json       = 2,
        html       = 2,
        css        = 2,
        -- 4-space filetypes
        markdown   = 4,
        quarto     = 4,
        javascript = 4,
        typescript = 4,
        c          = 4,
        cpp        = 4,
        python     = 4,
        rust       = 4,
        cmake      = 4,
        proto      = 4,
        nu         = 4,
    },

    -- Format is always manual (never triggered automatically on save).
    -- Set to true in local.lua to re-enable autoformat globally.
    autoformat = false,

    -- Per-machine switches (override in lua/local.lua)
    lang = {},
    transparent = false,
    image = false,
    wakatime = false,
    ai = {
        supermaven = false,
        codecompanion = false,
        codecompanion_adapter = {},
    },
    lsp = {
        references = "loclist", -- "loclist" | "picker"
    },
}

local ok_local, local_cfg = pcall(require, "local")
if not ok_local or type(local_cfg) ~= "table" then
    local_cfg = {}
end

-- Extract optional post-setup hook before deep-merging data tables.
local post_setup = type(local_cfg.post_setup) == "function" and local_cfg.post_setup or nil
local local_data = vim.deepcopy(local_cfg)
local_data.post_setup = nil

local M = vim.tbl_deep_extend("force", defaults, local_data)
M.post_setup = post_setup

-- Resolve the current project root from our explicit marker list and fall
-- back to Neovim's current working directory when no marker is found.
-- Keep this in one place so explorer, pickers, and cwd-related autocmds all
-- agree on what "project root" means.
function M.project_root(bufnr)
    return vim.fs.root(bufnr or 0, M.root_patterns) or vim.uv.cwd()
end

return M
