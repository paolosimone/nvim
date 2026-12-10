return {
  "nvim-telescope/telescope.nvim",
  branch = "0.1.x", -- stable release branch
  dependencies = {
    "nvim-lua/plenary.nvim", -- required utility library
    {
      -- Native C implementation of the fzf sorter: much faster fuzzy matching.
      -- Needs `make` to compile; `cond` skips it if make is unavailable.
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "make",
      cond = function()
        return vim.fn.executable("make") == 1
      end,
    },
    -- Makes vim.ui.select (e.g. LSP code actions) use a Telescope dropdown.
    "nvim-telescope/telescope-ui-select.nvim",
    "nvim-tree/nvim-web-devicons", -- file icons in results
  },

  -- Lazy-load on first use of any of these keys (`desc` shows up in which-key / :map).
  -- Live grep and file search rely on ripgrep (`rg`) being installed.
  keys = {
    -- Files
    { "<leader>ff", function() require("telescope.builtin").find_files() end, desc = "Find: files" },
    { "<leader>fa", function() require("telescope.builtin").find_files({ hidden = true, no_ignore = true }) end, desc = "Find: all files (hidden + ignored)" },
    { "<leader>fb", function() require("telescope.builtin").buffers() end, desc = "Find: open buffers" },
    { "<leader>fr", function() require("telescope.builtin").oldfiles() end, desc = "Find: recent files" },
    { "<leader>fu", function() require("telescope.builtin").resume() end, desc = "Find: resume last picker" },

    -- Words
    { "<leader>fg", function() require("telescope.builtin").live_grep() end, desc = "Find: grep in project" },
    { "<leader>fw", function() require("telescope.builtin").grep_string() end, desc = "Find: grep word under cursor" },
    {
      "<leader>fw",
      function()
        -- Grab the whole visual selection (still active here) and search it literally,
        -- instead of grep_string's own selection handling, which only matched part of it.
        local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
        require("telescope.builtin").grep_string({ search = table.concat(lines, "\n") })
      end,
      mode = "v",
      desc = "Find: grep visual selection",
    },
    { "<leader>/", function() require("telescope.builtin").current_buffer_fuzzy_find() end, desc = "Find: fuzzy in current buffer" },

    -- Others
    { "<leader>fk", function() require("telescope.builtin").keymaps() end, desc = "Find: keymaps" },
    { "<leader>fc", function() require("telescope.builtin").commands() end, desc = "Find: commands" },
    { "<leader>fd", function() require("telescope.builtin").diagnostics() end, desc = "Find: diagnostics" },
    { "<leader>fm", function() require("telescope.builtin").marks() end, desc = "Find: marks" },
    { "<leader>fs", function() require("telescope.builtin").lsp_document_symbols() end, desc = "Find: document symbols (LSP)" },
    { "<leader>fS", function() require("telescope.builtin").lsp_dynamic_workspace_symbols() end, desc = "Find: workspace symbols (LSP)" },

    -- Tab marks files; <CR> diffs the two marked ones (or the one marked vs. the current buffer).
    {
      "<leader>fx",
      function()
        local actions = require("telescope.actions")
        local state = require("telescope.actions.state")
        require("telescope.builtin").find_files({
          prompt_title = "Diff: Tab to mark 2 files (or 1 vs current), Enter to compare",
          attach_mappings = function(prompt_bufnr)
            actions.select_default:replace(function()
              local picker = state.get_current_picker(prompt_bufnr)
              local files = {}
              for _, entry in ipairs(picker:get_multi_selection()) do
                table.insert(files, entry.path or entry[1])
              end
              if #files == 0 then
                local entry = state.get_selected_entry()
                files = { entry and (entry.path or entry[1]) }
              end
              actions.close(prompt_bufnr)
              if #files == 1 then
                vim.cmd("vert diffsplit " .. vim.fn.fnameescape(files[1]))
              elseif #files == 2 then
                vim.cmd("tabedit " .. vim.fn.fnameescape(files[1]))
                vim.cmd("vert diffsplit " .. vim.fn.fnameescape(files[2]))
              else
                vim.notify("Select at most 2 files", vim.log.levels.WARN)
              end
            end)
            return true
          end,
        })
      end,
      desc = "Find: diff two files",
    },
  },

  -- Using `config` (not `opts`) because we must call load_extension after setup.
  config = function()
    local telescope = require("telescope")
    local actions = require("telescope.actions")

    -- Send all results to the quickfix list, then show it in its own tab
    -- (`:tab copen` opens a new tab holding the quickfix window).
    local function qflist_in_tab(prompt_bufnr)
      actions.send_to_qflist(prompt_bufnr)
      vim.cmd("tab copen")
    end

    telescope.setup({
      defaults = {
        prompt_prefix = "  ", -- icon shown before the search input
        selection_caret = "> ", -- marker for the highlighted result
        entry_prefix = "  ", -- padding for non-selected rows; must be the same width as selection_caret or rows shift
        path_display = { "truncate" }, -- shorten long paths with "..." instead of overflowing
        sorting_strategy = "ascending", -- best match at the top, next to the prompt
        layout_config = {
          prompt_position = "top", -- prompt at the top (pairs with ascending sorting)
          horizontal = { preview_width = 0.55 },
        },
        file_ignore_patterns = {
          "^.git/",
          "node_modules/",
          "%.lock$",
          ".venv/",
        }, -- never list these (Lua patterns)

        -- ripgrep arguments used by live_grep / grep_string
        vimgrep_arguments = {
          "rg",
          "--color=never",
          "--no-heading",
          "--with-filename",
          "--line-number",
          "--column",
          "--smart-case", -- case-insensitive unless the query has capitals
          "--hidden", -- search dotfiles too...
          "--glob=!.git/", -- ...but skip the .git directory
        },

        -- Keymaps active inside the Telescope prompt
        mappings = {
          -- Send all results to the quickfix list and open it in a new tab (Alt-q instead of the default Ctrl-q)
          i = {
            ["<C-q>"] = false,
            ["<M-q>"] = qflist_in_tab,
          },
          n = {
            ["<C-q>"] = false,
            ["<M-q>"] = qflist_in_tab,
            ["q"] = actions.close, -- quit quickly
            ["t"] = actions.select_tab, -- open selection in a new tab
            ["s"] = actions.select_vertical,
            ["S"] = actions.select_horizontal,
          },
        },
      },

      pickers = {
        find_files = {
          hidden = true, -- include dotfiles in file search
        },

        buffers = {
          sort_mru = true, -- most recently used first
          ignore_current_buffer = true, -- don't list the buffer you're already in
          mappings = {
            -- close a buffer from the list (Tab for selection)
            i = { ["<C-d>"] = actions.delete_buffer },
            n = { ["d"] = actions.delete_buffer },
          },
        },
      },

      extensions = {
        ["ui-select"] = require("telescope.themes").get_dropdown(), -- compact dropdown look
      },
    })

    -- Extensions must be loaded explicitly; pcall avoids errors if fzf-native isn't built.
    pcall(telescope.load_extension, "fzf")
    pcall(telescope.load_extension, "ui-select")
  end,
}
