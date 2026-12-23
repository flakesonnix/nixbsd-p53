{
  grim,
  slurp,
  writeShellScriptBin,
}:

# p53 dwl-screenshot (niri-keybinds.nix), BSD date without %N.
writeShellScriptBin "dwl-screenshot" ''
  PATH=${grim}/bin:${slurp}/bin:$PATH
  directory="$HOME/Pictures/Screenshots"
  mkdir -p "$directory"
  destination="$directory/Screenshot from $(date '+%Y-%m-%d %H-%M-%S').png"
  if [ "''${1:-area}" = screen ]; then
    grim "$destination"
  else
    geometry=$(slurp)
    [ -n "$geometry" ] && grim -g "$geometry" "$destination"
  fi
''
