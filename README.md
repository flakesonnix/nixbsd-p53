# NixBSD setup for the ThinkPad P53 (with dwl-scroll desktop)

Standalone flake in `~/Documents/nixbsd-p53/` — above `dotfiles`.
It builds on the bootstrap in `dotfiles/nixbsd/` (same pinned
`nix-community/nixbsd` input, same lockfile) and supersedes it for
desktop use: Intel GPU, seatd, dwl-scroll session, fonts, session scripts.
The Linux setup in `dotfiles/` (NixOS/p53) stays untouched; do not touch
the NixOS SSD.

## What is configured

| Area | Setting |
|---|---|
| Host | `p53-nixbsd`, `x86_64-freebsd`, stateVersion 26.11, TZ Europe/Berlin |
| GPU | Intel UHD 630: `i915kms` loaded early in the loader (`boot.kernelModules`), `drm-kmod`+firmware via `hardware.opengl` |
| NVIDIA Quadro T1000 | **disabled** — FreeBSD Wayland driver unreliable; Intel drives internal + external ports alone |
| Seat/session | seatd as init service (group `seat`, lucy in it), **no** system dbus/polkit (breaks cross-eval, see `modules/dwl-scroll.nix`) |
| Desktop | `lucy.dwlScroll.enable = true`: dwl-scroll 0.9 (p53 config from `~/Documents/dwl-freebsd`), dwlb, foot, fuzzel, swaylock, swaybg, grim/slurp, mako, playerctl, wlopm, libnotify, pipewire/wireplumber, pwvucontrol, Papirus |
| Start | TTY login as `lucy`, then `dwl-launch` (sets XDG_RUNTIME_DIR, starts session bus+PipeWire, `dwl-scroll -s session-start`) |
| Fonts | Iosevka + Symbols Nerd Font Mono (`fonts.packages`) |
| User | `lucy` (wheel), root/lucy passwords are set interactively on first boot — never put them in the flake |

Two configurations:

- `nixosConfigurations.p53` — full desktop configuration.
- `nixosConfigurations.p53-console` — console bootstrap without desktop
  (like `dotfiles/nixbsd`), cross-buildable from Linux.

## Filesystems: Btrfs on FreeBSD?

**No — native Btrfs does not exist on FreeBSD.** The FreeBSD kernel has
no Btrfs, and the UEFI loader cannot read Btrfs (so a Btrfs root is
impossible). At most there are experimental FUSE Btrfs drivers for data
access — nothing for the root filesystem, not suitable for beginners.

FreeBSD's answer to Btrfs is **ZFS**: snapshots, compression, checksums,
copy-on-write, storage pools — the Btrfs workflow (snapper/btrbk) has its
equivalent (`zfs-auto-snapshot`, `sanoid`/`syncoid` in the ports).
NixBSD can do ZFS declaratively (`boot.zfs`, `fileSystems` with
`fsType = "zfs"`, auto-snapshots), but:

- The standard path here stays **UFS** (`/dev/gpt/nixos`), because the
  image builder + all checks cover exactly that and it is tested.
- A ZFS root means: create the pool beforehand by hand (installer/USB:
  `zpool create zroot …`), then enable the commented block in
  `configuration.nix`. The image from the flake is UFS —
  a ZFS root does not come from the qcow2 image.

Recommendation: test the UFS image first; if you like it, install a ZFS
root manually (snapshots then work like you are used to from Linux).

## Disk safety (important!)

- Target SSD: **Samsung 970 EVO Plus 2 TB** (Linux/NixOS SSD, last seen
  as `/dev/nvme0n1` — numbers can change!).
- **Samsung 990 PRO 2 TB contains the active NixOS — do not write to it.**
- This flake partitions/formats nothing itself. Do not unleash scripts
  with guessed device names (`nda0`/`nvd0`) on disks.
- Re-identify disks by model + serial before every installation.
  Keep the NixBSD EFI partition separate from the NixOS EFI partition.
  Disconnect the NixOS SSD during installation if practical.

## Build & test (from NixOS)

```sh
cd ~/Documents/nixbsd-p53
nix flake check --impure          # asserts + eval of all outputs
nix build .#image --out-link result-image --max-jobs 4 --cores 3   # console image (cross)
nix run .#                              # test the console VM (keep state in /tmp!)
```

`--impure` is needed on this Nix version (pure eval fails on the pinned
nixpkgs `pkgs.path` — same behavior in the baseline flake in
`dotfiles/nixbsd`). A first cross-build of the console closure can take
hours; upstream `base.vmClosureInfo` + cache can help.

Note: the image is **not** the desktop configuration.
The desktop is built natively **on** NixBSD (see below) — cross from
Linux fails on Meson packages with `exe_wrapper` (glib/gobject-introspection
among others run target binaries at build time; there is no FreeBSD
emulator). The `mesonEmulatorHook = no-op` overlay in
`configuration.nix` at least keeps evaluation alive.

## Enable the desktop natively on NixBSD

After first boot of the console installation (passwords set, logged in
as lucy):

```sh
# Bring the flake onto the machine (USB/Git/clone into /home/lucy)
cd nixbsd-p53
nix build .#nixosConfigurations.p53.config.system.build.toplevel
# Activate as upstream does (see nixbsd docs on installBootLoader/switch):
# boot the result via the bootloader generation or run the activation
# script in the toplevel — do not transfer Linux commands here.
```

Then log in at the TTY and start `dwl-launch`. `Super+Shift+E` exits dwl.
Bindings: `docs/KEYBINDS.md` in `../dwl-freebsd/` (p53 preset, compiled
in identically here).

## Hydra

The jobset spec lives as `hydra/jobsets.json` in this repo (declarative
Hydra projects read it as their `.jobsets` input). Built are the outputs
under `hydraJobs` (dwl-scroll, st-wayland, config checks, console image).
Server setup, LDAP login and creating the declarative project:
`../hydra-p53/` (there `scripts/create-jobset.py`).

## Known pitfalls

- **Tier-B packages** (foot, fuzzel, swaylock, mako, grim, slurp, wlopm,
  wireplumber, pwvucontrol, papirus-icon-theme): nixpkgs metadata says
  Linux-only, `allowUnsupportedSystem = true` lets them through. If one
  fails in the native build, drop exactly that line in
  `modules/dwl-scroll.nix` — `dwl-scroll` itself only needs the Tier-A
  deps (the wlroots closure is verified for FreeBSD metadata-wise).
- **AX200 Wi-Fi**: not validated (Ethernet first; iwlwifi firmware is
  not part of this config — check `pkgs.freebsd`… firmware status).
- **Suspend/lid**: to be arranged via devd/acpiconf yourself, not included.
- **Brightness**: no brightnessctl in nixpkgs FreeBSD → `dwl-brightness`
  (package `brightness-script`) tries `/dev/backlight`.

## Related projects

- `../dwl-freebsd/` — shell build of the same dwl-scroll (patches + configs
  copied here; mirror changes there = copy here).
- `../hydra-p53/` — Hydra CI + LDAP login for this flake's jobs.
- `../../Documents/dotfiles/nixbsd/` — original console bootstrap
  (unchanged; this flake supersedes it for desktop).
- Upstream: https://github.com/nix-community/nixbsd (pin see flake.nix)
