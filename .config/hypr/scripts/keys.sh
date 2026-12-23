#!/bin/bash
# List the keyboard shortcuts in rofi. Hyprland's come from the running config: every
# bind with a description is shown. In a description, "x y :: text" shows "x y" as the
# key, for one line that stands for several binds.
hyprland_keys() {
	hyprctl binds -j | jq -r '
		def mods: [[64, "SUPER"], [4, "CTRL"], [8, "ALT"], [1, "SHIFT"]] as $names
			| . as $mask | [$names[] | select(($mask / .[0] | floor) % 2 == 1) | .[1]];
		def pretty: {comma: ",", period: ".", grave: "`", slash: "/", Return: "Enter"}[.] // .;
		.[] | select(.has_description)
		| (.description | split(" :: ")) as $parts
		| ((.modmask | mods) + [if ($parts | length) > 1 then $parts[0] else (.key | pretty) end] | join("+"))
			+ "\t" + $parts[-1]'
}

terminal_keys() {
	cat <<-'EOF'
		CTRL+SHIFT+H	Terminal: scrollback in Neovim
		CTRL+SHIFT+G	Terminal: last command's output in Neovim
		CTRL+SHIFT+Z / X	Terminal: jump to the previous / next prompt
		CTRL+SHIFT+O	Terminal: open a link by its label
	EOF
}

{ hyprland_keys; terminal_keys; } |
	awk -F'\t' '{ printf "%-20s  %s\n", $1, $2 }' |
	rofi-only -dmenu -i -no-custom -p keys -theme-str 'listview { lines: 20; }' >/dev/null
exit 0
