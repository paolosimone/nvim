-- Shallow entry point: each module lives in lua/config/keymaps/
-- "leader" must come first, so the other files' <leader> mappings use it
require("config.keymaps.leader")
require("config.keymaps.window")
require("config.keymaps.tab")
require("config.keymaps.navigation")
require("config.keymaps.edit")
require("config.keymaps.repeat") -- before multicursor, which uses it
require("config.keymaps.multicursor")
require("config.keymaps.terminal")
require("config.keymaps.diff")
