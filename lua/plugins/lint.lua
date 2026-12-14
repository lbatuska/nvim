return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lint = require("lint")

    lint.linters_by_ft = {
      cpp = { "cpplint", "clangtidy" },
      c = { "cpplint", "clangtidy" },
      sql = { "sqlfluff" },
    }

    lint.linters.sqlfluff = {
      name = "sqlfluff",
      cmd = "sqlfluff",
      stdin = false,
      args = {
        "lint",
        "--format=json",
        "--dialect=postgres",
      },
      stream = "stderr",
      ignore_exitcode = true,
      parser = require("lint.parser").from_errorformat("%f:%l:%c: %m", {}),
    }

    lint.linters.cpplint = {
      name = "cpplint",
      cmd = "cpplint",
      stdin = false,
      args = {
        "--linelength=35", -- -whitespace ignores this rule
        "--filter=-build/include_subdir,-legal/copyright,-build/include_order,-whitespace,-readability/todo,-build/c++11,-build/c++17",
      },
      stream = "stderr",
      ignore_exitcode = true,
      parser = require("lint.parser").from_errorformat("%f:%l:  %m", {}),
    }

    lint.linters.clangtidy = function()
      local linter = vim.deepcopy(require("lint.linters.clangtidy"))

      linter.cmd = vim.fn.exepath("clang-tidy")

      local filename = vim.api.nvim_buf_get_name(0)
      local root = vim.fs.root(filename, { ".clang-tidy", ".git" })

      -- If project has a .clang-tidy, use normal lookup.
      if not (root and vim.uv.fs_stat(root .. "/.clang-tidy")) then
        table.insert(linter.args, "--config-file=" .. vim.fn.stdpath("config") .. "/.clang-tidy")
      end

      return linter
    end

    -- Auto-run linters on save
    vim.api.nvim_create_autocmd({ "BufWritePost" }, {
      callback = function()
        lint.try_lint()
      end,
    })
  end,
}
