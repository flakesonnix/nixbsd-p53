#!/bin/sh
# Replacement for the systemd user services (dotfiles dwl-scroll.nix).
# Runs via dwl -s after socket creation; last line MUST be exec dwlb:
# dwlb's stdin is dwl's status pipe. Background jobs die with the
# socket/dwl (no systemd teardown).
set -u

if [ -f "@WALLPAPER@" ]; then
  @SWAYBG@ --mode fill --image "@WALLPAPER@" >/dev/null 2>&1 &
fi
@MAKO@ >/dev/null 2>&1 &
@STATUS_BIN@ >/dev/null 2>&1 &

# Farben = p53-Palette (root 181825, focus c69bff, border 45475a, urgent f38ba8)
exec @DWLB@ -no-ipc -no-status-commands \
  -font "Iosevka,Symbols Nerd Font Mono:size=10" -vertical-padding 4 \
  -active-fg-color 181825 -active-bg-color c69bff \
  -occupied-fg-color c69bff -occupied-bg-color 45475a \
  -inactive-fg-color c69bff -inactive-bg-color 181825 \
  -urgent-fg-color 181825 -urgent-bg-color f38ba8 \
  -middle-bg-color 181825 -middle-bg-color-selected 181825 \
  -no-active-color-title "$@"
