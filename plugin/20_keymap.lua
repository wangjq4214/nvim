-- ---------------------------------------
-- | Wang Jinquan's Neovim configuration |
-- ---------------------------------------
--
-- This configuration is designed for Neovim 0.12 and later!
-- We will use new Neovim API for package management and configuration.
--
-- And this configuration is inspired by MiniMax.

local map = utils.map

map {
  n = {
    { "<Leader>q", "<Cmd>q<CR>", "Quit window" },
    { "<Leader>Q", "<Cmd>qa<CR>", "Quit all" },
    { "<Leader>w", "<Cmd>write<CR>", "Write" },
  },
}

map {
  n = {
    { "[p", '<Cmd>exe "iput! " . v:register<CR>', "Paste Above" },
    { "]p", '<Cmd>exe "iput "  . v:register<CR>', "Paste Below" },
  },
}

map {
  n = { { "<Leader>pu", "<Cmd>lua vim.pack.update()<CR>", "Update Packages" } },
}

map {
  n = {
    { "<Leader>ld", "<Cmd>lua vim.diagnostic.open_float()<CR>", "Diagnostic popup" },
    { "<Leader>lf", '<Cmd>lua require("conform").format()<CR>', "Format" },
    { "<Leader>ll", "<Cmd>lua vim.lsp.codelens.run()<CR>", "Lens" },
  },
  x = {
    { "<Leader>lf", '<Cmd>lua require("conform").format()<CR>', "Format selection" },
  },
}

-- Buffer-local `gd` only when an LSP is attached (keeps built-in `gd` otherwise)
utils.new_autocmd("LspAttach", "*", function(ev)
  vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Definition" })
end, "LSP: gd to definition")

map {
  t = {
    { "<Esc><Esc>", "<C-\\><C-n>", "Exit terminal mode" },
  },
  n = {
    { "<Leader>tT", "<Cmd>horizontal term<CR>", "Terminal (horizontal)" },
    { "<Leader>tt", "<Cmd>vertical term<CR>", "Terminal (vertical)" },
  },
}

map {
  n = {
    { "<Leader>|", "<Cmd>vsplit<CR>", "Vertical split" },
    { "<Leader>-", "<Cmd>split<CR>", "Horizontal split" },
  },
}
