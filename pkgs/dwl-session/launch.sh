#!/bin/sh
# Start dwl-scroll from the TTY (FreeBSD: seatd seat, no logind).
# Prerequisites: seatd running, lucy in group seat,
# i915kms geladen (boot.kernelModules), dwl-open via `dwl-launch`.
set -eu
export XDG_CURRENT_DESKTOP=dwl-scroll
export XDG_SESSION_TYPE=wayland
if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
  XDG_RUNTIME_DIR=/tmp/runtime-$(id -u)
fi
export XDG_RUNTIME_DIR
[ -d "$XDG_RUNTIME_DIR" ] || mkdir -p -m 700 "$XDG_RUNTIME_DIR"

# Hybrid GPU p53: default is Intel (card0). NVIDIA (Quadro T1000) does not
# work reliably under FreeBSD Wayland; set only if wanted:
# export WLR_DRM_DEVICES=/dev/dri/card1

if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v @DBUS_LAUNCH@ >/dev/null 2>&1; then
  eval "$(@DBUS_LAUNCH@ --sh-syntax)"
  export DBUS_SESSION_BUS_ADDRESS DBUS_SESSION_BUS_PID
fi
@PIPEWIRE@ >/dev/null 2>&1 &
@WIREPLUMBER@ >/dev/null 2>&1 &
exec @DWL_SCROLL@ -s @SESSION_START@
