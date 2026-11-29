local map = vim.keymap.set

-- General
map("i", "hh", "<Esc>", { desc = "Exit insert mode" })
map("t", "hh", "<C-\\><C-n>", { desc = "Exit terminal mode" })
map("n", "<leader>qq", "<cmd>q!<cr>", { desc = "Quit without saving" })
map("n", "<leader>ss", "<cmd>w<cr>", { desc = "Save file" })

-- Completion menu: Tab/Shift-Tab to move, Enter to accept the selected item.
-- When the menu isn't open, the keys behave normally.
local function pum_selected()
	return vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1
end
map("i", "<Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true, desc = "Next completion" })
map("i", "<S-Tab>", function()
	return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true, desc = "Previous completion" })
map("i", "<CR>", function()
	return pum_selected() and "<C-y>" or "<CR>"
end, { expr = true, desc = "Accept completion" })

-- Movement shifted one key right: j=left, k=down, l=up, '=right.
-- h takes over ' (jump to mark). Applies in normal, visual and
-- operator-pending modes, so counts and operators work: 5k, dl, y', etc.
for from, to in pairs({ j = "h", k = "j", l = "k", ["'"] = "l", h = "'" }) do
	map({ "n", "x", "o" }, from, to)
end

-- Telescope
local telescope = require("telescope.builtin")
map("n", "<leader>ff", telescope.find_files, { desc = "Find files" })
map("n", "<leader>fg", telescope.live_grep, { desc = "Live grep" })
map("n", "<leader>fb", telescope.buffers, { desc = "Buffers" })

-- Windows: switch
map("n", "<leader>wj", "<C-w>h", { desc = "Window left" })
map("n", "<leader>wk", "<C-w>j", { desc = "Window down" })
map("n", "<leader>wl", "<C-w>k", { desc = "Window up" })
map("n", "<leader>w'", "<C-w>l", { desc = "Window right" })

-- Windows: create
map("n", "<leader>wch", "<cmd>vsplit<cr>", { desc = "Split horizontal" })
map("n", "<leader>wcv", "<cmd>split<cr>", { desc = "Split vertical" })

-- Windows: close
map("n", "<leader>wq", "<cmd>close<cr>", { desc = "Close window" })

-- File tree
map("n", "<leader>ee", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file tree" })

-- Terminal
map("n", "<leader>tt", "<cmd>terminal<cr>", { desc = "Open terminal" })

-- Flash
map({ "n", "x", "o" }, "s", function()
	require("flash").jump()
end, { desc = "Flash jump" })

-- Lazygit
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "LazyGit" })

-- Custom popup terminal: one persistent shell, shown/hidden by the same key
local popup = { buf = nil, win = nil }
map("n", "<leader>gt", function()
	if popup.win and vim.api.nvim_win_is_valid(popup.win) then
		vim.api.nvim_win_hide(popup.win)
		popup.win = nil
		return
	end

	local new_term = not (popup.buf and vim.api.nvim_buf_is_valid(popup.buf))
	if new_term then
		popup.buf = vim.api.nvim_create_buf(false, true)
	end

	local width = math.floor(vim.o.columns * 0.9)
	local height = math.floor(vim.o.lines * 0.9)
	popup.win = vim.api.nvim_open_win(popup.buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = math.floor((vim.o.columns - width) / 2),
		row = math.floor((vim.o.lines - height) / 2),
		style = "minimal",
		border = "rounded",
	})

	if new_term then
		vim.fn.jobstart(vim.o.shell, {
			term = true,
			-- Drop the buffer when the shell exits so the next toggle starts fresh.
			on_exit = function()
				vim.schedule(function()
					if popup.buf and vim.api.nvim_buf_is_valid(popup.buf) then
						vim.api.nvim_buf_delete(popup.buf, { force = true })
					end
					popup.buf, popup.win = nil, nil
				end)
			end,
		})
	end
	vim.cmd("startinsert")
end, { desc = "Toggle popup terminal" })

map("n", "<leader>fa", function()
	require("telescope.builtin").find_files({
		hidden = true,
		no_ignore = true,
	})
end, { desc = "Find all files (incl. hidden/ignored)" })
