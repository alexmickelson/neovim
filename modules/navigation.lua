local Module = {}

-- Shared by Telescope and nvim-tree to keep file selections out of terminal,
-- tree, and Diffview panes.
local last_editor_window

function Module.is_editor_window(winid)
	if
		not vim.api.nvim_win_is_valid(winid)
		or vim.api.nvim_win_get_tabpage(winid) ~= vim.api.nvim_get_current_tabpage()
		or vim.api.nvim_win_get_config(winid).relative ~= ""
	then
		return false
	end

	local buf = vim.api.nvim_win_get_buf(winid)
	return vim.bo[buf].filetype ~= "NvimTree" and vim.bo[buf].buftype == ""
end

function Module.most_recent_editor_window()
	if last_editor_window and Module.is_editor_window(last_editor_window) then
		return last_editor_window
	end

	for _, winid in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if Module.is_editor_window(winid) then
			return winid
		end
	end
end

function Module.editor_window_or_split()
	local diffview_lib = package.loaded["diffview.lib"]
	if diffview_lib and diffview_lib.get_current_view() then
		require("diffview").close()
	end

	local winid = Module.most_recent_editor_window()
	if winid then
		return winid
	end

	vim.cmd("vnew")
	return vim.api.nvim_get_current_win()
end

function Module.keymaps()
	return {
		{
			title = "Scrolling",
			items = {
				{ keys = "<C-j>", desc = "Scroll half a page down" },
				{ keys = "<C-k>", desc = "Scroll half a page up" },
			},
		},
		{
			title = "Folds",
			items = {
				{ keys = "<leader>zf", desc = "Toggle fold under cursor" },
				{ keys = "<leader>zc", desc = "Close all folds" },
				{ keys = "<leader>zo", desc = "Open all folds" },
			},
		},
		{
			title = "Windows",
			items = {
				{ keys = "<C-h>", desc = "Focus the window to the left" },
				{ keys = "<C-l>", desc = "Focus the window to the right" },
			},
		},
	}
end

function Module.setup()
	vim.keymap.set("n", "<ScrollWheelDown>", "<C-e>")
	vim.keymap.set("n", "<ScrollWheelUp>", "<C-y>")
	-- remap = false: these must not expand into init.lua's <C-d> quit mapping.
	vim.keymap.set("n", "<C-j>", "<C-d>", { desc = "Scroll half a page down", remap = false })
	vim.keymap.set("n", "<C-k>", "<C-u>", { desc = "Scroll half a page up", remap = false })
	vim.keymap.set("n", "<leader>tw", "<cmd>setlocal wrap!<CR>", { desc = "[T]oggle [W]rapping" })
	vim.keymap.set("n", "<leader>zf", "za", { desc = "Toggle fold under cursor" })
	vim.keymap.set("n", "<leader>zc", "zM", { desc = "Close all folds" })
	vim.keymap.set("n", "<leader>zo", "zR", { desc = "Open all folds" })

	vim.keymap.set({ "n", "x", "o" }, "W", "b", { desc = "Previous word" })

	--  See `:help wincmd` for a list of all window commands
	vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
	vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
	-- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
	-- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
	-- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
	-- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
	-- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

	vim.api.nvim_create_autocmd("WinEnter", {
		desc = "Remember the most recently focused editor window",
		group = vim.api.nvim_create_augroup("recent_editor_window", { clear = true }),
		callback = function()
			local winid = vim.api.nvim_get_current_win()
			if Module.is_editor_window(winid) then
				last_editor_window = winid
			end
		end,
	})
end

Module.setup()

return Module
