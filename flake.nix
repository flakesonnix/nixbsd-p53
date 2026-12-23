{
  description = "NixBSD setup for the ThinkPad P53 (Intel, dwl-scroll desktop)";

  # Gleicher Pin wie dotfiles/nixbsd — nixbsd bringt sein nixpkgs mit,
  # NICHT an den Haupt-flake-NixOS-Input koppeln.
  inputs.nixbsd.url = "github:nix-community/nixbsd/8cf417b68b3426f6f4a3fcafdaf2fa3dfde0195d";

  outputs =
    { nixbsd, ... }:
    let
      # Full desktop configuration (p53, dwl). Evaluable cross from Linux,
      # a full image build of the Meson packages needs a FreeBSD-native
      # rebuild (no FreeBSD emulator for cross, see README).
      fullSystem = nixbsd.lib.nixbsdSystem {
        modules = [ ./configuration.nix ];
      };
      # Console variant (like dotfiles/nixbsd): cross-buildable from Linux
      # Bootstrap-Image zum Testen, Desktop kommt per nativem Rebuild dazu.
      consoleSystem = fullSystem.extendModules {
        modules = [
          {
            lucy.dwlScroll.enable = nixbsd.inputs.nixpkgs.lib.mkForce false;
            boot.kernelModules = nixbsd.inputs.nixpkgs.lib.mkForce [ ];
          }
        ];
      };
      asLinuxBuild =
        sys:
        sys.extendModules {
          modules = [ { nixpkgs.buildPlatform = "x86_64-linux"; } ];
        };
      fullLinux = asLinuxBuild fullSystem;
      consoleLinux = asLinuxBuild consoleSystem;
      # Build-platform packages (Linux) only for checks/formatter.
      pkgs = consoleLinux.pkgs.pkgsBuildBuild;

      # Check derivations (asserts on the evaluated config) — also exposed as
      # Hydra-Jobs exponiert (s. hydraJobs unten).
      configurationCheck =
        let
          config = fullLinux.config;
        in
        assert config.nixpkgs.hostPlatform.system == "x86_64-freebsd";
        assert config.nixpkgs.buildPlatform.system == "x86_64-linux";
        assert config.boot.loader.stand-freebsd.enable;
        assert config.fileSystems."/".fsType == "ufs";
        assert config.fileSystems."/boot".fsType == "msdosfs";
        assert config.users.mutableUsers;
        assert config.users.users.root.initialHashedPassword == "";
        assert config.users.users.lucy.initialHashedPassword == "!";
        assert !(config.users.users ? bestie);
        assert !config.services.openssh.enable;
        assert !config.services.xserver.enable;
        assert builtins.elem "i915kms" config.boot.kernelModules;
        assert config.hardware.opengl.enable;
        assert config.init.services ? seatd;
        assert !config.services.dbus.enable;
        assert config.lucy.dwlScroll.enable;
        assert builtins.elem "seat" config.users.users.lucy.extraGroups;
        assert config.virtualisation.vmVariant.fileSystems."/boot".device == "/dev/msdosfs/ESP";
        assert config.virtualisation.vmVariant.virtualisation.useEFIBoot;
        assert !config.virtualisation.vmVariant.virtualisation.netMountNixStore;
        assert !config.virtualisation.vmVariant.virtualisation.netMountBoot;
        assert config.virtualisation.vmVariant.virtualisation.diskImage != null;
        pkgs.runCommand "nixbsd-p53-configuration-check" { } ''
          touch "$out"
        '';

      consoleCheck =
        let
          config = consoleLinux.config;
        in
        assert config.nixpkgs.hostPlatform.system == "x86_64-freebsd";
        assert !config.lucy.dwlScroll.enable;
        assert config.fileSystems."/".fsType == "ufs";
        assert config.virtualisation.vmVariant.virtualisation.useEFIBoot;
        pkgs.runCommand "nixbsd-p53-console-configuration-check" { } ''
          touch "$out"
        '';
    in
    {
      nixosConfigurations.p53 = fullSystem;
      nixosConfigurations.p53-console = consoleSystem;

      packages.x86_64-linux = {
        # Bootstrap image/VM (console) — buildable from Linux like dotfiles/nixbsd.
        default = consoleLinux.config.system.build.systemImage;
        image = consoleLinux.config.system.build.systemImage;
        vm = consoleLinux.config.system.build.vm;
        console-image = consoleLinux.config.system.build.systemImage;
        # Cross derivations (x86_64-freebsd) — building can take long and
        # fail on exe_wrapper packages (see README):
        dwl-scroll = fullLinux.pkgs.callPackage ./pkgs/dwl-scroll {
          brightnessScript = fullLinux.pkgs.callPackage ./pkgs/brightness-script { };
          screenshotScript = fullLinux.pkgs.callPackage ./pkgs/screenshot-script { };
        };
        st-wayland = fullLinux.pkgs.callPackage ./pkgs/st-wayland { };
      };

      # Jobs for Hydra (~/Documents/hydra-p53): the flake jobset reads this output.
      hydraJobs = {
        dwl-scroll = fullLinux.pkgs.callPackage ./pkgs/dwl-scroll {
          brightnessScript = fullLinux.pkgs.callPackage ./pkgs/brightness-script { };
          screenshotScript = fullLinux.pkgs.callPackage ./pkgs/screenshot-script { };
        };
        st-wayland = fullLinux.pkgs.callPackage ./pkgs/st-wayland { };
        checks-configuration = configurationCheck;
        checks-console-configuration = consoleCheck;
        console-image = consoleLinux.config.system.build.systemImage;
      };

      apps.x86_64-linux.default = {
        type = "app";
        program = "${consoleLinux.config.system.build.vm}/bin/run-${consoleLinux.config.system.name}-vm";
        meta.description = "Run the isolated NixBSD P53 console test VM";
      };

      checks.x86_64-linux = {
        configuration = configurationCheck;
        console-configuration = consoleCheck;
      };

      formatter.x86_64-linux = pkgs.writeShellApplication {
        name = "format-nixbsd-p53";
        runtimeInputs = [ pkgs.nixfmt ];
        text = ''
          exec nixfmt "$@" \
            flake.nix \
            configuration.nix \
            modules/dwl-scroll.nix \
            pkgs/dwl-scroll/default.nix \
            pkgs/dwl-session/default.nix \
            pkgs/brightness-script/default.nix \
            pkgs/screenshot-script/default.nix \
            pkgs/st-wayland/default.nix
        '';
      };
    };
}
