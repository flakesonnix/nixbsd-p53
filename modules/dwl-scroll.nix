{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.lucy.dwlScroll;

  brightnessScript = pkgs.callPackage ../pkgs/brightness-script { };
  screenshotScript = pkgs.callPackage ../pkgs/screenshot-script { };

  # Terminal per Option austauschbar (Default foot; Alternative: st-wayland
  # from ../pkgs/st-wayland, see README). The derivation's foot arg is
  # overridden with cfg.terminal for this.
  dwlScroll = pkgs.callPackage ../pkgs/dwl-scroll {
    foot = cfg.terminal;
    inherit brightnessScript screenshotScript;
  };

  dwlSession = pkgs.callPackage ../pkgs/dwl-session {
    inherit dwlScroll;
    wallpaper = cfg.wallpaper;
  };
in
{
  options.lucy.dwlScroll = {
    enable = lib.mkEnableOption "dwl-scroll Wayland session on NixBSD (p53 config)";

    user = lib.mkOption {
      type = lib.types.str;
      default = "lucy";
      description = "User that gets the seat group and runs dwl-launch from the TTY.";
    };

    terminal = lib.mkOption {
      type = lib.types.package;
      default = pkgs.foot;
      defaultText = lib.literalExpression "pkgs.foot";
      description = ''
        Terminal binary baked into dwl's Super+Return binding.
        Alternative: pkgs.callPackage ../pkgs/st-wayland { } from the flake.
      '';
    };

    wallpaper = lib.mkOption {
      type = lib.types.str;
      default = "/home/lucy/Pictures/wallpaper.webp";
      description = ''
        Image shown by swaybg at session start (runtime file in $HOME,
        not copied into the Nix store). Missing file = plain root color.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    # DRM/KMS (Intel i915 on the p53) + seat management instead of logind
    hardware.opengl.enable = lib.mkDefault true;
    # services.seatd from nixbsd is broken in the pin (sdnotify-wrapper removed):
    # define seatd directly as an init service + seat group instead.
    users.groups.seat = { };
    init.services.seatd = {
      description = "Seat management daemon";
      dependencies = [ "DAEMON" ];
      startType = "foreground";
      startCommand = [ "${pkgs.seatd.bin}/bin/seatd" ];
    };
    # No services.dbus (system bus): its etc/dbus-1 generation
    # (makeDBusConf/IFD with the FreeBSD dbus-daemon) breaks cross-eval.
    # dwl-launch starts the session bus via dbus-launch — enough for
    # launcher activation/notifications; system bus only for polkit/portals.
    # security.polkit: pkgs.polkit is Linux-only in the pin — also off.

    users.users.${cfg.user}.extraGroups = [ "seat" ];

    fonts.packages = with pkgs; [
      iosevka
      nerd-fonts.symbols-only
    ];

    environment.systemPackages = [
      dwlScroll
      dwlSession
      pkgs.dwlb
      pkgs.seatd
    ]
    ++ (with pkgs; [
      # Tier B (meta.platforms Linux only, presumably build on FreeBSD;
      # on build failure drop individual packages here, see README):
      foot
      fuzzel
      swaylock
      mako
      grim
      slurp
      wlopm
      wireplumber
      pwvucontrol
      papirus-icon-theme
      # Tier A (meta.platforms contains x86_64-freebsd):
      pkgs.swaybg
      pkgs.playerctl
      pkgs.libnotify
      pkgs.pipewire
    ]);
  };
}
