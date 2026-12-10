-- ~/.config/nvim.mini/lua/plugins/explorer.lua
-- File exploration: Snacks.explorer (sidebar) + oil.nvim (buffer editing)

require("pack").add("https://github.com/stevearc/oil.nvim")

local cfg = require("config")
local map = require("util").map

--------------------------
-- Snacks Explorer
--------------------------
-- Enabled via snacks.lua (explorer = { enabled = true, replace_netrw = true })
-- Rename/move inside the explorer automatically calls Snacks.rename.rename_file(),
-- which sends LSP workspace/willRenameFiles + workspace/didRenameFiles.

map("n", "<leader>e", function()
    Snacks.explorer({ cwd = cfg.project_root(0) })
end, { desc = "Explorer (root)" })

map("n", "<leader>E", function()
    Snacks.explorer({ cwd = vim.uv.cwd() })
end, { desc = "Explorer (cwd)" })

--------------------------
-- oil.nvim
--------------------------
local ok, oil = pcall(require, "oil")
if not ok then return end

oil.setup({
    -- oil owns netrw: opening a directory (nvim ., vim -, netrw) shows oil
    default_file_explorer = true,

    columns = { "icon" },

    skip_confirm_for_simple_edits = true,

    view_options = {
        show_hidden     = false,   -- toggle with g.
        hide_gitignored = true,
    },

    float = {
        padding = 2,
        border  = "rounded",
    },

    -- Notify LSP on rename/move
    lsp_file_methods = {
        enabled          = true,
        timeout_ms       = 1000,
        autosave_changes = false,
    },
})

-- Float: edit the parent dir of the current file
map("n", "<leader>o", function() oil.toggle_float() end,
    { desc = "Oil float (parent dir)" })

-- vim-vinegar style: open parent dir in split
map("n", "-", "<CMD>Oil<CR>",
    { desc = "Oil (parent dir)" })

-- Terminal paste of a single file path in a directory view (normal mode) opens it.
local normal_paste = vim.paste
local chunks

local function open_pasted_path(text)
    text = text:gsub("\r?\n$", "")
    if text == "" or text:find("%c") or text:find("://", 1, true) then
        vim.notify("Paste a single file path", vim.log.levels.WARN)
        return
    end
    local path = vim.fn.fnamemodify(text, ":p")
    if vim.fn.filereadable(path) == 0 then
        vim.notify("File not found: " .. text, vim.log.levels.WARN)
        return
    end
    vim.cmd.edit({ args = { path }, magic = { file = false, bar = false } })
end

vim.paste = function(lines, phase)
    if phase == -1 or phase == 1 then
        local ft = vim.bo.filetype
        chunks = (ft == "oil" or ft == "netrw") and vim.fn.mode() == "n" and {} or nil
    end
    if not chunks then
        return normal_paste(lines, phase)
    end
    table.insert(chunks, table.concat(lines, "\n"))
    if phase == -1 or phase == 3 then
        local text = table.concat(chunks)
        chunks = nil
        open_pasted_path(text)
    end
    return true
end
