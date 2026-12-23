{
  lib,
  stdenvNoCC,
  dwlScroll,
  dwlb,
  swaybg,
  mako,
  pipewire,
  wireplumber,
  dbus,
  python3,
  wallpaper ? "/home/lucy/Pictures/wallpaper.webp",
}:

# TTY start + session background services (replacement for SDDM/systemd-user).
stdenvNoCC.mkDerivation {
  pname = "dwl-session";
  version = "1";

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/libexec"

    # Status-Metriken (stdlib-only Python, sysctl-basiert)
    cp ${./status-freebsd.py} "$out/libexec/status-freebsd.py"
    substituteInPlace "$out/libexec/status-freebsd.py" \
      --replace-fail '#!/usr/local/bin/env python3' '#!${lib.getExe python3}'

    cp ${./session-start.sh} "$out/libexec/dwl-session-start"
    substituteInPlace "$out/libexec/dwl-session-start" \
      --replace-fail '@WALLPAPER@' '${wallpaper}' \
      --replace-fail '@SWAYBG@' '${lib.getExe swaybg}' \
      --replace-fail '@MAKO@' '${lib.getExe mako}' \
      --replace-fail '@STATUS_BIN@' "$out/libexec/status-freebsd.py --dwlb ${lib.getExe dwlb}" \
      --replace-fail '@DWLB@' '${lib.getExe dwlb}'
    chmod 555 "$out/libexec/dwl-session-start" "$out/libexec/status-freebsd.py"

    cp ${./launch.sh} "$out/bin/dwl-launch"
    substituteInPlace "$out/bin/dwl-launch" \
      --replace-fail '@DBUS_LAUNCH@' '${lib.getExe' dbus "dbus-launch"}' \
      --replace-fail '@PIPEWIRE@' '${lib.getExe pipewire}' \
      --replace-fail '@WIREPLUMBER@' '${lib.getExe wireplumber}' \
      --replace-fail '@DWL_SCROLL@' '${lib.getExe dwlScroll}' \
      --replace-fail '@SESSION_START@' "$out/libexec/dwl-session-start"
    chmod 555 "$out/bin/dwl-launch"
    runHook postInstall
  '';

  meta = {
    description = "dwl-scroll TTY launch + session startup (NixBSD/FreeBSD)";
    mainProgram = "dwl-launch";
    platforms = lib.platforms.unix;
  };
}
