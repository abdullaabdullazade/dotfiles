#!/usr/bin/env bash
# fedora-install.sh — rebuild this whole desktop on a fresh Fedora 43 install.
#
#   git clone https://github.com/abdullaabdullazade/dotfiles ~/dotfiles
#   cd ~/dotfiles && ./fedora-install.sh
#
# Steps (each is safe to re-run):
#   1. repos     RPM Fusion, COPRs, VS Code, Brave, pinned Hyprland 0.51.1 +
#                kde-material-you-colors RPMs (GitHub release)
#   2. packages  everything in packages.txt
#   2b. system   Wi-Fi/Bluetooth/network fixes (system/install-system.sh)
#   3. flatpaks  Discord, DBeaver (Flathub)
#   4. fonts     JetBrainsMono Nerd Font, Material Symbols Rounded
#   5. cursor    Bibata Modern Classic / Ice
#   6. sddm      sddm-astronaut-theme (purple_leaves), sddm as login manager
#   7. vscode    extensions from vscode/extensions.txt
#   8. dotfiles  ./install.sh (symlinks configs, bin/, vscode settings)
#   9. gsettings GTK theme, cursor, dark mode
#
# Run as your normal user; it calls sudo when needed.
# Extra args are passed to install.sh (e.g. --copy).
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
REPO="$PWD"
c_b=$'\e[34m'; c_g=$'\e[32m'; c_y=$'\e[33m'; c_0=$'\e[0m'
info(){ printf '%s[*]%s %s\n' "$c_b" "$c_0" "$*"; }
ok(){   printf '%s[+]%s %s\n' "$c_g" "$c_0" "$*"; }
warn(){ printf '%s[!]%s %s\n' "$c_y" "$c_0" "$*"; }

command -v dnf >/dev/null || { echo "dnf not found — this script is Fedora-only."; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "run as your normal user, not root."; exit 1; }
FEDORA="$(rpm -E %fedora)"

# ---------------------------------------------------------------- 1. repos
info "repos"
sudo dnf -y install \
  "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA}.noarch.rpm" \
  "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA}.noarch.rpm" \
  dnf5-plugins git curl tar xz unzip || true

COPRS=(
  errornointernet/quickshell  # quickshell-git (the illogical-impulse bar)
  atim/starship
  deltacopy/darkly            # Qt style
)
for c in "${COPRS[@]}"; do sudo dnf -y copr enable "$c"; done

# VS Code
sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
sudo tee /etc/yum.repos.d/vscode.repo >/dev/null <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
autorefresh=1
type=rpm-md
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF

# Brave (default browser in mimeapps.list)
sudo dnf config-manager addrepo --overwrite \
  --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo

# Hyprland 0.51.1 stack. solopasha/hyprland dropped Fedora 43 and newer Hyprland
# releases change config syntax this setup was written for, so the exact RPMs from the
# reference machine are published as a GitHub release and pinned. The release also
# carries kde-material-you-colors 2.2.0 (+ pywal16, materialyoucolor): newer builds
# from home:luisbocanegra need a pygobject that Fedora 43 does not ship.
info "hyprland 0.51.1 (pinned RPMs from GitHub release)"
HYPR_TAG="hyprland-0.51.1-fc43"
HYPR_DIR="$(mktemp -d)"
gh_api="https://api.github.com/repos/abdullaabdullazade/dotfiles/releases/tags/$HYPR_TAG"
curl -fsSL "$gh_api" | grep -oE '"browser_download_url": *"[^"]+\.rpm"' | cut -d'"' -f4 \
  | while read -r url; do curl -fsSL -o "$HYPR_DIR/$(basename "$url")" "$url"; done
