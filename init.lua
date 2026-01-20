vim.g.mapleader = ","
vim.g.maplocalleader = ","

local map = vim.keymap.set
local proxy = 'https://gh-proxy.org/https://github.com/'

vim.pack.add({
  { src = proxy .. 'Mofiqul/dracula.nvim' },
  { src = proxy .. "neovim/nvim-lspconfig" },
  { src = proxy .. "nvim-treesitter/nvim-treesitter" },
  { src = proxy .. "rachartier/tiny-inline-diagnostic.nvim" },
  { src = proxy .. "saghen/blink.cmp" },
  { src = proxy .. "stevearc/conform.nvim" },
  { src = proxy .. "gbprod/yanky.nvim" },
  { src = proxy .. "nvim-treesitter/nvim-treesitter" },
  { src = proxy .. "nvim-lua/plenary.nvim" },
  { src = proxy .. "nvim-telescope/telescope.nvim" },
  { src = proxy .. "akinsho/bufferline.nvim" },

  { src = proxy .. "nvim-lua/plenary.nvim" },
  { src = proxy .. "MunifTanjim/nui.nvim" },
  { src = proxy .. "nvim-tree/nvim-web-devicons" },
  { src = proxy .. "nvim-neo-tree/neo-tree.nvim" },
})

require("dracula").setup({})

vim.cmd.colorscheme('dracula')

vim.lsp.enable({ "lua_ls", "pyright" })

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'python', 'lua', 'proto', 'c', 'cpp' },
  callback = function() vim.treesitter.start() end,
})

-- diagnotic
require("tiny-inline-diagnostic").setup({})
vim.diagnostic.config({ virtual_text = false })

-- completion
require("blink.cmp").setup({
  keymap = { preset = "enter" },
  appearance = {
    nerd_font_variant = "mono",
  },
  completion = { documentation = { auto_show = false } },
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
  fuzzy = { implementation = "prefer_rust_with_warning" },
})

-- formater
require("conform").setup({
  format_on_save = {
    lsp_fallback = true,
    timeout_ms = 500,
  },
  --formatters_by_ft = build_formatter_map(language_packages.FORMATTERS),
})

map(
  "n",
  "<leader>cf",
  function()
    require("conform").format({
      async = true,
      lsp_fallback = true,
      timeout_ms = 500,
    })
  end,
  { desc = "Format file" }
)

-- yanky
local function paste_from_unnamed()
  local lines = vim.split(vim.fn.getreg(""), "\n", { plain = true })
  if #lines == 0 then
    lines = { "" }
  end
  local rtype = vim.fn.getregtype(""):sub(1, 1)
  return { lines, rtype }
end

-- always use OSC52
vim.g.clipboard = {
  name = "OSC 52",
  copy = {
    ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
    ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
  },
  paste = {
    ["+"] = paste_from_unnamed,
    ["*"] = paste_from_unnamed,
  },
}

vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    local ev = vim.v.event
    if ev.operator == "y" and ev.regname == "" then
      vim.fn.setreg("+", ev.regcontents, ev.regtype)
    end
  end,
})

-- yanky settings
require("yanky").setup({
  system_clipboard = {
    sync_with_ring = false,
  },
})

require("nvim-treesitter").setup({
  ensure_installed = { "c", "lua", "vim", "vimdoc", "query", "python", "javascript" },
  auto_install = false,
  highlight = { enable = true, additional_vim_regex_highlighting = false },
  incremental_selection = {
    enable = true,
  }
})


map("n", "<leader><space>", "<cmd>Telescope find_files<cr>", { desc = "Find files" })
map("n", "<leader>/", "<cmd>Telescope live_grep<cr>", { desc = "Grep in files" })
map("n", "<leader>,", "<cmd>Telescope buffers sort_mru=true sort_lastused=true ignore_current_buffer=true<cr>",
  { desc = "Switch buffers" })
map("n", "<leader>:", "<cmd>Telescope command_history<cr>", { desc = "Command History" })

