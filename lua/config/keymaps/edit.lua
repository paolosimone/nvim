-- Editing
vim.keymap.set({'n', 'v'}, '_', 'J', { desc = 'Edit: join lines' })

vim.keymap.set('n', '<M-/>', 'gcc', { remap = true, desc = 'Edit: toggle comment line' })
vim.keymap.set('v', '<M-/>', 'gc', { remap = true, desc = 'Edit: toggle comment selection' })

-- Visual block selection on <M-v> (in visual mode it switches to/from blockwise)
vim.keymap.set({ 'n', 'x' }, '<M-v>', '<C-v>', { desc = 'Edit: visual block selection' })
vim.keymap.set({ 'n', 'x' }, '<C-v>', '<Nop>') -- free the default binding (<M-v> is non-recursive, so unaffected)

vim.keymap.set("x", "p", "P") -- Yank in visual selection without replacing the registry

-- Copy "relative/path:line" (or "path:start-end" for a visual selection) to the clipboard
vim.keymap.set({ 'n', 'x' }, '<leader>y', function()
  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':.')
  local first, last = vim.fn.line('.'), vim.fn.line('.')
  if vim.fn.mode():match('^[vV\22]') then
    first, last = vim.fn.line('v'), vim.fn.line('.')
    if first > last then first, last = last, first end
  end
  local ref = path .. ':' .. first .. (last ~= first and ('-' .. last) or '')
  vim.fn.setreg('+', ref)
  vim.fn.setreg('"', ref)
  if vim.fn.mode() ~= 'n' then
    -- 'x' executes the Esc immediately, so the notification isn't wiped by the mode change
    vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
  end
  vim.notify('Copied ' .. ref)
end, { desc = 'File: copy relative path and line(s)' })

-- Yank the whole buffer into the system clipboard (and default register), cursor stays put
vim.keymap.set('n', '<leader>Y', function()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local text = table.concat(lines, '\n') .. '\n'
  vim.fn.setreg('+', text, 'V')
  vim.fn.setreg('"', text, 'V')
  vim.notify('Yanked ' .. #lines .. ' lines')
end, { desc = 'Edit: yank whole buffer' })
