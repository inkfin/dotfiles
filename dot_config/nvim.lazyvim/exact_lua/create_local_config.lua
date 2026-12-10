-- local_config.lua
-- machine specific configuration

--------------------------
-- Plugins disable list --

_G.disable_plugins = {

    --- extensions
    firenvim = true,
    sonarlint = true,
    flash = true,
    org = true,
    notebook = true,
    quarto = true,

    --- languages
    --cpp = true,
    --cmake = true,
    --python = true,
    --rust = true,
    c3 = true,
    typescript = true,
    go = true,
    -- shaders
    glsl = true,
    wgsl = true,
    -- typesets
    typst = true,
    tex = true,

    --- debugging
    --dap = true
    --overseer = true,

    --- AI
    copilot = true,
    codecompanion = true, -- free replacement for copilot
    harper = true,

    --- input method
    rime = true,
    --im_select = true,

    --- UI
    --noise = true, -- input command
    --notify = true, -- notification

    --wakatime = true,
    ticktick = true,
    image = true,
}

-- slow down the initialization process
--vim.g.potato_computer = true

-- Optional post-startup override hook (runs once after VeryLazy, plugins, and
-- config/keymaps have all loaded). Use `require("config.util").map(..., { override = true })`
-- when intentionally replacing a default keymap on this machine.
-- _G.local_post_setup = function()
-- end

--------------------------
