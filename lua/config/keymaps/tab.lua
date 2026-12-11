-- Tabs
vim.keymap.set('n', '<M-]>', '<cmd>tabnext<CR>', { desc = 'Tab: next' })
vim.keymap.set('n', '<M-[>', '<cmd>tabprevious<CR>', { desc = 'Tab: previous' })
vim.keymap.set('n', '<M-t>', '<cmd>tabnew<CR>', { desc = 'Tab: new' })
vim.keymap.set('n', '<M-w>', '<Nop>', { remap = false }) -- clear default window navigation bindings
vim.keymap.set('n', '<M-w>', '<cmd>tabclose<CR>', { desc = 'Tab: close' })
vim.keymap.set('n', '<M-S-w>', '<cmd>tabonly<CR>', { desc = 'Tab: close others' })
vim.keymap.set('n', '<leader>t>', '<cmd>tabmove +1<CR>', { desc = 'Tab: move right' })
vim.keymap.set('n', '<leader>t<', '<cmd>tabmove -1<CR>', { desc = 'Tab: move left' })
for i = 1, 9 do
  -- <M-1..9> jump straight to the n-th tab
  vim.keymap.set('n', '<M-' .. i .. '>', i .. 'gt', { desc = 'Tab: go to ' .. i })
end
