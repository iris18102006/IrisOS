# Changelog

## Unreleased (new-update)

### Base
- Debian 13 trixie base + non-free firmware
- Preinstalled dev tools, split into per-language package lists
- i3 as a second desktop session (violet theme)

### Branding (round 3)
- Plymouth: transparent violet logo scaled to the screen, fade/pulse animation, progress bar
- Calamares: IrisOS 2.0 identity, violet sidebar, landscape welcome image, install slideshow
- IrisOS logo icons (Settings > About), GDM login logo, purple accent color, lock screen wallpaper
- fastfetch, motd and os-release use the violet color
- Live hostname `irisos`, ISO publisher/preparer/label say IrisOS
- New violet syslinux splash

### Fixes
- `/etc/os-release` no longer overrides the 2.0 identity; hook keeps it across base-files upgrades
- `/etc/bash.bashrc` override removed, proper skel `.bashrc`, fastfetch only in interactive terminals
- Merged duplicate package lists, added papirus-icon-theme and gnome-terminal
- Dock favorite no longer points at VS Code (not installed)
- Removed duplicate plymouth hook, stray `config/common.bak`, README merge conflict markers
