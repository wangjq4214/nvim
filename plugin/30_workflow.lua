-- ---------------------------------------
-- | Wang Jinquan's Neovim configuration |
-- ---------------------------------------
--
-- This configuration is designed for Neovim 0.12 and later!
-- We will use new Neovim API for package management and configuration.
--
-- And this configuration is inspired by MiniMax.

local now, now_if_args, later, map = utils.now, utils.now_if_args, utils.later, utils.map

now(
  function()
    require("mini.basics").setup {
      options = { basic = false },
      mappings = {
        basic = true,
        windows = true,
        move_with_alt = false, -- handled by mini.move
      },
    }
  end
)

later(function() require("mini.bracketed").setup() end)

local new_scratch_buffer = function() vim.api.nvim_win_set_buf(0, vim.api.nvim_create_buf(true, true)) end
later(function()
  require("mini.bufremove").setup()

  map {
    n = {
      { "<Leader>ba", "<Cmd>b#<CR>", "Alternate" },
      { "<Leader>bd", "<Cmd>lua MiniBufremove.delete()<CR>", "Delete" },
      { "<Leader>bD", "<Cmd>lua MiniBufremove.delete(0, true)<CR>", "Delete!" },
      { "<Leader>bs", new_scratch_buffer, "Scratch" },
      { "<Leader>bw", "<Cmd>lua MiniBufremove.wipeout()<CR>", "Wipeout" },
      { "<Leader>bW", "<Cmd>lua MiniBufremove.wipeout(0, true)<CR>", "Wipeout!" },
    },
  }
end)

later(function()
  local miniclue = require "mini.clue"

  miniclue.setup {
    window = {
      delay = 500,
    },
    clues = {
      {
        { mode = "n", keys = "<Leader>b", desc = "+Buffer" },
        { mode = "n", keys = "<Leader>a", desc = "+Aerial" },
        { mode = "n", keys = "<Leader>d", desc = "+Diffview" },
        { mode = "n", keys = "<Leader>f", desc = "+Find" },
        { mode = "n", keys = "<Leader>g", desc = "+Git" },
        { mode = "n", keys = "<Leader>l", desc = "+Language" },
        { mode = "n", keys = "<Leader>m", desc = "+Map" },
        { mode = "n", keys = "<Leader>o", desc = "+Other" },
        { mode = "n", keys = "<Leader>s", desc = "+Session" },
        { mode = "n", keys = "<Leader>t", desc = "+Terminal" },
        { mode = "n", keys = "<Leader>v", desc = "+Visits" },
        { mode = "n", keys = "<Leader>p", desc = "+Package" },
        { mode = { "n", "x" }, keys = "<Leader>r", desc = "+Replace" },
        { mode = "n", keys = "<Leader>x", desc = "+Quickfix" },

        { mode = "x", keys = "<Leader>g", desc = "+Git" },
        { mode = "x", keys = "<Leader>l", desc = "+Language" },
      },
      miniclue.gen_clues.builtin_completion(),
      miniclue.gen_clues.g(),
      miniclue.gen_clues.marks(),
      miniclue.gen_clues.registers(),
      miniclue.gen_clues.square_brackets(),
      miniclue.gen_clues.windows { submode_resize = true },
      miniclue.gen_clues.z(),
    },
    -- Explicitly opt-in for set of common keys to trigger clue window
    triggers = {
      { mode = { "n", "x" }, keys = "<Leader>" }, -- Leader triggers
      { mode = "n", keys = "\\" }, -- mini.basics
      { mode = { "n", "x" }, keys = "[" }, -- mini.bracketed
      { mode = { "n", "x" }, keys = "]" },
      { mode = "i", keys = "<C-x>" }, -- Built-in completion
      { mode = { "n", "x" }, keys = "g" }, -- `g` key
      { mode = { "n", "x" }, keys = "'" }, -- Marks
      { mode = { "n", "x" }, keys = "`" },
      { mode = { "n", "x" }, keys = '"' }, -- Registers
      { mode = { "i", "c" }, keys = "<C-r>" },
      { mode = "n", keys = "<C-w>" }, -- Window commands
      { mode = { "n", "x" }, keys = "s" }, -- `s` key (mini.surround, etc.)
      { mode = { "n", "x" }, keys = "z" }, -- `z` key
    },
  }
end)

