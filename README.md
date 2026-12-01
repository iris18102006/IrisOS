# IrisOS Build

A custom Debian-based live/installable Linux distribution built with `live-build` (Debian Live), targeting `debian/trixie/amd64` (Debian 13).
 
## Overview


- **Base:** Debian 13 (trixie), amd64, with `contrib non-free non-free-firmware` enabled
- **Desktop:** GNOME Core (default) + i3 as a second session
- **Installer:** Calamares
- **Init system:** systemd
- **Image type:** iso-hybrid (BIOS + UEFI bootable)
- **Bootloaders:** syslinux (BIOS), grub-efi (UEFI)
- **Shell used for build:** fish

## Directory Structure
 
```
irisos-build/
├── auto/config                      # repeatable lb config invocation
├── config/
│   ├── binary, common, bootstrap    # live-build options
│   ├── bootloaders/splash.svg       # syslinux menu background
│   ├── package-lists/               # *.list.chroot (see below)
│   ├── hooks/normal/                # chroot hooks (os-release divert, plymouth, schemas, neofetch link)
│   └── includes.chroot/
│       ├── etc/                     # os-release, motd, issue, fastfetch, calamares, skel (bashrc, i3, polybar, rofi, picom, dunst)
│       └── usr/
│           ├── lib/os-release       # IrisOS 2.0 identity
│           └── share/               # backgrounds, plymouth theme, glib schema override, pixmaps + hicolor icons
├── screenshots/
├── CHANGELOG.md
└── README.md
```

## Package Lists
| File | Contents |
|---|---|
| `desktop.list.chroot` | NetworkManager, wireless-tools, wpasupplicant |
| `iris-core.list.chroot` | GNOME core, tweaks, fastfetch, gnome-terminal, geany, embedded tools (minicom, openocd, avrdude), Firefox ESR, LibreOffice, Calamares, Plymouth |
| `iris-i3.list.chroot` | i3, polybar, picom, rofi, dunst, feh, kitty, flameshot and friends |
| `live.list.chroot` | live-boot, live-config |
| `my.list.chroot` | syslinux-utils, libpam-systemd, Orchis theme, Bibata cursor, Papirus icons |
| `firmware.list.chroot` | firmware-linux, misc-nonfree, iwlwifi, realtek, amd-graphics |
| `kernel.list.chroot` | linux-image-amd64 |
| `dev-*.list.chroot` | dev tools split by area: archive, build, cli, containers, debug, editors, go, java, network, node, python, rust, sql, vcs |

## Theming

Configured via `config/includes.chroot/usr/share/glib-2.0/schemas/99_irisos.gschema.override`:

```ini
[org.gnome.desktop.interface]
color-scheme='prefer-dark'
gtk-theme='Orchis-Dark'
icon-theme='Papirus-Dark'
cursor-theme='Bibata-Modern-Classic'

[org.gnome.desktop.background]
picture-uri='file:///usr/share/backgrounds/irisos-default.jpeg'
picture-uri-dark='file:///usr/share/backgrounds/irisos-default.jpeg'
picture-options='zoom'

[org.gnome.shell]
favorite-apps=['firefox-esr.desktop', 'org.gnome.Terminal.desktop', 'geany.desktop', 'libreoffice-writer.desktop', 'org.gnome.Nautilus.desktop']
```

- **GTK theme:** Orchis-Dark (from `orchis-gtk-theme`, Debian's own build — verified via chroot, differs from Ubuntu's package)
- **Icon theme:** Papirus-Dark (from `papirus-icon-theme`; Tela was considered but is not packaged in Debian)
- **Accent color:** purple
- **Cursor theme:** Bibata-Modern-Classic (from `bibata-cursor-theme`; verified variants available: Modern-Amber, Modern-Classic, Modern-Ice, Original-Amber, Original-Classic, Original-Ice)

Schema overrides require compilation to take effect — handled by the `0200-compile-schemas.hook.chroot` hook, which runs `glib-compile-schemas /usr/share/glib-2.0/schemas/` during the chroot stage.

## Boot & Installer

### Plymouth (boot splash)
- Theme: `irisos` (custom), located at `config/includes.chroot/usr/share/plymouth/themes/irisos/`
- Files: `irisos.plymouth`, `irisos.script`, `logo.png` (transparent violet flower), `progress-bg.png`, `progress-fg.png`
- Violet background, logo scaled to the screen, fade-in + slow pulse, thin progress bar
- Activated via `0150-plymouth-theme.hook.chroot`, which runs `plymouth-set-default-theme -R irisos` during the chroot stage

### Calamares (installer)
- Branding directory: `config/includes.chroot/etc/calamares/branding/irisos/`
- `branding.desc`: `componentName: irisos`, product strings (IrisOS 2.0), project URLs, window 800x520, widget sidebar
- Sidebar colors: background `#161320`, text `#d5ccff`, selected `#7c6ff2`
- `logo.png` / `productIcon`: 256x256 transparent violet flower
- `welcome.png`: 1000x650 landscape (fits the 800x520 window)
- `show.qml`: simple violet slideshow shown while installing

