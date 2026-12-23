#!/bin/sh
# Run by dunst for every notification: remember which app it came from, so that
# SUPER+SHIFT+. in hyprland.lua can go there.
case "$DUNST_STACK_TAG" in
volume | brightness) exit ;;
esac
printf '%s\n' "${DUNST_DESKTOP_ENTRY:-$DUNST_APP_NAME}" >"$XDG_RUNTIME_DIR/last-notifier"
