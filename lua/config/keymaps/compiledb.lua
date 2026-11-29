local function find_makefile_root()
    local buf_name = vim.api.nvim_buf_get_name(0)
    local start_dir = (buf_name ~= "") and vim.fs.dirname(buf_name) or vim.fn.getcwd()
    local makefile = vim.fs.find("Makefile", { upward = true, path = start_dir })[1]
    return makefile and vim.fs.dirname(makefile) or nil
end

local function restart_clangd()
    local clients = vim.lsp.get_clients({ name = "clangd" })
    if #clients == 0 then
        return
    end

    for _, client in ipairs(clients) do
        client:stop()
    end

    vim.defer_fn(function()
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            if vim.api.nvim_buf_is_loaded(buf) then
                local ft = vim.bo[buf].filetype
                if ft == "c" or ft == "cpp" then
                    vim.api.nvim_buf_call(buf, function()
                        vim.cmd("doautocmd FileType")
                    end)
                end
            end
        end
    end, 200)
end

local function run_compiledb(silent)
    if vim.fn.executable("compiledb") == 0 then
        if not silent then
            vim.notify("compiledb not found (install with: pip install compiledb)", vim.log.levels.WARN)
        end
        return
    end

    local root = find_makefile_root()
    if not root then
        if not silent then
            vim.notify("No Makefile found in parent directories", vim.log.levels.WARN)
        end
        return
    end

    if not silent then
        vim.notify("Refreshing compile_commands.json...", vim.log.levels.INFO)
    end

    vim.fn.jobstart({ "compiledb", "-n", "make", "-B" }, {
        cwd = root,
        on_exit = function(_, code)
            vim.schedule(function()
                local cc_path = root .. "/compile_commands.json"
                if code == 0 and vim.fn.getfsize(cc_path) > 5 then
                    restart_clangd()
                    if not silent then
                        vim.notify("compile_commands.json updated", vim.log.levels.INFO)
                    end
                elseif not silent then
                    vim.notify("compiledb failed (exit code " .. code .. ")", vim.log.levels.WARN)
                end
            end)
        end,
    })
end

-- Generate/update compile_commands.json automatically on startup
vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("AutoCompiledb", { clear = true }),
    callback = function()
        run_compiledb(true)
    end,
})

-- Manually refresh compile_commands.json with Space + c + c
vim.keymap.set("n", "<leader>cc", function()
    run_compiledb(false)
end, { desc = "Refresh compile_commands.json with compiledb" })
