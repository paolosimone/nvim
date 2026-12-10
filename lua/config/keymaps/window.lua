-- Windows
vim.keymap.set('n', '<M-h>', '<C-w>h', { silent = true })
vim.keymap.set('n', '<M-j>', '<C-w>j', { silent = true })
vim.keymap.set('n', '<M-k>', '<C-w>k', { silent = true })
vim.keymap.set('n', '<M-l>', '<C-w>l', { silent = true })

vim.keymap.set('n', '<M-s>', ':write<CR>')
vim.keymap.set('n', '<C-S-s>', ':wa<CR>')
vim.keymap.set('n', '<M-w>', '<Nop>', { remap = false }) -- clear default window navigation bindings
vim.keymap.set('n', '<M-w>', ':quit<CR>')
vim.keymap.set('n', '<M-S-w>', ':only<CR>')

vim.keymap.set('n', '<leader>S', ':split<CR>')
vim.keymap.set('n', '<leader>s', ':vsplit<CR>')

vim.keymap.set('n', '<M-S-k>', ':resize +2<CR>')
vim.keymap.set('n', '<M-S-j>', ':resize -2<CR>')
vim.keymap.set('n', '<M-S-h>', ':vertical resize -2<CR>')
vim.keymap.set('n', '<M-S-l>', ':vertical resize +2<CR>')

vim.keymap.set('n', '<leader>w', function()
  -- the picker ignores neo-tree and terminals by default (right for choosing where to open a file);
  -- here we want to focus any window, so override the ignored filetypes/buftypes for this call only
  local picked_window_id = require('window-picker').pick_window({
    filter_rules = { bo = { filetype = { 'notify', 'snacks_notif' }, buftype = {} } },
  })
  if picked_window_id then
    vim.api.nvim_set_current_win(picked_window_id)
  end
end, { desc = "Window: pick and focus" })
