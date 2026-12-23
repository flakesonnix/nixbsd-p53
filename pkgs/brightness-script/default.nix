{ writeShellScriptBin }:

# No brightnessctl in nixpkgs FreeBSD (sysfs): brightnessctl if present,
# otherwise /dev/backlight ±10 %. Errors are swallowed (media keys).
writeShellScriptBin "dwl-brightness" ''
  case "''${1:-}" in up|down) ;; *) exit 0 ;; esac
  if command -v brightnessctl >/dev/null 2>&1; then
    if [ "$1" = up ]; then brightnessctl --class=backlight set '+10%'; else brightnessctl --class=backlight set '10%-'; fi
    exit 0
  fi
  for bl in /dev/backlight /sys/class/backlight/intel_backlight; do
    [ -e "$bl/brightness" ] || continue
    max=$(cat "$bl/max_brightness" 2>/dev/null) && cur=$(cat "$bl/brightness" 2>/dev/null) || continue
    step=$((max / 10)); [ "$step" -ge 1 ] || step=1
    if [ "$1" = up ]; then new=$((cur + step)); else new=$((cur - step)); fi
    [ "$new" -gt "$max" ] && new=$max
    min=$((max / 20)); [ "$min" -ge 1 ] || min=1
    [ "$new" -lt "$min" ] && new=$min
    echo "$new" > "$bl/brightness" 2>/dev/null && exit 0
  done
  exit 0
''