ls "$HYPR_DIR"/*.rpm >/dev/null 2>&1 || { echo "could not download $HYPR_TAG RPMs"; exit 1; }
sudo dnf -y install "$HYPR_DIR"/*.rpm
HYPR_PKGS=$(for f in "$HYPR_DIR"/*.rpm; do rpm -qp --qf '%{NAME}\n' "$f"; done)
# shellcheck disable=SC2086
sudo dnf versionlock add $HYPR_PKGS >/dev/null || true
rm -rf "$HYPR_DIR"

# ------------------------------------------------------------- 2. packages
info "packages (packages.txt)"
# shellcheck disable=SC2046
sudo dnf -y install --refresh $(grep -vE '^\s*#|^\s*$' packages.txt)

# ------------------------------------------------------- 2b. system fixes
info "system fixes: Wi-Fi / Bluetooth / network (system/install-system.sh)"
sudo "$REPO/system/install-system.sh"

# ------------------------------------------------------------- 3. flatpaks
info "flatpaks"
{ flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo &&
  flatpak install -y --user flathub com.discordapp.Discord io.dbeaver.DBeaverCommunity; } || warn "flatpak install failed — skipping"

# ---------------------------------------------------------------- 4. fonts
info "fonts -> ~/.local/share/fonts"
FONTS="$HOME/.local/share/fonts"
mkdir -p "$FONTS/TTF" "$FONTS/ttf-material-symbols-variable"
if ! ls "$FONTS"/TTF/JetBrainsMonoNerdFont-*.ttf >/dev/null 2>&1; then
  curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz \
    | tar -xJ -C "$FONTS/TTF" --wildcards '*.ttf'
fi
MS="$FONTS/ttf-material-symbols-variable/MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf"
[ -f "$MS" ] || curl -fsSL -o "$MS" \
  "https://raw.githubusercontent.com/google/material-design-icons/master/variablefont/MaterialSymbolsRounded%5BFILL,GRAD,opsz,wght%5D.ttf"
fc-cache -f >/dev/null

# --------------------------------------------------------------- 5. cursor
info "cursor -> ~/.icons"
mkdir -p "$HOME/.icons"
for c in Bibata-Modern-Classic Bibata-Modern-Ice; do
  [ -d "$HOME/.icons/$c" ] || curl -fsSL \
    "https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/$c.tar.xz" | tar -xJ -C "$HOME/.icons"
done

# ----------------------------------------------------------------- 6. sddm
info "sddm + astronaut theme"
THEME=/usr/share/sddm/themes/sddm-astronaut-theme
if [ ! -d "$THEME" ]; then
  sudo git clone --depth 1 https://github.com/Keyitdev/sddm-astronaut-theme "$THEME"
fi
sudo cp -r "$THEME"/Fonts/* /usr/share/fonts/ 2>/dev/null || true
sudo cp "$REPO/sddm/purple_leaves.conf" "$THEME/Themes/purple_leaves.conf"
sudo sed -i 's#^ConfigFile=.*#ConfigFile=Themes/purple_leaves.conf#' "$THEME/metadata.desktop"
sudo mkdir -p /etc/sddm.conf.d
sudo cp "$REPO/sddm/sddm.conf" /etc/sddm.conf
sudo cp "$REPO/sddm/virtualkbd.conf" /etc/sddm.conf.d/virtualkbd.conf
sudo systemctl disable gdm 2>/dev/null || true
sudo systemctl enable --force sddm
sudo systemctl set-default graphical.target

# --------------------------------------------------------------- 7. vscode
info "vscode extensions"
if command -v code >/dev/null; then
  grep -vE '^\s*$' vscode/extensions.txt | while read -r ext; do
    code --install-extension "$ext" --force >/dev/null 2>&1 || warn "extension not found: $ext"
  done
fi

# ------------------------------------------------------------- 8. dotfiles
info "deploying dotfiles"
./install.sh "$@"

# ------------------------------------------------------------ 9. gsettings
info "gsettings"
gs() { gsettings set org.gnome.desktop.interface "$@" 2>/dev/null || warn "gsettings $1 failed (no session bus?) — re-run later"; }
gs gtk-theme 'adw-gtk3-dark'
gs icon-theme 'Adwaita'
gs cursor-theme 'Bibata-Modern-Classic'
gs cursor-size 24
gs font-name 'Adwaita Sans 11'
gs monospace-font-name 'Adwaita Mono 11'
gs color-scheme 'prefer-dark'
xdg-user-dirs-update 2>/dev/null || true

echo
ok "Fedora setup complete. Reboot, pick the Hyprland session in SDDM and log in."
echo "   Super = shell, Ctrl+Super+T = wallpaper selector, scr-hdmi / scr-laptop = displays."
