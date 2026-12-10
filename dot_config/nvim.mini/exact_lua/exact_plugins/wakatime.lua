-- ~/.config/nvim.mini/lua/plugins/wakatime.lua
-- WakaTime: coding time tracking.
--
-- Gated behind `require("local").wakatime` so it stays opt-in per machine.
-- Requires a WakaTime API key (~/.wakatime.cfg) once enabled.

if require("config").wakatime ~= true then return end

require("pack").add("https://github.com/wakatime/vim-wakatime")
