-- bootstrap lazy.nvim, LazyVim and your plugins
--
-- Startup & override pipeline:
--   1. utils.func       : shared helpers
--   2. local_config     : per-machine feature switches (`_G.disable_plugins`,
--                         `_G.ai_config`, optional `_G.local_post_setup`)
--   3. config.lazy      : lazy.nvim + LazyVim core/extras + user plugins
--                         (LazyVim loads config/options before plugins, then
--                          config/autocmds and config/keymaps on VeryLazy)
--   4. local_post_setup : optional machine-local post-override hook run once
--                         after VeryLazy so late overrides have a single home.

require("utils.func")

-- Load machine-local switches safely so missing local_config.lua never crashes.
pcall(require, "local_config")
_G.disable_plugins = _G.disable_plugins or {}

require("config.lazy")

if type(_G.local_post_setup) == "function" then
    vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("nvim_lazyvim_local_post_setup", { clear = true }),
        pattern = "VeryLazy",
        once = true,
        callback = function()
            vim.schedule(_G.local_post_setup)
        end,
    })
end
