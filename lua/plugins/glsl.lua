return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        glsl_analyzer = { enabled = false },

        shader_language_server = {
          mason = false,
          cmd = {
            "shader-language-server",
            "--stdio",
            "--glsl",
            "--config",
            vim.json.encode({
              validate = true,
              symbols = true,
              severity = "hint",
              glsl = {
                targetClient = "None",
                spirvVersion = "None",
              },
            }),
          },
          filetypes = { "glsl" },
          root_markers = { ".git" },
        },
      },
    },
  },
}
