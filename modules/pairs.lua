local Module = {}

-- Let triple quotes and backticks be typed literally: once two identical
-- characters precede the cursor, insert the third without auto-closing.
local triple_quotes = {
	{ key = '"', pair = '""', pattern = "^[^\\]" },
	{ key = "'", pair = "''", pattern = "^[^%a\\]" },
	{ key = "`", pair = "``", pattern = "^[^\\]" },
}

function Module.setup()
	local pairs_plugin = require("mini.pairs")
	pairs_plugin.setup()

	for _, quote in ipairs(triple_quotes) do
		vim.keymap.set("i", quote.key, function()
			local before = vim.api.nvim_get_current_line():sub(1, vim.api.nvim_win_get_cursor(0)[2])
			if before:sub(-2) == quote.key:rep(2) then
				return quote.key
			end
			return pairs_plugin.closeopen(quote.pair, quote.pattern)
		end, { expr = true, replace_keycodes = false, desc = "Insert " .. quote.key })
	end
end

Module.setup()

return Module
