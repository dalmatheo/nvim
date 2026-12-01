return {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    version = false,
    dependencies = {
        "nvim-lua/plenary.nvim",
        {
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",
        },
    },
    cmd = "Telescope",
    config = function()
        local telescope = require("telescope")
        local builtin = require("telescope.builtin")
        local conf = require("telescope.config").values
        local finders = require("telescope.finders")
        local make_entry = require("telescope.make_entry")
        local previewers = require("telescope.previewers")

        telescope.setup({
            defaults = {
                layout_config = {
                    horizontal = {
                        width = 0.95,
                        preview_width = 0.65,
                    },
                },
                file_ignore_patterns = {
                    "%.git/",
                    "%lib/",
                    "%build/",
                },
                mappings = require("config.keymaps.plugins").telescope(),
            },
        })

        telescope.load_extension("fzf")

        local match_ns = vim.api.nvim_create_namespace("telescope_grep_multi_match")
        local orig_live_grep = builtin.live_grep

        builtin.live_grep = function(opts)
            opts = opts or {}
            local current_prompt = ""

            local unique_file_grepper = finders.new_job(function(prompt)
                if not prompt or prompt == "" then
                    current_prompt = ""
                    return nil
                end
                current_prompt = prompt
                return {
                    "rg",
                    "--color=never",
                    "--files-with-matches",
                    "--smart-case",
                    "--",
                    prompt,
                }
            end, make_entry.gen_from_file(opts), opts.max_results, opts.cwd)

            local multi_match_previewer = previewers.new_buffer_previewer({
                title = "Grep Preview",
                get_buffer_by_name = function(_, entry)
                    return entry.path
                end,
                define_preview = function(self, entry)
                    if not entry or not entry.path then
                        return
                    end

                    conf.buffer_previewer_maker(entry.path, self.state.bufnr, {
                        bufname = self.state.bufname,
                        winid = self.state.winid,
                        callback = function(bufnr)
                            if not vim.api.nvim_buf_is_valid(bufnr) then
                                return
                            end

                            vim.api.nvim_buf_clear_namespace(bufnr, match_ns, 0, -1)
                            if current_prompt == "" then
                                return
                            end

                            local is_smart_upper = current_prompt:find("%u") ~= nil
                            local prefix = is_smart_upper and "\\v\\C" or "\\v\\c"
                            local ok, re = pcall(vim.regex, prefix .. current_prompt)
                            local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
                            local first_line, first_col

                            for idx, line in ipairs(lines) do
                                local lnum = idx - 1
                                if ok and re then
                                    local offset = 0
                                    while offset <= #line do
                                        local s, e = re:match_str(line:sub(offset + 1))
                                        if not s then
                                            break
                                        end
                                        local m_start = offset + s
                                        local m_end = offset + e
                                        if m_end > m_start then
                                            vim.api.nvim_buf_add_highlight(bufnr, match_ns, "TelescopePreviewMatch", lnum,
                                                m_start, m_end)
                                            if not first_line then
                                                first_line = idx
                                                first_col = m_start
                                            end
                                            offset = m_end
                                        else
                                            offset = m_end + 1
                                        end
                                    end
                                else
                                    local haystack = is_smart_upper and line or line:lower()
                                    local needle = is_smart_upper and current_prompt or current_prompt:lower()
                                    local init = 1
                                    while init <= #haystack do
                                        local s, e = haystack:find(needle, init, true)
                                        if not s then
                                            break
                                        end
                                        vim.api.nvim_buf_add_highlight(bufnr, match_ns, "TelescopePreviewMatch", lnum,
                                            s - 1, e)
                                        if not first_line then
                                            first_line = idx
                                            first_col = s - 1
                                        end
                                        init = e + 1
                                    end
                                end
                            end

                            if first_line then
                                entry.lnum = first_line
                                entry.col = (first_col or 0) + 1
                                if vim.api.nvim_win_is_valid(self.state.winid) then
                                    pcall(vim.api.nvim_win_set_cursor, self.state.winid, { first_line, first_col or 0 })
                                    vim.api.nvim_win_call(self.state.winid, function()
                                        vim.cmd("normal! zz")
                                    end)
                                end
                            end
                        end,
                    })
                end,
            })

            orig_live_grep(vim.tbl_extend("force", opts, {
                finder = unique_file_grepper,
                previewer = multi_match_previewer,
            }))
        end
    end,
}
