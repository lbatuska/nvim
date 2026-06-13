return {
  "stevearc/conform.nvim",
  dependencies = { "mason.nvim" },
  lazy = true,
  cmd = "ConformInfo",
  keys = {
    {
      "<leader>cF",
      function()
        require("conform").format({ formatters = { "injected" }, timeout_ms = 3000 })
      end,
      mode = { "n", "v" },
      desc = "Format Injected Langs",
    },
  },
  init = function()
    -- Install the conform formatter on VeryLazy
    LazyVim.on_very_lazy(function()
      LazyVim.format.register({
        name = "conform.nvim",
        priority = 100,
        primary = true,
        format = function(buf)
          require("conform").format({ bufnr = buf })
        end,
        sources = function(buf)
          local ret = require("conform").list_formatters(buf)
          return vim.tbl_map(function(v)
            return v.name
          end, ret)
        end,
      })
    end)
  end,
  opts = function()
    ---@type conform.setupOpts
    local opts = {
      default_format_opts = {
        timeout_ms = 3000,
        async = false,
        quiet = false,
        lsp_format = "fallback",
      },
      formatters_by_ft = {
        lua = { "stylua" },
        sh = { "shfmt" },
        fish = { "fish_indent" },
        c = { "clang_format" },
        cpp = { "clang_format" },
        h = { "clang_format" },
        go = { "goimports", "gofumpt" },
        cmake = { "cmake_format" },
        python = { "black" },
      },
      formatters = {
        injected = { options = { ignore_errors = true } },
        golines = { args = { "-m", "120" } },
        clang_format = {
          command = vim.fn.exepath("clang-format"), -- use Mason-installed binary
          -- prepend_args = {
          --   "--style=file:" .. vim.fn.expand("$HOME/.config/nvim/.clang-format"),
          -- },
          prepend_args = function(self, ctx)
            local root = vim.fs.root(ctx.filename, { ".clang-format", "_clang-format", ".git" })

            -- if project has a clang-format, use clang's normal lookup
            if root and vim.loop.fs_stat(root .. "/.clang-format") then
              return { "--style=file" }
            end

            -- otherwise use your personal config
            return {
              "--style=file:" .. vim.fn.expand("$HOME/.config/nvim/.clang-format"),
            }
          end,
        },
      },
    }

    return opts
  end,
}
