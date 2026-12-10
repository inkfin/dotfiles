-- ~/.config/nvim.mini/lua/plugins/colorscheme.lua
-- Theme: tokyonight.nvim

require("pack").add("https://github.com/folke/tokyonight.nvim")

local ok, tokyonight = pcall(require, "tokyonight")
if not ok then return end

local cfg = require("config")
local util = require("util")

tokyonight.setup({
    style         = "night",   -- night | storm | moon | day
    light_style   = "day",
    transparent   = cfg.transparent == true,
    terminal_colors = true,

    styles = {
        comments  = { italic = true },
        keywords  = { italic = true },
        functions = {},
        variables = {},
        -- Background for sidebars and picker-style UIs.
        sidebars  = "dark",
        floats    = "dark",
    },

    sidebars = { "neo-tree", "qf", "help", "terminal" },
})

vim.cmd.colorscheme("tokyonight")

-- Single source of truth for global highlight overrides. Registered via
-- util.hl() so they apply now and survive any subsequent `:colorscheme` reload.
util.hl("colorscheme_overrides", function()
    vim.api.nvim_set_hl(0, "LspInlayHint", { fg = "#87744d", bg = "NONE" })
    if cfg.transparent then
        vim.api.nvim_set_hl(0, "Normal",      { bg = "NONE", ctermbg = "NONE" })
        vim.api.nvim_set_hl(0, "NormalNC",    { bg = "NONE", ctermbg = "NONE" })
        vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE", ctermbg = "NONE" })
        vim.api.nvim_set_hl(0, "SignColumn",  { bg = "NONE", ctermbg = "NONE" })
        vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "NONE", ctermbg = "NONE" })
    end
end)
