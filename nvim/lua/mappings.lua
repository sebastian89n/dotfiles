require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- Move between nvim splits and tmux panes with Alt + i/j/k/l (i up, j left, k down, l right),
-- matching ~/.tmux.conf. Replaces NvChad's normal-mode Alt+i floating-terminal toggle.
map("n", "<M-j>", "<cmd>TmuxNavigateLeft<cr>", { desc = "navigate left (split or tmux pane)" })
map("n", "<M-k>", "<cmd>TmuxNavigateDown<cr>", { desc = "navigate down (split or tmux pane)" })
map("n", "<M-i>", "<cmd>TmuxNavigateUp<cr>", { desc = "navigate up (split or tmux pane)" })
map("n", "<M-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "navigate right (split or tmux pane)" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")
