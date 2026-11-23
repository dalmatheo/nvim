vim.keymap.set("n", "<leader>t", "<cmd>split | terminal<cr>", { desc = "Open terminal below" })

vim.keymap.set("t", "<C-h>", "<cmd>wincmd h<cr>", { desc = "Move to left window" })
vim.keymap.set("t", "<C-j>", "<cmd>wincmd j<cr>", { desc = "Move to bottom window" })
vim.keymap.set("t", "<C-k>", "<cmd>wincmd k<cr>", { desc = "Move to top window" })
vim.keymap.set("t", "<C-l>", "<cmd>wincmd l<cr>", { desc = "Move to right window" })
vim.keymap.set("t", "<Esc>", "<cmd>2wincmd j<cr>", { desc = "Exit terminal to normal mode" })
