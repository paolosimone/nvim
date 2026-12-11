-- Animated cursor trail ("smear") when the cursor jumps around
return {
  "sphamba/smear-cursor.nvim",
  event = "VeryLazy", -- no need to load before the UI is up
  opts = {
    min_horizontal_distance_smear = 2,
    min_vertical_distance_smear = 2,
    smear_insert_mode = false,
  },
}
