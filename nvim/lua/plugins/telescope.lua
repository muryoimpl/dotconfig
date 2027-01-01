local telescope = require("telescope")
local builtin = require('telescope.builtin')
local themes = require("telescope.themes")
local actions = require("telescope.actions")
local fb_actions = require "telescope".extensions.file_browser.actions

-- directory を絞り込む
-- https://github.com/nvim-telescope/telescope.nvim/issues/2201#issuecomment-2090398559
local select_dir_for_grep = function(grep, grep_opts)
  local action_state = require("telescope.actions.state")
  local fb = require("telescope").extensions.file_browser
  local current_line = action_state.get_current_line()

  fb.file_browser({
    files = false,
    depth = false,
    attach_mappings = function(prompt_bufnr)
      actions.select_default:replace(function()
        local entry_path = action_state.get_selected_entry().Path
        local dir = entry_path:is_dir() and entry_path or entry_path:parent()
        local relative = dir:make_relative(vim.fn.getcwd())
        local absolute = dir:absolute()

        grep(vim.tbl_extend("force", {
          results_title = relative .. "/",
          cwd = absolute,
          default_text = current_line,
        }, grep_opts or {}))
      end)

      return true
    end,
  })
end

local select_dir_for_live_grep = function()
  select_dir_for_grep(builtin.live_grep)
end

local select_dir_for_grep_string = function(prompt_bufnr)
  local picker = require("telescope.actions.state").get_current_picker(prompt_bufnr)
  -- grep_string の検索語は picker の title にしか残らない
  local word = picker.prompt_title:match("^Find Word %((.*)%)$")
  if not word then
    vim.notify("grep_string の検索語を取得できませんでした", vim.log.levels.WARN)
    return
  end

  select_dir_for_grep(builtin.grep_string, { search = word })
end

local done_pattern = "%-done[^/]*$"

local toggle_done = function(prompt_bufnr)
  local picker = require("telescope.actions.state").get_current_picker(prompt_bufnr)
  local current = picker.file_ignore_patterns or {}
  local patterns = vim.tbl_filter(function(p) return p ~= done_pattern end, current)
  if #patterns == #current then
    table.insert(patterns, done_pattern)
  end
  picker.file_ignore_patterns = patterns
  picker:refresh(picker.finder, { reset_prompt = true, multi = picker._multi })
end

telescope.setup({
  defaults = {
    initial_mode = "normal",
    vimgrep_arguments = {
      "ag",
      "--vimgrep",
      "--nocolor",
      "--noheading",
      "--filename",
      "--numbers",
      "--column",
      "--smart-case",
      "--hidden"
    },
    layout_strategy = "cursor",
    mappings = {
      i = {
        ["<C-j>"] = actions.move_selection_next,
        ["<C-k>"] = actions.move_selection_previous,
        ["<C-c>"] = actions.close,
        ["<C-h>"] = "which_key",
        ["<C-r>"] = actions.to_fuzzy_refine,
      },
      n = {
        ["<C-j>"] = actions.move_selection_next,
        ["<C-k>"] = actions.move_selection_previous,
        ["<C-c>"] = actions.close,
        ["q"] = actions.send_to_qflist + actions.open_qflist,
      },
    },
    file_ignore_patterns = { "^node_modules/", "^.git/", "^vendor/bundle" },
    preview = {
      treesitter = true,
    },
  },
  pickers = {
    find_files                = { theme = "ivy", prompt_prefix="🔍 ",  },
    fd                        = { theme = "ivy", prompt_prefix="🔍 ",  },
    live_grep                 = {
      theme = "ivy", prompt_prefix="🔍 ",
      mappings = {
        i = {
          ["<C-f>"] = select_dir_for_live_grep, -- directory絞り込み
        },
        n = {
          ["<C-f>"] = select_dir_for_live_grep, -- directory絞り込み
        },
      },
    },
    grep_string               = {
      theme = "ivy", prompt_prefix="🔍 ",
      mappings = {
        i = {
          ["<C-f>"] = select_dir_for_grep_string, -- directory絞り込み
        },
        n = {
          ["<C-f>"] = select_dir_for_grep_string, -- directory絞り込み
        },
      },
    },
    treesitter                = { theme = "ivy", prompt_prefix="🔍 ",  },
    help_tags                 = { theme = "ivy", prompt_prefix="🔍 ",  },
    lsp_references            = { theme = "ivy", prompt_prefix="🔍 ",  },
    lsp_definitions           = { theme = "ivy", prompt_prefix="🔍 ",  },
    git_stash                 = { theme = "ivy", prompt_prefix="🔍 ",  },
    git_branches              = { theme = "ivy", prompt_prefix="🔍 ",  },
    git_status                = { theme = "ivy", prompt_prefix="🔍 ",  },
    git_files                 = { theme = "ivy", prompt_prefix="🔍 ",  },
    git_commits               = { theme = "ivy", prompt_prefix="🔍 ",  },
    current_buffer_fuzzy_find = { theme = "ivy", prompt_prefix="🔍 ",  },
    command_history           = { theme = "ivy", prompt_prefix="🔍 ",  },
    quickfix                  = { theme = "ivy", prompt_prefix="🔍 ",  },
    loclist                   = { theme = "ivy", prompt_prefix="🔍 ",  },
    autocommands              = { theme = "ivy", prompt_prefix="🔍 ",  },
    buffers                   = {
      theme = "ivy",
      prompt_prefix="🔍 ",
      mappings = {
        i = {
          ["<C-d>"] = actions.delete_buffer,
        },
        n = {
          ["<C-d>"] = actions.delete_buffer,
        },
      },
    },
    man_pages                 = { theme = "ivy", prompt_prefix="🔍 ",  },
  },
  extensions = {
    file_browser = {
      theme = "ivy",
      hidden = true,
      no_ignore = true,
      follow_symlinks = true,
      hijack_netrw = false,
      prompt_prefix="🔍 ",
      mappings = {
        ["i"] = {
          ["<A-c>"] = fb_actions.create,
          ["<S-CR>"] = fb_actions.create_from_prompt,
          ["<A-r>"] = fb_actions.rename,
          ["<A-m>"] = fb_actions.move,
          ["<A-y>"] = fb_actions.copy,
          ["<A-d>"] = fb_actions.remove,
          ["<C-o>"] = fb_actions.open,
          ["<C-g>"] = fb_actions.goto_parent_dir,
          ["<C-e>"] = fb_actions.goto_home_dir,
          ["<C-w>"] = fb_actions.goto_cwd,
          ["<C-t>"] = fb_actions.change_cwd,
          ["<C-f>"] = fb_actions.toggle_browser,
          ["<C-h>"] = fb_actions.toggle_hidden,
          ["<C-s>"] = fb_actions.toggle_all,
          ["<bs>"] = fb_actions.backspace,
          ["<A-x>"] = toggle_done,
        },
        ["n"] = {
          ["c"] = fb_actions.create,
          ["r"] = fb_actions.rename,
          ["m"] = fb_actions.move,
          ["y"] = fb_actions.copy,
          ["d"] = fb_actions.remove,
          ["o"] = fb_actions.open,
          -- ["g"] = fb_actions.goto_parent_dir,
          ["e"] = fb_actions.goto_home_dir,
          ["~"] = fb_actions.goto_home_dir,
          ["w"] = fb_actions.goto_cwd,
          ["$"] = fb_actions.goto_cwd,
          ["t"] = fb_actions.change_cwd,
          ["f"] = fb_actions.toggle_browser,
          ["h"] = fb_actions.toggle_hidden,
          ["s"] = fb_actions.toggle_all,
          ["-"] = fb_actions.goto_parent_dir,
          ["x"] = toggle_done,
        },
      },
    },
    git_utils = {
      cd_command = "cd",
      prompt_prefix="🔍 ",
      theme = "ivy",
      theme_opts = {},
    },
  },
})

