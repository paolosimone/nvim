-- Animated cursor trail ("smear") when the cursor jumps around
return {
  "sphamba/smear-cursor.nvim",
  event = "VeryLazy", -- no need to load before the UI is up
  opts = {}, -- defaults are fine; see the plugin README to tune the animation
}