later(function() require("mini.extra").setup() end)

local git_log_cmd = [[Git log --pretty=format:\%h\ \%as\ │\ \%s --topo-order]]
local git_log_buf_cmd = git_log_cmd .. " --follow -- %"
later(function()
  require("mini.git").setup()
  require("mini.diff").setup {
    view = {
      style = "sign",
    },
  }

  map {
    n = {
      { "<Leader>ga", "<Cmd>Git diff --cached<CR>", "Added diff" },
      { "<Leader>gA", "<Cmd>Git diff --cached -- %<CR>", "Added diff buffer" },
      { "<Leader>gc", "<Cmd>Git commit<CR>", "Commit" },
      { "<Leader>gC", "<Cmd>Git commit --amend<CR>", "Commit amend" },
      { "<Leader>gd", "<Cmd>Git diff<CR>", "Diff" },
      { "<Leader>gD", "<Cmd>Git diff -- %<CR>", "Diff buffer" },
      { "<Leader>gl", "<Cmd>" .. git_log_cmd .. "<CR>", "Log" },
      { "<Leader>gL", "<Cmd>" .. git_log_buf_cmd .. "<CR>", "Log buffer" },
      { "<Leader>go", "<Cmd>lua MiniDiff.toggle_overlay()<CR>", "Toggle overlay" },
      { "<Leader>gs", "<Cmd>lua MiniGit.show_at_cursor()<CR>", "Show at cursor" },
    },
    x = {
      { "<Leader>gs", "<Cmd>lua MiniGit.show_at_cursor()<CR>", "Show at selection" },
    },
  }
end)

later(function()
  vim.pack.add {
    { src = "https://github.com/dlyongemallo/diffview.nvim" },
    -- Neogit hard dependency (diffview here is a soft one)
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/NeogitOrg/neogit",
  }

  require("diffview").setup()

  -- Set up Neogit after diffview so `integrations.diffview` can find it.
  -- Inside Neogit, diffs open in diffview (close with <Leader>dc or `q`).
  require("neogit").setup {
    integrations = { diffview = true, fzf_lua = true },
    graph_style = "unicode",
  }

  map {
    n = {
      { "<Leader>do", "<Cmd>DiffviewOpen<CR>", "Open working tree diff" },
      { "<Leader>ds", "<Cmd>DiffviewOpen --cached<CR>", "Open staged diff" },
      { "<Leader>df", "<Cmd>DiffviewOpen -- %<CR>", "Diff current file" },
      { "<Leader>dh", "<Cmd>DiffviewFileHistory<CR>", "Repository history" },
      { "<Leader>dH", "<Cmd>DiffviewFileHistory %<CR>", "Current file history" },
      { "<Leader>dc", "<Cmd>DiffviewClose<CR>", "Close diffview" },
      { "<Leader>gg", "<Cmd>Neogit<CR>", "Neogit" },
      { "<Leader>gG", "<Cmd>Neogit cwd=%:p:h<CR>", "Neogit (file dir repo)" },
      { "<Leader>gb", "<Cmd>Neogit branch<CR>", "Neogit branch" },
      { "<Leader>gP", "<Cmd>Neogit pull<CR>", "Neogit pull" },
      { "<Leader>gp", "<Cmd>Neogit push<CR>", "Neogit push" },
    },
  }
end)

later(function() require("mini.jump").setup() end)
later(function() require("mini.jump2d").setup() end)

now_if_args(function()
  require("mini.misc").setup()

  -- Change current working directory based on the current file path. It
  -- searches up the file tree until the first root marker ('.git' or 'Makefile')
  -- and sets their parent directory as a current directory.
  -- This is helpful when simultaneously dealing with files from several projects.
  MiniMisc.setup_auto_root()

  -- Restore latest cursor position on file open
  MiniMisc.setup_restore_cursor()

  -- Synchronize terminal emulator background with Neovim's background to remove
  -- possibly different color padding around Neovim instance
  -- MiniMisc.setup_termbg_sync()

  map {
    n = {
      { "<Leader>or", "<Cmd>lua MiniMisc.resize_window()<CR>", "Resize to default width" },
      { "<Leader>oz", "<Cmd>lua MiniMisc.zoom()<CR>", "Zoom toggle" },
    },
  }
end)

