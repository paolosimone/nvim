-- "Sticky" repeat for leader navigation, like "." but for motions: after <leader>gn (next hunk),
-- n / N repeat next / previous. A real search (/ ? * #) hands n / N back to the native search repeat.
local M = {}

local active -- { next = fn, prev = fn } of the last leader navigation, nil when n / N are plain search

-- Map a next/previous pair: running either one makes n / N repeat that pair.
-- `next` / `prev`: { key, action, desc } where action is a function or a key string
-- `opts`: extra keymap opts (e.g. { buffer = bufnr }); normal mode only
function M.pair(next, prev, opts)
  local function to_fn(a)
    return type(a) == "function" and a or function() vim.cmd.normal({ a }) end
  end
  local pair = { next = to_fn(next[2]), prev = to_fn(prev[2]) }
  for _, def in ipairs({ { next, pair.next }, { prev, pair.prev } }) do
    local spec, fn = def[1], def[2]
    vim.keymap.set("n", spec[1], function()
      active = pair
      fn()
    end, vim.tbl_extend("force", { desc = spec[3] }, opts or {}))
  end
end

-- n / N: repeat the last leader navigation if any, otherwise do the native search repeat
for key, field in pairs({ n = "next", N = "prev" }) do
  vim.keymap.set("n", key, function()
    if active then
      for _ = 1, vim.v.count1 do active[field]() end
    else
      vim.cmd.normal({ vim.v.count1 .. key, bang = true })
    end
  end, { desc = "Search: repeat last navigation / search " .. field })
end

-- Starting a search clears the sticky navigation so n / N go back to searching
vim.api.nvim_create_autocmd("CmdlineLeave", {
  pattern = { "/", "\\?" },
  callback = function() active = nil end,
})
for _, key in ipairs({ "*", "#" }) do
  vim.keymap.set("n", key, function()
    active = nil
    return key
  end, { expr = true, desc = "Search: word under cursor" })
end

return M
