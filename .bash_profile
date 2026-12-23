#
# ~/.bash_profile
#

[[ -f "$HOME/.bashrc" ]] && . "$HOME/.bashrc"

[[ "$TMUX" ]] && return 0

# exec: when Hyprland ends, log out instead of leaving a terminal open
[[ -z $DISPLAY ]] && [[ $XDG_VTNR -eq 1 ]] && exec start-hyprland
