return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local mason_clangd = vim.fn.stdpath("data") .. "/mason/bin/clangd"

      local clangd_cmd = vim.fn.executable(mason_clangd) == 1 and mason_clangd
        or vim.fn.executable("/usr/bin/clangd") == 1 and "/usr/bin/clangd"
        or vim.fn.executable("/usr/sbin/clangd") == 1 and "/usr/sbin/clangd"
        or "clangd"

      opts.servers = opts.servers or {}
      opts.servers.clangd = vim.tbl_deep_extend("force", opts.servers.clangd or {}, {
        cmd = {
          clangd_cmd,
          "--background-index",
          "--clang-tidy",
          "--enable-config",
          "--header-insertion=iwyu",
          "--completion-style=detailed",
          "--function-arg-placeholders",
          "--fallback-style=google",
          "--clang-tidy-checks=modernize-*,-modernize-use-trailing-return-type",
        },
      })
    end,
  },
}
