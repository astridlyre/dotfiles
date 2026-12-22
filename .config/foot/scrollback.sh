#!/bin/sh
# Open text piped from foot in a floating Neovim. See [key-bindings] in foot.ini.
# usage: scrollback.sh top|bottom    (where to put the cursor)
file=$(mktemp "$XDG_RUNTIME_DIR/scrollback.XXXXXX") || exit 1
cat >"$file"

if ! [ -s "$file" ]; then
	rm -f "$file"
	notify-send -e -u low "No terminal output to show"
	exit
fi

# scrollback.vim deletes the file once it is loaded
exec ~/.config/hypr/scripts/term.sh --app-id=scrollback \
	nvim -n --cmd "let g:scrollback_pos = '$1'" -S ~/.config/foot/scrollback.vim "$file"
