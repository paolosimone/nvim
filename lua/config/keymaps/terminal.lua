-- Terminal
vim.keymap.set('n', '<leader>;', ':botright split | terminal<CR>', { desc = 'Terminal: open at bottom' })
vim.keymap.set('n', '<leader>:', ':tab terminal<CR>', { desc = 'Terminal: open in new tab' })
vim.keymap.set('t', '<Esc>', [[<C-\><C-n>]], { desc = 'Terminal: exit mode' })
vim.api.nvim_create_autocmd("TermOpen", { pattern = "*", command = "startinsert" })
