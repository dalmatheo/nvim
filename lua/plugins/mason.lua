return {
    {
        "williamboman/mason.nvim",
        config = function()
            require("mason").setup()
        end,
    },
    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = { "williamboman/mason.nvim" },
        config = function()
            require("mason-lspconfig").setup({
                ensure_installed = { "clangd", "basedpyright", "ruff", "jsonls", "ts_ls", "lua_ls", "rust_analyzer", "svelte" },
                automatic_installation = true,
            })
        end,
    },
    {
        "neovim/nvim-lspconfig",
        dependencies = { "williamboman/mason-lspconfig.nvim" },
        config = function()
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            local servers = {
                clangd        = require("lsp.c"),
                basedpyright  = require("lsp.python"),
                jsonls        = require("lsp.json"),
                ts_ls         = require("lsp.typescript"),
                lua_ls        = require("lsp.lua_ls"),
                rust_analyzer = require("lsp.rust"),
                svelte_ls     = require("lsp.svelte"),
            }

            -- Initialize all servers
            for name, opts in pairs(servers) do
                vim.lsp.config[name] = vim.tbl_deep_extend("force", { capabilities = capabilities }, opts)
                vim.lsp.enable(name)
            end

            -- LSP keymaps
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("UserLspConfig", {}),
                callback = function(ev)
                    local opts = { buffer = ev.buf }

                    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
                    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
                    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
                    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
                    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
                    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
                end,
            })
        end,
    },
}
