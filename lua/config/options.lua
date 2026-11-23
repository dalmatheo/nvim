-- General settings
vim.opt.number = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.smartindent = true
vim.opt.wrap = false
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 300
vim.opt.timeoutlen = 1500
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

vim.diagnostic.config({
    virtual_text = {
        prefix = '●', -- Icon before message
        source = "if_many", -- Show LSP source (clangd) when multiple
        format = function(diag)
            return string.format("%s", diag.message)
        end,
    },
    signs = true,             -- Keep E/W signs in signcolumn
    underline = true,
    update_in_insert = false, -- Update on insert leave (or true for live)
    severity_sort = true,
})

-- 80 column bar
vim.opt.colorcolumn = "80"
