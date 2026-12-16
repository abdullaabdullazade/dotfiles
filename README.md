<div align="center">

# dotfiles

**Hyprland rice on Fedora 43** — [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) (*illogical-impulse*) · [Quickshell](https://quickshell.org/) · [Matugen](https://github.com/InioX/matugen)

<img src="assets/fastfetch.png" alt="fastfetch" width="760">

</div>

---

## Stack

| | |
|---|---|
| **OS** | Fedora Linux 43 (Workstation) |
| **WM** | Hyprland 0.51.1 |
| **Shell UI** | Quickshell (illogical-impulse) |
| **Theme** | Matugen — Material You, generated from wallpaper |
| **Terminal** | kitty / foot |
| **Shell** | fish + starship |
| **CPU / GPU** | Intel Core i7-13700H · Intel Iris Xe |

## Install

### Fedora — one shot (fresh install → same desktop)

On a clean Fedora 43 Workstation:

```bash
sudo dnf -y install git
git clone https://github.com/abdullaabdullazade/dotfiles ~/dotfiles
cd ~/dotfiles
./fedora-install.sh
sudo reboot        # pick "Hyprland" in SDDM
```

`fedora-install.sh` does, in order:

1. **Repos** — RPM Fusion, COPRs (`errornointernet/quickshell`, `atim/starship`,
   `deltacopy/darkly`), VS Code, Brave. Hyprland 0.51.1 and kde-material-you-colors
   come as pinned RPMs from the [`hyprland-0.51.1-fc43`](https://github.com/abdullaabdullazade/dotfiles/releases/tag/hyprland-0.51.1-fc43)
   release (`solopasha/hyprland` dropped Fedora 43), locked with `dnf versionlock`
2. **Packages** — everything in `packages.txt`
   Then **Wi-Fi / Bluetooth / network** fixes — `system/install-system.sh` (see below)
3. **Flatpaks** — Discord, DBeaver
4. **Fonts** — JetBrainsMono Nerd Font, Material Symbols Rounded
5. **Cursor** — Bibata Modern Classic / Ice
6. **Login screen** — SDDM + `sddm-astronaut-theme` (purple_leaves), replaces GDM
7. **VS Code** — extensions from `vscode/extensions.txt`
8. **Dotfiles** — `./install.sh`
9. **GTK** — adw-gtk3-dark, Bibata cursor, dark mode

Every step can be re-run safely.

### Manual / other distro

```bash
cd ~/dotfiles
sudo dnf install $(grep -v '^#' packages.txt)   # or your package manager
./install.sh --dry-run                           # preview, changes nothing
./install.sh                                      # deploy
```

`install.sh` symlinks each entry into `~/.config` and `~`. Anything already there
is moved to `~/.dotfiles-backup/<timestamp>/` first — nothing is lost.
Use `--copy` to copy instead of symlink.

## What's inside

| Path | Tool |
|------|------|
| `config/hypr/` | Hyprland — compositor, hypridle, hyprlock, hyprpaper, monitors, workspaces |
| `config/quickshell/` | Quickshell — bar, widgets, launcher, OSD (illogical-impulse `ii`) |
| `config/illogical-impulse/` | shell `config.json` + translations |
| `config/matugen/` | Matugen colour-generation templates (feeds GTK / Qt / kitty …) |
| `config/kitty/` · `config/foot/` | terminals |
| `config/fish/` | `config.fish`, `conf.d/`, `functions/` |
| `config/fuzzel/` · `config/wlogout/` | launcher · logout menu |
| `config/cava/` · `config/btop/` · `config/mpv/` | audio visualiser · monitor · media |
| `config/gtk-*` `qt5ct` `qt6ct` `Kvantum` `kdeglobals` `fontconfig` | GTK + Qt theming |
| `config/starship.toml` | prompt |
| `home/` | `.bashrc` `.bash_profile` `.zshrc` `.gitconfig` |
| `vscode/` | VS Code `settings.json`, `keybindings.json`, `extensions.txt` |
| `sddm/` | SDDM config + astronaut theme preset |
| `config/environment.d/` `wireplumber/` `xdg-desktop-portal/` | session env, Bluetooth no-suspend, portal backends |
| `config/*-flags.conf` `mimeapps.list` `user-dirs.dirs` `git/` | Chromium/Code flags, default apps, XDG dirs, global gitignore |
| `bin/` | scripts linked into `~/.local/bin` (see [Display switching](#display-switching)) |
| `wallpapers/` | copied to `~/Pictures/Wallpapers` |

## Tools

```bash
./sysinfo.sh        # host, hardware, and which tracked config each tool uses
./install.sh --help
```

## Wi-Fi, Bluetooth, network (system/)

`sudo ./system/install-system.sh` (also run by `fedora-install.sh`) copies
`system/etc` and `system/usr` into `/` and enables the units:

| Area | Fix |
|------|-----|
| Wi-Fi | powersave off · regulatory domain AZ · `mt7921e disable_aspm=Y` + `pcie_aspm=off` · no-roam dispatcher · smart-roam service · watchdog that reloads the driver after repeated auth timeouts |
| Bluetooth | btusb autosuspend off · btusb kept out of the initramfs (random boot hang) · `fix-bt.service` · bluez `AutoEnable=true` |
| Network | TCP BBR + fq · swappiness 10 |

MT7902-only pieces are skipped when the card (PCI `14c3:7902`) is absent.
`system/legacy/` keeps the old out-of-tree-driver units for reference; they are not installed.
Saved Wi-Fi networks (passwords) are **not** in this repo.

## Display switching

`bin/scr` moves every workspace between the laptop panel (`eDP-1`) and an HDMI
monitor (`HDMI-A-1`), then restarts the Quickshell bar so it follows the active screen.
Works from bash, fish and zsh.

```bash
scr-laptop   # laptop only, HDMI off
scr-hdmi     # HDMI only, laptop off
scr-right    # extend: HDMI to the right of the laptop (scr-extend = same)
scr-left     # extend: HDMI to the left of the laptop
scr-mirror   # HDMI is the main screen, laptop mirrors it
```

`scr <mode>` works too, and `src-*` aliases cover the common typo.
Run `scr-laptop` before unplugging HDMI.

## Will someone get exactly my setup?

Configs: yes. Pixel-identical: mostly, with caveats.

- **Wallpaper included** (`wallpapers/`). Matugen regenerates colours from it, so
  the theme matches.
- **Paths are absolute** (`/home/abdullaxows/...`). Same username → just works.
  Different username → run `./install.sh --copy`, which rewrites them to your `$HOME`.
- **Not included:** font / icon / cursor / GTK-theme *packages* — install via your
  package manager if a glyph or icon is missing (`fedora-install.sh` handles the common ones).

## Secrets

No live secrets committed. Sensitive values are replaced with `REPLACE_ME`
(e.g. `LLM_API_KEY` in `home/.bashrc`) — set the real value locally after install.
`.env`, keys, and `fish_variables` are gitignored.

## Credits

[end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) · [Quickshell](https://quickshell.org/) · [Matugen](https://github.com/InioX/matugen) · [Hyprland](https://hyprland.org/)
