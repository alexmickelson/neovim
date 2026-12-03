local Module = {}

-- Add an entry here whenever a shortcut is worth remembering; descriptions
-- should say what the keys do, not just repeat their names.
local keymap_help = {
	{
		title = "Surround",
		items = {
			{ keys = "sa)", mode = "visual", desc = "Surround selection with parentheses" },
		},
	},
	{
		title = "Diagnostics",
		items = {
			{ keys = "<C-w>d", desc = "Show compiler errors under the cursor in a popup" },
		},
	},
}

local keymap_help_win
local function close_keymap_help()
	if keymap_help_win and vim.api.nvim_win_is_valid(keymap_help_win) then
		vim.api.nvim_win_close(keymap_help_win, true)
	end
	keymap_help_win = nil
end

function Module.toggle()
	-- Pressing <leader>H again closes the window.
	if keymap_help_win and vim.api.nvim_win_is_valid(keymap_help_win) then
		close_keymap_help()
		return
	end

	local key_width = 0
	for _, section in ipairs(keymap_help) do
		for _, item in ipairs(section.items) do
			key_width = math.max(key_width, vim.fn.strdisplaywidth(item.keys))
		end
	end

	local lines = { "SHORTCUTS" }
	for _, section in ipairs(keymap_help) do
		table.insert(lines, "")
		table.insert(lines, section.title:upper())
		for _, item in ipairs(section.items) do
			local padding = string.rep(" ", key_width - vim.fn.strdisplaywidth(item.keys))
			local mode = item.mode and ("(" .. item.mode .. ") ") or ""
			table.insert(lines, ("  %s%s  %s%s"):format(item.keys, padding, mode, item.desc))
		end
	end

	local width = 0
	for _, line in ipairs(lines) do
		width = math.max(width, vim.fn.strdisplaywidth(line))
	end
	width = math.min(width + 2, math.max(vim.o.columns - 4, 1))
	local height = math.min(#lines, math.max(vim.o.lines - 4, 1))

	local bufnr = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
	vim.bo[bufnr].bufhidden = "wipe"
	vim.bo[bufnr].filetype = "text"
	vim.bo[bufnr].modifiable = false

	keymap_help_win = vim.api.nvim_open_win(bufnr, true, {
		relative = "editor",
		style = "minimal",
		border = "rounded",
		title = " Keymap help ",
		title_pos = "center",
		width = width,
		height = height,
		row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
		col = math.max(0, math.floor((vim.o.columns - width) / 2)),
	})

	for _, key in ipairs({ "q", "<Esc>" }) do
		vim.keymap.set("n", key, close_keymap_help, { buffer = bufnr, silent = true, nowait = true })
	end
end

vim.keymap.set("n", "<leader>H", Module.toggle, { desc = "Show keymap help" })

return Module
