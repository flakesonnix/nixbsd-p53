{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  patch,
  wayland-scanner,
  wlroots,
  wayland,
  wayland-protocols,
  libxkbcommon,
  libinput,
  pixman,
  libdrm,
  cairo,
  pango,
  glib,
  json-glib,
  libsfdo,
  gdk-pixbuf,
  librsvg,
  papirus-icon-theme,
  foot,
  fuzzel,
  swaylock,
  playerctl,
  wireplumber,
  wlopm,
  pwvucontrol,
  brightnessScript,
  screenshotScript,
  configH ? ./config.h,
  enableXWayland ? false,
}:

# dwl-scroll = upstream dwl 0.9 (Codeberg) + Patches aus ~/Documents/dwl-freebsd
# (identical to dotfiles pkgs/dwl-scroll, version pinned there). Deliberately no
# pkgs.dwl override: nixpkgs dwl is 0.8/wlroots_0_19, we need 0.9/0.20.
stdenv.mkDerivation (finalAttrs: {
  pname = "dwl-scroll";
  version = "0.9-scroll1";

  src = fetchurl {
    url = "https://codeberg.org/dwl/dwl/archive/v0.9.tar.gz";
    hash = "sha256-Y1wcNSwy8uades+VBT7WF46GFLUUhfIhuueCVbC/Pj0=";
  };

  patches = [
    ./patches/0001-scrolling-layout.patch
    ./patches/0002-management-and-wheel.patch
    ./patches/0003-builtin-launcher.patch
    ./patches/0004-discord-rpc.patch
    ./patches/0005-borderless-rules.patch
  ];
  patchFlags = [
    "-p1"
    "--fuzz=0"
  ];

  postPatch = ''
    cp ${configH} config.h
    substituteInPlace config.h \
      --replace-fail '@TERMINAL@' '${lib.getExe foot}' \
      --replace-fail '@LAUNCHER@' '${lib.getExe fuzzel}' \
      --replace-fail '@LOCKER@' '${lib.getExe swaylock}' \
      --replace-fail '@WPCTL@' '${lib.getExe' wireplumber "wpctl"}' \
      --replace-fail '@PLAYERCTL@' '${lib.getExe playerctl}' \
      --replace-fail '@PWVUCONTROL@' '${lib.getExe pwvucontrol}' \
      --replace-fail '@WLOPM@' '${lib.getExe wlopm}' \
      --replace-fail '@BRIGHTNESS@' '${lib.getExe brightnessScript}' \
      --replace-fail '@SCREENSHOT@' '${lib.getExe screenshotScript}'
    cp ${./src-extra/launcher.c} launcher.c
    cp ${./src-extra/launcher-model.c} launcher-model.c
    cp ${./src-extra/launcher-icons.c} launcher-icons.c
    cp ${./src-extra/discord-rpc.c} discord-rpc.c
    # FreeBSD: Launcher-Helper per KERN_PROC_PATHNAME statt /proc/self/exe
    patch -p1 --fuzz=0 < ${./patches/0006-freebsd-launcher-exe.patch}
    substituteInPlace launcher-icons.c \
      --replace-fail '@launcherIconPath@' '${papirus-icon-theme}/share/icons'
  '';

  nativeBuildInputs = [
    pkg-config
    patch
    wayland-scanner
  ];

  buildInputs = [
    wlroots
    wayland
    wayland-protocols
    libxkbcommon
    libinput
    pixman
    libdrm
    cairo
    pango
    glib
    json-glib
    libsfdo
    gdk-pixbuf
    librsvg
  ];

  outputs = [
    "out"
    "man"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  makeFlags = [
    "PKG_CONFIG=${stdenv.cc.targetPrefix}pkg-config"
    "WAYLAND_SCANNER=wayland-scanner"
    "VERSION=0.9-scroll1"
    "PREFIX=$(out)"
    "MANDIR=$(man)/share/man"
  ]
  ++ lib.optionals enableXWayland [
    ''XWAYLAND="-DXWAYLAND"''
    ''XLIBS="xcb xcb-icccm"''
  ];

  # C-Tests wie im NixOS-Build (dotfiles checkPhase). Cross (Linux→FreeBSD)
  # cannot run cross, therefore native only.
  doCheck = stdenv.hostPlatform == stdenv.buildPlatform;
  checkPhase = ''
    runHook preCheck
    $CC -std=c11 -Wall -Wextra -Werror -I. ${./src-extra/tests.c} \
      $(pkg-config --cflags --libs wayland-server) -lm -o scroll-test
    ./scroll-test
    $CC -std=c11 -Wall -Wextra -Werror -I. ${./src-extra/launcher-tests.c} \
      $(pkg-config --cflags --libs gio-unix-2.0) -o launcher-test
    ./launcher-test
    $CC -std=c11 -Wall -Wextra -Werror -I. ${./src-extra/launcher-icons-tests.c} \
      $(pkg-config --cflags --libs cairo gio-2.0 libsfdo-icon libsfdo-basedir gdk-pixbuf-2.0 librsvg-2.0) \
      -o launcher-icons-test
    ./launcher-icons-test
    $CC -std=c11 -Wall -Wextra -Werror -I. ${./src-extra/discord-rpc-tests.c} \
      $(pkg-config --cflags --libs wayland-server gio-unix-2.0 json-glib-1.0) -o discord-rpc-test
    ./discord-rpc-test
    runHook postCheck
  '';

  postInstall = ''
    mv "$out/bin/dwl" "$out/bin/dwl-scroll"
    mv "$man/share/man/man1/dwl.1" "$man/share/man/man1/dwl-scroll.1"
    rm -f "$out/share/wayland-sessions/dwl.desktop"
    mkdir -p "$out/share/wayland-sessions"
    cat > "$out/share/wayland-sessions/dwl-scroll.desktop" <<EOF
    [Desktop Entry]
    Name=dwl-scroll
    Comment=Upstream dwl with persistent scrolling columns
    Exec=$out/bin/dwl-scroll
    Type=Application
    DesktopNames=dwl-scroll
    EOF
  '';

  meta = {
    description = "Upstream dwl 0.9 with persistent scrolling columns (p53 config)";
    homepage = "https://codeberg.org/dwl/dwl";
    license = lib.licenses.gpl3Only;
    mainProgram = "dwl-scroll";
    platforms = lib.platforms.linux ++ lib.platforms.freebsd;
  };
})
