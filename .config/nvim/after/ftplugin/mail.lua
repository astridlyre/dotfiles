local options = {
	textwidth   = 0, -- no hard wrapping (overrides the built-in 72)
	wrap        = true, -- wrap long lines visually
	linebreak   = true, -- break at word boundaries, not mid-word
	breakindent = true, -- keep wrapped lines aligned with their indent (nice for lists/quotes)
}

for name, value in pairs(options) do
	vim.opt_local[name] = value
end

vim.opt_local.formatoptions:remove("t") -- stop auto-wrap while typing
