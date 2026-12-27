-- Icons take the colour of the file name (theme.toml, [filetype]) instead of
-- their own, so one colour means one kind of file.
function Entity:icon()
	local icon = th.icon:match(self._file, { hovered = self._file.is_hovered })
	return icon and icon.text .. " " or ""
end