now(function()
  vim.pack.add { "https://github.com/stevearc/oil.nvim" }

  -- Oil replaces netrw, so `nvim <dir>` opens it automatically.
  require("oil").setup {
    default_file_explorer = true,
    columns = { "icon" }, -- icons are provided by mini.icons (mocked devicons)
    view_options = { show_hidden = true },
  }

  map {
    n = {
      { "<Leader>e", "<Cmd>Oil<CR>", "Explorer (parent dir of file)" },
      { "<Leader>E", "<Cmd>Oil .<CR>", "Explorer (cwd)" },
    },
  }
end)

later(function()
  vim.pack.add { "https://github.com/ibhagwan/fzf-lua" }

  local fzf = require "fzf-lua"
  fzf.setup {
    winopts = { height = 0.618, width = 0.618 },
  }
  -- Use fzf-lua for vim.ui.select (code actions, session picker, etc.)
  fzf.register_ui_select()

  local function f(name, opts) return function() fzf[name](opts) end end

  map {
    n = {
      { "<Leader>f/", f "search_history", "History ('/')" },
      { "<Leader>f:", f "command_history", "History (':')" },
      { "<Leader>fa", f "git_status", "Git status (changed files)" },
      { "<Leader>fb", f "buffers", "Buffers" },
      { "<Leader>fc", f "git_commits", "Commits (all)" },
      { "<Leader>fC", f "git_bcommits", "Commits (buf)" },
      { "<Leader>fd", f "diagnostics_workspace", "Diagnostic workspace" },
      { "<Leader>fD", f "diagnostics_document", "Diagnostic buffer" },
      { "<Leader>ff", f "files", "Files" },
      { "<Leader>fg", f "live_grep", "Grep live" },
      { "<Leader>fG", f "grep_cword", "Grep current word" },
      { "<Leader>fh", f "helptags", "Help tags" },
      { "<Leader>fH", f "highlights", "Highlight groups" },
      { "<Leader>fl", f "lines", "Lines (all)" },
      { "<Leader>fL", f "blines", "Lines (buf)" },
      { "<Leader>fr", f "resume", "Resume" },
      { "<Leader>fR", f "lsp_references", "References (LSP)" },
      { "<Leader>fs", f "lsp_live_workspace_symbols", "Symbols workspace (live)" },
    },
  }
end)

local session_new = 'vim.ui.input({ prompt = "Session name: " }, MiniSessions.write)'
now(function()
  require("mini.sessions").setup {
    autowrite = true,
  }

  map {
    n = {
      { "<Leader>sd", '<Cmd>lua MiniSessions.select("delete")<CR>', "Delete" },
      { "<Leader>sn", "<Cmd>lua " .. session_new .. "<CR>", "New" },
      { "<Leader>sr", '<Cmd>lua MiniSessions.select("read")<CR>', "Read" },
      { "<Leader>sR", "<Cmd>lua MiniSessions.restart()<CR>", "Restart" },
      { "<Leader>sw", "<Cmd>lua MiniSessions.write()<CR>", "Write current" },
    },
  }
end)

local make_pick_core = function(cwd, desc)
  return function()
    local fzf = require "fzf-lua"
    local sort_latest = MiniVisits.gen_sort.default { recency_weight = 1 }
    local paths = MiniVisits.list_paths(cwd, { filter = "core", sort = sort_latest })
    fzf.fzf_exec(paths, {
      prompt = desc .. "> ",
      previewer = "builtin",
      actions = fzf.defaults.actions.files,
    })
  end
end

later(function()
  require("mini.visits").setup()

  map {
    n = {
      { "<Leader>vc", make_pick_core("", "Core visits (all)"), "Core visits (all)" },
      { "<Leader>vC", make_pick_core(nil, "Core visits (cwd)"), "Core visits (cwd)" },
      { "<Leader>vv", '<Cmd>lua MiniVisits.add_label("core")<CR>', 'Add "core" label' },
      { "<Leader>vV", '<Cmd>lua MiniVisits.remove_label("core")<CR>', 'Remove "core" label' },
      { "<Leader>vl", "<Cmd>lua MiniVisits.add_label()<CR>", "Add label" },
      { "<Leader>vL", "<Cmd>lua MiniVisits.remove_label()<CR>", "Remove label" },
    },
  }
end)
