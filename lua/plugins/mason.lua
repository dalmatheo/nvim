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
        ensure_installed = { "clangd", "basedpyright", "yamlls", "jsonls" },
        automatic_installation = true,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "williamboman/mason-lspconfig.nvim" },
    config = function()
      -- Setup clangd for C/C++
      vim.lsp.config.clangd = {
        cmd = { "clangd" },
        filetypes = { "c", "cpp", "objc", "objcpp" },
        root_markers = { ".clangd", ".clang-tidy", ".clang-format", "compile_commands.json", "compile_flags.txt", "configure.ac", ".git" },
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      }
      
      vim.lsp.enable("clangd")

      vim.lsp.config.basedpyright = {
        capabilities = capabilities,
        settings = {
          basedpyright = {
            analysis = {
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
              diagnosticMode = "openFilesOnly",
              typeCheckingMode = "basic",
            },
          },
        },
      }
      vim.lsp.enable("basedpyright")

      vim.lsp.config.yamlls = {
        capabilities = capabilities,
        settings = {
          yaml = {
            schemas = {
              ["https://json.schemastore.org/github-workflow.json"] = "/.github/workflows/*",
              ["../path/to/schema.json"] = "config.yml",
            },
          },
        },
      }
      vim.lsp.enable("yamlls")

      vim.lsp.config.jsonls = {
        capabilities = capabilities,
      }
      vim.lsp.enable("jsonls")
      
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

      local fmt_group = vim.api.nvim_create_augroup("FormatCOnSave", { clear = true })

    vim.api.nvim_create_autocmd("BufWritePre", {
      group = fmt_group,
      pattern = { "*.c", "*.py", "*.json", "*.yml", ".yaml" },
      callback = function(args)
        vim.lsp.buf.format({
          bufnr = args.buf,
          async = false,
        })
      end,
    })

    end,
  },
}
