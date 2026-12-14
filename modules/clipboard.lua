local Module = {}

function Module.setup()
	-- -- Keep ordinary yanks and deletes local. Explicit "+ operations can still
	-- -- use Neovim's automatically selected clipboard provider (including OSC 52).
	-- vim.opt.clipboard = ""
	--
	-- -- Highlight when yanking (copying) text, and sync it to the system
	-- -- clipboard plus the tmux buffer.
	-- vim.api.nvim_create_autocmd("TextYankPost", {
	-- 	desc = "Highlight yank and sync to system clipboard + tmux buffer",
	-- 	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	-- 	callback = function()
	-- 		vim.hl.on_yank()
	-- 		local event = vim.v.event
	-- 		if event.operator ~= "y" or not event.regcontents then
	-- 			return
	-- 		end
	-- 		-- Copy to system clipboard
	-- 		vim.fn.setreg("+", event.regcontents, event.regtype)
	-- 		-- Copy to tmux buffer if running inside tmux
	-- 		if vim.env.TMUX then
	-- 			local text = table.concat(event.regcontents, "\n")
	-- 			vim.system({ "tmux", "load-buffer", "-" }, { stdin = text }, function() end)
	-- 		end
	-- 	end,
	-- })
	vim.opt.clipboard = "unnamedplus"

	if vim.env.SSH_CONNECTION then
		local osc52 = require("vim.ui.clipboard.osc52")
		local function paste()
			return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
		end
		vim.g.clipboard = {
			name = "OSC 52",
			copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
			paste = { ["+"] = paste, ["*"] = paste },
		}
	end
end

Module.setup()

return Module
