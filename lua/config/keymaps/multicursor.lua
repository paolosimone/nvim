-- Multicursor namespace: every extmark in it is a cursor (native Neovim 0.13 multicursor, see :h mcursor)
local mc_ns = vim.api.nvim_create_namespace('nvim.multicursor')

-- <Esc>: clear search highlight and any extra cursors (same as the native CTRL-L for cursors)
vim.keymap.set('n', '<Esc>', function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end, { silent = true, desc = 'Edit: clear search highlight and cursors' })

-- Multicursor (native, :h mcursor). Native keys: Q toggles a cursor, zq{motion} places cursors along
-- a motion, ]C / [C jump between cursors, CTRL-L clears them. Edits and motions then replay at every
-- cursor. The mappings below are thin wrappers (string rhs, so they replay correctly at each cursor).

-- Add a cursor on the line above/below: "1Q" drops a cursor here (never removes), then the primary moves.
vim.keymap.set('n', '<M-C-k>', '1Qk', { desc = 'Edit: add cursor above' })
vim.keymap.set('n', '<M-C-j>', '1Qj', { desc = 'Edit: add cursor below' })

-- Add a cursor here and move the primary to the next/previous match of the word under cursor.
-- A Lua function (not a string rhs) so it runs once on the primary instead of replaying at every cursor.
-- "*"/"#" turn on search highlighting, which paints over the cursor marks, so switch it off again.
local function add_cursor_on_match(search_key)
  return function()
    vim.cmd.normal({ '1Q' .. search_key, bang = true })
    vim.cmd.nohlsearch()
  end
end
vim.keymap.set('n', '<M-d>', add_cursor_on_match('*'), { desc = 'Edit: add cursor on next match' })
vim.keymap.set('n', '<M-S-d>', add_cursor_on_match('#'), { desc = 'Edit: add cursor on previous match' })

-- Add cursors on every match of the word (zq* = place a cursor at each "*" match)
vim.keymap.set('n', '<leader>dd', function()
  vim.cmd.normal({ 'zq*', bang = true })
  vim.cmd.nohlsearch()
end, { desc = 'Edit: add cursors on all matches' })

-- Place cursors by hand: Q toggles a cursor under the primary; plain motions move only the primary
-- (native "follow" mode, q=, is off by default), so you can drop several cursors then edit together
vim.keymap.set('n', '<leader>da', 'Q', { desc = 'Edit: toggle cursor' })

-- Toggle native "follow" mode (q=): while on, motions (l, w, fx, ...) move every cursor, not just the primary
vim.keymap.set('n', '<leader>df', 'q=', { desc = 'Edit: toggle cursors follow motions' })

-- Rotate through cursors: drop a cursor where the primary is (so it is not lost), then jump to the next/previous
vim.keymap.set('n', '<leader>dl', ']C', { desc = 'Edit: next cursor' })
vim.keymap.set('n', '<leader>dh', '[C', { desc = 'Edit: previous cursor' })