### OS Identity
- `/usr/lib/os-release` reports `IrisOS 2.0 (trixie)` (`/etc/os-release` is Debian's symlink to it). Hook `0050-divert-os-release` diverts the file so `base-files` upgrades don't revert it
- `/etc/lsb-release`, `/etc/issue`, `/etc/issue.net`, `/etc/motd` set the login banners and version strings
- `LOGO=irisos` resolves to the icons in `/usr/share/icons/hicolor/*/apps/irisos.png` (shown in GNOME Settings > About)
- GDM login screen shows `/usr/share/pixmaps/irisos-logo.png`
- Live kernel cmdline sets `hostname=irisos` and `user-fullname=Iris`

## Build Configuration

### `config/binary` (key settings)
- `LB_IMAGE_TYPE="iso-hybrid"`
- `LB_BOOTLOADER_BIOS="syslinux"`, `LB_BOOTLOADER_EFI="grub-efi"`, `LB_BOOTLOADERS="syslinux grub-efi"`
- `LB_FIRMWARE_CHROOT="true"` (enabled to support WiFi/GPU firmware)
- `LB_DEBIAN_INSTALLER="none"` (Calamares used instead of debian-installer)
- `LB_COMPRESSION="xz"`

### `config/common` (key settings)
- `LB_MODE="debian"`, `LB_SYSTEM="live"`
- `LB_INITSYSTEM="systemd"`
- `LB_INITRAMFS="live-boot"`
- `LB_CACHE_STAGES="bootstrap"` (only bootstrap stage is cached between builds)

### `auto/config`
Wraps `lb config` with a fixed, repeatable set of flags so that `lb clean && lb config` never silently resets customizations:

```sh
#!/bin/sh
set -e
lb config noauto --architecture amd64 -b iso-hybrid --bootloaders "syslinux grub-efi" --debian-installer none --iso-application "IrisOS Live" --iso-volume "IrisOS bookworm" "$@"
```

**Note:** flag names depend on your installed live-build version. This project uses `-b`/`--binary-image` (singular) and a combined `--bootloaders "syslinux grub-efi"` flag — earlier attempts using `--binary-images` (plural) and separate `--bootloader-bios`/`--bootloader-efi` flags failed with "unrecognized option" on this version.

## Build Instructions

```fish
cd ~/irisos-build

# Full clean rebuild (safe — restores config via auto/config)
sudo lb clean
sudo lb config
sudo lb build
```

### Chroot inspection (manual apt/dpkg access)
The chroot has no network access or `/proc`, `/sys`, `/dev` by default when entered manually (outside of `lb build`'s own lifecycle). To manually run `apt-get`/`dpkg` inside it for package verification:

```fish
sudo cp /etc/resolv.conf ~/irisos-build/chroot/etc/resolv.conf
sudo mount --bind /proc ~/irisos-build/chroot/proc
sudo mount --bind /sys ~/irisos-build/chroot/sys
sudo mount --bind /dev ~/irisos-build/chroot/dev

sudo chroot ~/irisos-build/chroot apt-get update
# ... do work ...

sudo umount ~/irisos-build/chroot/proc
sudo umount ~/irisos-build/chroot/sys
sudo umount ~/irisos-build/chroot/dev
```

Always unmount before running `lb build` again.

## Build History Notes

- Initial build failed at `lb binary_linux-image` — `chroot/boot/vmlinuz-*` not found — caused by no `linux-image-*` package in any package list. Fixed by adding `kernel.list.chroot`.
- `lb clean --chroot` was found to leave stage markers inconsistent, causing `chroot: cannot change root directory to 'chroot': no such directory` on next build. Full `lb clean` (no args) resolved it, but subsequently required an `auto/config` script since `.build/config` stage marker was also cleared and this project originally had no `auto/config` (raw `lb config` would have reset custom settings in `config/binary`/`config/common`).
- Package name discrepancies caught during theming setup: `tela-icon-theme` does not exist in bookworm (kept Papirus-Dark instead); `orchis-gtk-theme` and `bibata-cursor-theme` do exist, but the Debian bookworm package versions differ from Ubuntu host-cache versions — always verify package details **inside the chroot**, not the host system's apt cache.



## Where to download using the website
IrisOS 1.0 is live: [https://irisos-two.vercel.app/]
Built from an empty directory. GNOME desktop, custom installer, full branding down to the boot splash.
Not a respin. Mine, start to finish.

## Where to download using GitHub
In this repo you can find "Releases"
Go there and with just a click you have your own iso downloading immediately.

<img width="1271" height="815" alt="image" src="https://github.com/user-attachments/assets/8b87444c-5c58-4825-abaf-244d2de6b838" />




yet to be continued as a project



## How it looks like

![Desktop](screenshots/desktop.png)
![Applications](screenshots/applications.png)
![Terminal](screenshots/terminal.png)
 

<img width="1271" height="815" alt="image" src="applications.png"/>
<img width="1271" height="815" alt="image" src="desktop.png"/>
<img width="1271" height="815" alt="image" src="terminal.png"/>




## Preinstalled dev tools

IrisOS ships with a dev setup out of the box: C/C++, Python, Node, Java, Rust, Go, SQL clients, containers, network tools and a modern CLI toolkit. Each category lives in its own file in config/package-lists/ (dev-*.list.chroot).

## Desktop sessions

- GNOME is the default session.
- i3 is installed as a second desktop, pick it from the gear icon on the login screen. Violet palette, config in `/etc/skel/.config/i3/config`.
- picom (compositor): `/etc/skel/.config/picom/picom.conf`
- polybar (bar): `/etc/skel/.config/polybar/config.ini`
- rofi (launcher) + violet theme: `/etc/skel/.config/rofi/`
- dunst (notifications): `/etc/skel/.config/dunst/dunstrc`
- Shell: violet prompt, fastfetch greeting in interactive terminals, `fetch` alias (small logo), bat/fd aliases, zoxide.
