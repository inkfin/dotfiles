-- init.lua
-- Minimal Neovim config using built-in vim.pack (Neovim 0.12+)
--
-- Startup pipeline (strict one-way override order: later layers may override
-- earlier ones; keymap collisions without `override = true` are logged and
-- surfaced once via `:KeymapConflicts`):
--   1. Config    : `config.lua` merges repo defaults + per-machine `local.lua`
--   2. Core      : `options.lua` (pure options), `autocmds.lua` (core autocmds)
--   3. Plugins   : `pack.load()` runs Phase 1 (collect specs) → vim.pack.add →
--                  Phase 2 (configure strictly in the order listed below)
--   4. Keymaps   : `keymaps.lua` (editor-level keymaps + commands)
--   5. Post-hook : optional `local.lua` `M.post_setup(cfg)` for machine-local
--                  overrides that must run after plugins and keymaps.

local cfg  = require("config")
local pack = require("pack")

-- 1. Core editor settings (no plugins, loaded directly)
require("options")
require("autocmds")

-- 2. Plugin modules (ordered by dependency layer; every module calls
--    `pack.add()` or `pack.wait()` at the top so Phase 2 runs in this exact order)
pack.load({
    -- Layer A: Theme & foundational UI (colorscheme first so `hi clear` runs
    -- before plugin highlights; mini.icons before snacks dashboard renders)
    "plugins.colorscheme",
    "plugins.mini",
    "plugins.snacks",
    "plugins.noice",
    "plugins.trouble",

    -- Layer B: Editing, navigation & views
    "plugins.treesitter",
    "plugins.markup",
    "plugins.gitsigns",
    "plugins.flash",
    "plugins.marks",
    "plugins.multicursor",
    "plugins.undotree",
    "plugins.picker",
    "plugins.explorer",
    "plugins.bufferline",
    "plugins.lualine",
    "plugins.terminal",

    -- Layer C: LSP, formatting, completion & debugging
    "plugins.conform",
    "plugins.lsp",
    "plugins.blink",
    "plugins.dap",

    -- Layer D: AI, prose & utilities
    "plugins.supermaven",
    "plugins.codecompanion",
    "plugins.jieba",
    "plugins.wakatime",
    "plugins.pack_ext",

    -- Layer E: Keymap discovery (last so all groups/mappings are registered)
    "plugins.which-key",
})

-- 3. Core editor keymaps & Ex commands
require("keymaps")

-- 4. Optional machine-local post-startup overrides (defined in lua/local.lua)
if type(cfg.post_setup) == "function" then
    cfg.post_setup(cfg)
end
