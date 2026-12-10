-- Navigation
vim.keymap.set("n", "J", "<C-d>zz")
vim.keymap.set("n", "K", "<C-u>zz")

vim.keymap.set("n", "<M-i>", "<C-i>", { desc = "Edit: jump inside" })
vim.keymap.set("n", "<M-o>", "<C-o>", { desc = "Edit: jump outside" })

vim.keymap.set('n', '<leader><leader>', '<C-^>', { desc = 'Edit: switch to last buffer' })

vim.keymap.set("n", "<leader>o", function()
  vim.ui.open(vim.fn.expand("<cfile>"))
end, { desc = "Edit: open link under cursor" })

vim.keymap.set('n', '<leader>e', ':Neotree filesystem reveal toggle<CR>', { desc = 'File: explorer' })