local kopts = { noremap = true, silent = true }
vim.keymap.set('n', '<space>ff', function() builtin.find_files({ hidden = true }) end, kopts)
vim.keymap.set('n', '<space>bf', function() builtin.buffers()                   end, kopts)
vim.keymap.set('n', '<space>gp', function() builtin.live_grep()                 end, kopts)
vim.keymap.set('n', '<space>gw', function() builtin.grep_string()               end, kopts)
vim.keymap.set('n', '<space>lr', function() builtin.lsp_references()            end, kopts)
vim.keymap.set('n', '<space>ld', function() builtin.lsp_definitions()           end, kopts)
vim.keymap.set('n', '<space>lt', function() builtin.lsp_type_definitions()      end, kopts)
vim.keymap.set('n', '<space>gs', function() builtin.git_stash()                 end, kopts)
vim.keymap.set('n', '<space>gbr', function() builtin.git_branches()             end, kopts)
vim.keymap.set('n', '<space>gf', function() builtin.git_files()                 end, kopts)
vim.keymap.set('n', '<space>gc', function() builtin.git_commits()               end, kopts)
vim.keymap.set('n', '<space>gt', function() builtin.git_status()                end, kopts)
vim.keymap.set('n', '<space>bl', function() builtin.current_buffer_fuzzy_find() end, kopts)
vim.keymap.set('n', '<space>hi', function() builtin.command_history()           end, kopts)
vim.keymap.set('n', '<space>qf', function() builtin.quickfix()                  end, kopts)
vim.keymap.set('n', '<space>lc', function() builtin.loclist()                   end, kopts)
vim.keymap.set('n', '<space>au', function() builtin.autocommands()              end, kopts)
vim.keymap.set('n', '<space>hp', function() builtin.help_tags()                 end, kopts)
vim.keymap.set('n', '<space>tr', function() builtin.treesitter()                end, kopts)
vim.keymap.set('n', '<space>ma', function() builtin.man_pages()                 end, kopts)

-- https://github.com/nvim-telescope/telescope.nvim/issues/1923
function vim.getVisualSelection()
  vim.cmd('noau normal! "vy"')
  local text = vim.fn.getreg('v')
  vim.fn.setreg('v', {})

  text = string.gsub(text, "\n", "")
  if #text > 0 then
    return text
  else
    return ''
  end
end

vim.keymap.set('v', '<space>gp', function()
  local text = vim.getVisualSelection()
  builtin.live_grep(themes.get_ivy({ default_text = text}))
end, kopts)

telescope.load_extension("file_browser")
vim.api.nvim_set_keymap('n', '<space>fb', ":Telescope file_browser<CR>", kopts)
vim.api.nvim_set_keymap('n', '-', ":Telescope file_browser path=%:p:h<CR>", kopts)

telescope.load_extension("ui-select")

telescope.load_extension("git_utils")
