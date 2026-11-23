return {
    {
        "nvim-treesitter/nvim-treesitter",
        dependencies = { "neovim-treesitter/treesitter-parser-registry" },
        lazy = false,
        build = ":TSUpdate",

        config = function()
            require("nvim-treesitter").install({
                "svelte",
                "typescript",
                "javascript",
                "css",
                "html",
                "lua",
                "vim",
                "vimdoc",
                "markdown",
                "markdown_inline",
            })

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("UserTreesitterHighlight", { clear = true }),
                callback = function(args)
                    pcall(vim.treesitter.start, args.buf)
                end,
            })
        end,
    },
}