-- bufferline
require("bufferline").setup({
  options = {
    close_command = function(bufnr)
      vim.cmd("bdelete " .. bufnr)
    end,
    right_mouse_command = function(bufnr)
      vim.cmd("bdelete " .. bufnr)
    end,

    diagnostics = "nvim_lsp",
    always_show_bufferline = true,

    diagnostics_indicator = function(_, _, diag)
      local icons = {
        Error = " ",
        Warn = " ",
        Hint = " ",
        Info = " ",
      }
      local ret = (diag.error and icons.Error .. diag.error .. " " or "")
          .. (diag.warning and icons.Warn .. diag.warning or "")
      return vim.trim(ret)
    end,

    offsets = {
      {
        filetype = "neo-tree",
        text = "Neo-tree",
        highlight = "Directory",
        text_align = "left",
      },
    },

    get_element_icon = function(opts)
      -- fallback to nvim-web-devicons if available
      local ok, devicons = pcall(require, "nvim-web-devicons")
      if ok then
        local icon, _ = devicons.get_icon_by_filetype(opts.filetype)
        return icon
      end
      return ""
    end,
  },
})

map("n", "<leader>bp", "<Cmd>BufferLineTogglePin<CR>", { desc = "Toggle Pin" })
map("n", "<leader>bP", "<Cmd>BufferLineGroupClose ungrouped<CR>", { desc = "Delete Non-Pinned Buffers" })
map("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next Buffer" })

-- neo-tree
map("n", "<leader>e", function()
  require("neo-tree.command").execute({ toggle = true, dir = vim.uv.cwd() })
end, { desc = "Explorer NeoTree (cwd)" })


-- options

-- show the absolute line number for the current line
vim.opt.number = true
-- show relative line numbers
vim.opt.relativenumber = true

-- Confirm before quitting unsaved changes
vim.opt.confirm = true
-- Persistent undo across sessions
vim.opt.undofile = true
-- Practically infinite undo (safe)
vim.opt.undolevels = 1000000
-- Enable mouse in all modes
vim.opt.mouse = "a"

-- Use spaces instead of tabs
vim.opt.expandtab = true
-- Indent size
vim.opt.shiftwidth = 2
-- Tab character width
vim.opt.tabstop = 2
-- Round indent to nearest multiple of shiftwidth
vim.opt.shiftround = true
-- Auto-indent new lines intelligently
vim.opt.autoindent = true
vim.opt.smartindent = true

-- Keep comments, wrap text, autoformat when possible
vim.opt.formatoptions = "jcroqlnt"

-- Case-insensitive by default
vim.opt.ignorecase = true
-- But smart if uppercase is used
vim.opt.smartcase = true

-- Live preview for :substitute
vim.opt.inccommand = "nosplit"
vim.opt.grepprg = "rg --vimgrep" -- Use ripgrep for :grep
-- Match file:line:col:message format
vim.opt.grepformat = "%f:%l:%c:%m"

-- Highlight current line
vim.opt.cursorline = true
-- Always show sign column
vim.opt.signcolumn = "yes"
-- Show cursor position in statusline
vim.opt.ruler = true
-- Global statusline (once you add one)
vim.opt.laststatus = 3
-- Enable true colors
vim.opt.termguicolors = true
-- Prevent tiny splits
vim.opt.winminwidth = 5
-- Keep 4 lines visible around cursor
vim.opt.scrolloff = 4
-- Keep 8 columns visible horizontally
vim.opt.sidescrolloff = 8
-- Disable line wrapping
vim.opt.wrap = false
-- (If wrapping) break at words
vim.opt.linebreak = true
-- Show invisible characters (tabs, etc.)
vim.opt.list = false
vim.opt.showmode = false
vim.opt.colorcolumn = "120"

-- Fold by indentation level
vim.opt.foldmethod = "indent"
-- Start unfolded
vim.opt.foldlevel = 99
-- Simple fold indicator (first line + …)
vim.opt.foldtext = "v:lua.vim.fn.getline(v:foldstart) .. ' …'"

-- Restore view after jump
vim.opt.jumpoptions = "view"
-- Allow cursor past EOL in block mode
vim.opt.virtualedit = "block"
-- Enhanced command completion
vim.opt.wildmode = "longest:full,full"
-- Horizontal splits below
vim.opt.splitbelow = true
-- Vertical splits to the right
vim.opt.splitright = true
-- Preserve layout when splitting
vim.opt.splitkeep = "screen"
