local function find_compile_db(filename, marker)
  local root = vim.fs.root(filename, marker)

  while root do
    if vim.uv.fs_stat(root .. "/compile_commands.json") then
      return root
    end

    if vim.uv.fs_stat(root .. "/build/compile_commands.json") then
      return root .. "/build"
    end

    local parent = vim.fs.dirname(root)

    if not parent or parent == root then
      break
    end

    root = vim.fs.root(parent, marker)
  end
end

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
      local config_root = vim.fs.root(filename, ".clang-tidy")
      -- Use global configuration if no local .clang-tidy exists.
      if not config_root then
        table.insert(linter.args, "--config-file=" .. vim.fn.stdpath("config") .. "/.clang-tidy")
      end

      -- Detect the compilation database.
      local compile_db = find_compile_db(filename, ".git")
        or find_compile_db(filename, "CMakeLists.txt")
        or find_compile_db(filename, ".clang-tidy")

      if compile_db then
        table.insert(linter.args, "-p=" .. compile_db)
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
