vim.g.mapleader = " "
vim.g.maplocalleader = " "

local keymaps_dir = vim.fn.stdpath("config") .. "/lua/config/keymaps"

for name, type in vim.fs.dir(keymaps_dir) do
    if type == "file" and name:match("%.lua$") and name ~= "init.lua" then
        local module = "config.keymaps." .. name:gsub("%.lua$", "")
        require(module)
    end
end
