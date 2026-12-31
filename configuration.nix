{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./modules/dwl-scroll.nix ];

  nixpkgs.hostPlatform = "x86_64-freebsd";
  # Desktop packages (foot/fuzzel/swaylock/…) are still listed as
  # Linux-only in nixpkgs metadata, but will presumably build on FreeBSD
  # (Meson/Wayland). Without this switch even evaluation aborts.
  nixpkgs.config.allowUnsupportedSystem = true;
  # mesonEmulatorHook wirft beim Cross-Eval von Linux ("Don't know how to
  # run x86_64-unknown-freebsd executables") and thus blocks EVERY
  # Meson derivation in the desktop closure. No-op replacement: eval works, packages
  # that run target binaries at build time (exe_wrapper, e.g. glib/
  # gobject-introspection), scheitern erst im Build — Desktop-Closure
  # therefore build natively on FreeBSD (see README). The console variant
  # (p53-console) contains no Meson packages and is unaffected.
  nixpkgs.overlays = [
    (final: prev: {
      # NOTE: makeSetupHook needs a script PATH — an inline string is
      # spliced into buildCommand verbatim (`cp :` + newline), which
      # fails every consumer drv at build time. Materialise via writeText.
      mesonEmulatorHook = prev.makeSetupHook { name = "mesonEmulatorHook"; } (
        prev.writeText "meson-emulator-hook.sh" ":\n"
      );
    })
  ];
  system.stateVersion = "26.11";
  networking.hostName = "p53-nixbsd";
  networking.dhcpcd.wait = "background";
  environment.etc.localtime.source = "${pkgs.tzdata}/share/zoneinfo/Europe/Berlin";

  # TTY keyboard: FreeBSD default (us). For de: uncomment the line.
  # freebsd.rc.conf.keymap = "de";

  boot.loader.stand-freebsd.enable = true;

  # ThinkPad P53, Intel UHD 630: load DRM-KMS early in the loader.
  # drm-kmod + firmware come via hardware.opengl (dwl module, see modules/).
  # NVIDIA Quadro T1000: disabled (FreeBSD Wayland driver unreliable),
  # the Intel GPU renders and drives internal/external ports alone.
  boot.kernelModules = [ "i915kms" ];
  nixpkgs.config.allowUnfreePredicate =
    pkg: ((pkg.meta or { }).sourceProvenance or [ ]) == [ lib.sourceTypes.binaryFirmware ];

  # Proven path (image build + VM checks): UFS root on a GPT partition.
  fileSystems."/" = {
    device = "/dev/gpt/nixos";
    fsType = "ufs";
  };
  fileSystems."/boot" = {
    device = "/dev/msdosfs/ESP";
    fsType = "msdosfs";
  };

  # Alternative ZFS (FreeBSD's equivalent to Btrfs — Btrfs itself does not
  # exist natively, see README § Filesystems). For manual installation:
  # Pool vorher per Installer/USB erstellen (zpool create zroot …),
  # dann UFS-Block oben ersetzen durch:
  # fileSystems."/" = {
  #   device = "zroot/ROOT/default";
  #   fsType = "zfs";
  # };
  # boot.zfs.devNodes = "/dev/gpt";
  # services.zfs.autoSnapshot.enable = true;  # Snapshots wie btrfs-Workflow

  # Console bootstrap like in dotfiles/nixbsd: set passwords interactively
  # on first boot, SSH stays off until the desktop runs.
  users.mutableUsers = true;
  users.users.root.initialHashedPassword = "";
  users.users.lucy = {
    isNormalUser = true;
    extraGroups = [ "wheel" ]; # "seat" kommt aus dem dwl-Modul
    initialHashedPassword = "!";
  };
  services.openssh.enable = false;

  # Desktop (p53-Profil): dwl-scroll, seatd, dbus, Fonts, Sitzungs-Skripte.
  # Details + Paketlisten: modules/dwl-scroll.nix
  lucy.dwlScroll.enable = true;

  environment.systemPackages = with pkgs; [
    git
    vim
    htop
    hyfetch
  ];
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  # Nix' own functional tests fail in cross builds (CI: 'build' test,
  # 1/214) and block the whole image closure. The nix in the system
  # closure is a tool, not the product under test here.
  nix.package = pkgs.nix.overrideAttrs (_: { doCheck = false; });
  nixbsd.enableExtraSubstituters = false;

  virtualisation.vmVariant.virtualisation = {
    diskImage = "./${config.system.name}.qcow2";
    memorySize = 4096;
    cores = 4;
    rootSize = "32g";
    bootPartition = "/dev/msdosfs/ESP";
  };
}
