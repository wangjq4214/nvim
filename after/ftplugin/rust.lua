-- rust-analyzer is managed by rustaceanvim (do NOT vim.lsp.enable "rust_analyzer").
-- Plugin is installed/loaded lazily on the first Rust buffer.
if not vim.g.rustaceanvim_loaded then
  vim.g.rustaceanvim_loaded = true

  vim.g.rustaceanvim = {
    server = {
      on_attach = function(_, bufnr)
        local function rmap(lhs, cmd, desc)
          vim.keymap.set("n", lhs, function() vim.cmd.RustLsp(cmd) end, { buffer = bufnr, desc = desc })
        end
        rmap("<Leader>lA", "codeAction", "Rust code action (grouped)")
        rmap("<Leader>lr", "runnables", "Rust runnables")
        rmap("<Leader>lT", "testables", "Rust testables")
        rmap("<Leader>lD", "debuggables", "Rust debuggables")
        rmap("<Leader>lm", "expandMacro", "Rust expand macro")
        rmap("<Leader>le", "explainError", "Rust explain error")
        rmap("<Leader>lc", "openCargo", "Rust open Cargo.toml")
        rmap("<Leader>lp", "parentModule", "Rust parent module")
        rmap("K", { "hover", "actions" }, "Rust hover actions")
      end,
      default_settings = {
        ["rust-analyzer"] = {
          cargo = { allFeatures = true },
          check = { command = "clippy" },
        },
      },
    },
  }

  vim.pack.add { "https://github.com/mrcjkb/rustaceanvim" }
  -- after/ftplugin runs after the plugin's own ftplugin would have been
  -- sourced, so source it manually for this first buffer.
  vim.cmd "runtime! ftplugin/rust.lua"
end

if pcall(vim.treesitter.start) then
  vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  vim.wo.foldmethod = "expr"
end
