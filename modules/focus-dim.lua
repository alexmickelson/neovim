-- Darken the whole UI while Neovim's window is unfocused.
--
-- On FocusLost every highlight group's fg/bg/sp color is scaled toward black;
-- FocusGained puts the original definitions (including links) back.
local Module = {}

local defaults = {
	-- Multiply each color channel by this. 1 = unchanged, 0 = black.
	amount = 0.55,
	-- Highlight groups to leave untouched.
	exclude = {},
}

local state = {
	config = vim.deepcopy(defaults),
	originals = nil,
	dimmed = false,
}

local function clamp_channel(value)
	return math.max(0, math.min(255, math.floor(value + 0.5)))
end

local function darken(color, amount)
	if not color then
		return nil
	end
	local r = math.floor(color / 65536) % 256
	local g = math.floor(color / 256) % 256
	local b = color % 256
	return clamp_channel(r * amount) * 65536 + clamp_channel(g * amount) * 256 + clamp_channel(b * amount)
end

-- `default = true` means "don't override an existing definition", which would
-- make both dimming and restoring no-ops for those groups.
local function without_default(attrs)
	local copy = {}
	for key, value in pairs(attrs) do
		if key ~= "default" then
			copy[key] = value
		end
	end
	return copy
end

local function capture()
	local originals = {}
	for name, raw in pairs(vim.api.nvim_get_hl(0, {})) do
		originals[name] = raw
	end
	return originals
end

local function dim()
	local originals = capture()
	state.originals = originals

	for name, raw in pairs(originals) do
		if not state.config.exclude[name] then
			-- Resolve links so linked groups are dimmed too.
			local resolved = vim.api.nvim_get_hl(0, { name = name, link = false })
			local attrs = without_default(resolved)
			local changed = false
			for _, key in ipairs({ "fg", "bg", "sp" }) do
				if attrs[key] then
					attrs[key] = darken(attrs[key], state.config.amount)
					changed = true
				end
			end
			if changed then
				pcall(vim.api.nvim_set_hl, 0, name, attrs)
			end
		end
	end

	state.dimmed = true
end

local function restore()
	if not state.dimmed or not state.originals then
		return
	end

	for name, raw in pairs(state.originals) do
		if raw.link then
			pcall(vim.api.nvim_set_hl, 0, name, { link = raw.link })
		else
			pcall(vim.api.nvim_set_hl, 0, name, without_default(raw))
		end
	end

	state.originals = nil
	state.dimmed = false
end

function Module.setup(opts)
	state.config = vim.tbl_deep_extend("force", defaults, opts or {})

	local group = vim.api.nvim_create_augroup("focus-dim", { clear = true })

	vim.api.nvim_create_autocmd("FocusLost", {
		group = group,
		desc = "Darken the UI while Neovim is unfocused",
		callback = function()
			if not state.dimmed then
				dim()
			end
		end,
	})

	vim.api.nvim_create_autocmd("FocusGained", {
		group = group,
		desc = "Restore colors when Neovim regains focus",
		callback = restore,
	})

	-- If the theme is reloaded while unfocused (matugen hot reload), capture the
	-- new colors and dim them again instead of restoring stale ones later.
	local function redim()
		if state.dimmed then
			dim()
		end
	end

	vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = redim })
	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "ColorschemeApplied",
		callback = redim,
	})
end

return Module
