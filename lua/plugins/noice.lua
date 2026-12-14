-- Noice history picker that merges the lines of a multi-line message (e.g. the output
-- of `:Git push`) into a single entry. Noice stores one history entry per line, so we
-- group consecutive messages with the same event/kind created within the same second.
-- Relies on noice internals (noice.message.manager), which may change on updates.
local function noice_history()
  local messages = require("noice.message.manager").get(
    require("noice.config").options.commands.history.filter,
    { history = true, sort = true }
  )
  local groups = {}
  for _, m in ipairs(messages) do
    local last = groups[#groups]
    if last and last.event == m.event and last.kind == m.kind and m.ctime - last.ctime <= 1 then
      table.insert(last.lines, vim.trim(m:content()))
      last.ctime = m.ctime
    else
      table.insert(groups, { event = m.event, kind = m.kind, ctime = m.ctime, first = m.ctime, lines = { vim.trim(m:content()) } })
    end
  end
  -- Most recent first
  groups = vim.fn.reverse(groups)

  require("telescope.pickers").new({}, {
    prompt_title = "Notifications history",
    finder = require("telescope.finders").new_table({
      results = groups,
      entry_maker = function(g)
        local text = table.concat(g.lines, "\n")
        local extra = #g.lines > 1 and (" (+" .. (#g.lines - 1) .. " lines)") or ""
        return {
          value = g,
          text = text,
          ordinal = text:gsub("\n", " "),
          display = os.date("%Y-%m-%d %H:%M:%S ", g.first) .. g.lines[1]:gsub("\n.*", "") .. extra,
        }
      end,
    }),
    sorter = require("telescope.config").values.generic_sorter({}),
    previewer = require("telescope.previewers").new_buffer_previewer({
      title = "Message",
      define_preview = function(self, entry)
        vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, vim.split(entry.text, "\n"))
        vim.wo[self.state.winid].wrap = true
      end,
    }),
    attach_mappings = function(prompt_bufnr)
      -- <CR> copies the whole message to the clipboard
      require("telescope.actions").select_default:replace(function()
        local entry = require("telescope.actions.state").get_selected_entry()
        require("telescope.actions").close(prompt_bufnr)
        if entry then
          vim.fn.setreg("+", entry.text)
        end
      end)
      return true
    end,
  }):find()
end

return {
  "folke/noice.nvim",
  -- Load at startup so it can take over the cmdline, messages and popupmenu
  event = "VeryLazy",
  dependencies = {
    "MunifTanjim/nui.nvim", -- UI components
    "nvim-telescope/telescope.nvim", -- used by the history picker
  },
  keys = {
    { "<leader>fn", noice_history, desc = "Find: notifications history" },
  },
  config = function(_, opts)
    require("noice").setup(opts)
    -- Noice drops a message identical to the previous one until the screen message
    -- area is cleared, so repeating an action (e.g. <leader>gn with "No hunks") showed
    -- nothing the second time. Resetting that memory on every keypress fixes it, while
    -- duplicates within a single action are still skipped. Uses noice internals.
    vim.on_key(function()
      require("noice.ui.state").clear("msg_show")
    end)
  end,
  opts = {
    lsp = {
      -- Render LSP markdown (hover, signature help) with treesitter via noice
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
      },
    },
    views = {
      mini = { timeout = 4000 }, -- keep mini messages visible longer (default 2000 ms)
    },
    commands = {
      history = {
        -- Same as noice's default history filter, plus `echo` messages (e.g. fugitive
        -- command output), so they show up in :Noice and the Telescope picker (<leader>fn)
        filter = {
          any = {
            { event = "notify" },
            { error = true },
            { warning = true },
            { event = "msg_show", kind = { "", "echo" } },
            { event = "lsp", kind = "message" },
          },
        },
      },
    },
    presets = {
      bottom_search = true, -- classic bottom cmdline for search
      command_palette = true, -- cmdline and popupmenu grouped at the top
      long_message_to_split = true, -- long messages go to a split
      lsp_doc_border = true, -- border around hover/signature docs
    },
  },
}
