-- ~/.config/nvim.mini/lua/plugins/undotree.lua
-- mbbill/undotree: visual undo history tree

require("pack").add("https://github.com/mbbill/undotree")

vim.g.undotree_WindowLayout = 3

-- Enable diff panel only if the system diff binary is available
vim.g.undotree_DiffAutoOpen = (vim.fn.executable("diff") == 1) and 1 or 0

require("util").map("n", "U", function()
    vim.cmd.UndotreeToggle()
    vim.cmd.UndotreeFocus()
end, { noremap = true, desc = "Toggle undotree" })
