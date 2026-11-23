vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save file" })
vim.keymap.set("n", "<leader>q", ":q<CR>", { desc = "Quit" })

vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

vim.keymap.set("v", "<BS>", "c", { noremap = true, silent = true, desc = "Delete selection and insert" })

vim.keymap.set("n", "<C-c><C-h>", ":EpiHeader<CR>", { desc = "Insert Epitech header" })
