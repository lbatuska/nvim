return {
  {
    "folke/noice.nvim",
    opts = function(_, opts)
      -- Workaround for noice.nvim#1232
      local ts = require("noice.text.treesitter")
      local highlight = ts.highlight

      ts.highlight = function(buf, ns, range, lang)
        range[1] = math.max(0, range[1])
        return highlight(buf, ns, range, lang)
      end

      return opts
    end,
  },
}
