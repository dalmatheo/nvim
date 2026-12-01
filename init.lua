require("config.secrets").load()

-- Load options and keymaps
require("config.options")
require("config.compiledb")
require("config.keymaps")

-- Setup lazy.nvim and plugins
require("config.lazy")
