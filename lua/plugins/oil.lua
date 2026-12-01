return {
  "stevearc/oil.nvim",
  lazy = false, -- recommended for oil, so it can replace netrw immediately
  dependencies = {
    -- Use either mini.icons or devicons; pick one you like
    { "nvim-tree/nvim-web-devicons" },
  },
  config = function()
    require("oil").setup({
      default_file_explorer = true, -- replace netrw for directories
      skip_confirm_for_simple_edits = true,
      view_options = {
        show_hidden = true,
      },
      keymaps = require("config.keymaps.plugins").oil,
    })
  end,
}
