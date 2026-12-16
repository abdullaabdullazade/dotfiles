#!/usr/bin/env bash
# install-system.sh — system-level Wi-Fi / Bluetooth / network fixes (needs sudo).
#
#   sudo ./system/install-system.sh
#
# Copies everything under system/etc and system/usr into / and enables the units.
# The MT7902 pieces (Wi-Fi roam fix, watchdog, Bluetooth boot fixes) are only
# installed when the MediaTek MT7902 card (PCI 14c3:7902) is present.
#
# What it sets up:
#   Wi-Fi     powersave off (NM), regulatory domain AZ (crda + udev iw reg set),
#             mt7921e disable_aspm=Y, pcie_aspm=off kernel arg,
#             no-roam dispatcher (pin BSSID), smart-roam service,
#             watchdog that reloads the driver after repeated auth timeouts
#   Bluetooth btusb autosuspend off (modprobe + udev), btusb kept out of the
#             initramfs (fixes random boot hangs), fix-bt.service loads
#             btmtk/btusb after boot, bluez AutoEnable=true
#   Network   TCP BBR + fq qdisc, swappiness 10
#
# system/legacy/ holds old out-of-tree-driver units (wifi-wakeup, mt7902-autosetup).
# They are kept for reference only and are NOT installed (kernel >= 7.1 has mt7921e).
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
c_b=$'\e[34m'; c_g=$'\e[32m'; c_y=$'\e[33m'; c_0=$'\e[0m'
info(){ printf '%s[*]%s %s\n' "$c_b" "$c_0" "$*"; }
ok(){   printf '%s[+]%s %s\n' "$c_g" "$c_0" "$*"; }
warn(){ printf '%s[!]%s %s\n' "$c_y" "$c_0" "$*"; }

MT7902=0
if lspci -n 2>/dev/null | grep -qi '14c3:7902'; then MT7902=1; fi

is_mt7902_file() {
  case "$1" in
    *mt7902*|*mt7921e.conf|*btusb-noautosuspend.conf|*fix-bt.service*) return 0 ;;
    *) return 1 ;;
  esac
}

# put <relative path under system/>
put() {
  local rel="$1" mode=0644
  if is_mt7902_file "$rel" && [ "$MT7902" = 0 ]; then return; fi
  [ -x "$SRC/$rel" ] && mode=0755
  install -D -m "$mode" "$SRC/$rel" "/$rel"
  info "/$rel"
}

info "MT7902 card: $([ "$MT7902" = 1 ] && echo found || echo 'not found — skipping MT7902 fixes')"
dnf -y install iw wireless-regdb bluez NetworkManager-wifi mt7xxx-firmware >/dev/null

( cd "$SRC" && find etc usr -type f | sort ) | while read -r rel; do put "$rel"; done

# /usr/local/sbin is a symlink to bin on Fedora 42+; older layouts need the scripts in sbin too
if [ "$MT7902" = 1 ] && [ -d /usr/local/sbin ] && [ ! -L /usr/local/sbin ]; then
  install -m 0755 "$SRC"/usr/local/bin/mt7902-* /usr/local/sbin/
fi
restorecon -R /etc/NetworkManager /etc/systemd/system /usr/local/bin 2>/dev/null || true

info "reloading udev, sysctl, systemd"
udevadm control --reload
sysctl --system >/dev/null
systemctl daemon-reload
if [ "$MT7902" = 1 ]; then
  systemctl enable fix-bt.service mt7902-smart-roam.service mt7902-wifi-watchdog.service
  # old out-of-tree-driver units must stay off if a previous install left them behind
  systemctl disable wifi-wakeup.service mt7902-autosetup.service 2>/dev/null || true
fi

info "kernel args: pcie_aspm=off intel_iommu=on iommu=pt"
grubby --update-kernel=ALL --args="pcie_aspm=off intel_iommu=on iommu=pt"

if [ "$MT7902" = 1 ]; then
  info "rebuilding initramfs without Bluetooth modules"
  dracut --force --regenerate-all >/dev/null 2>&1 || warn "dracut failed — run: sudo dracut --force --regenerate-all"
fi

ok "system fixes installed — reboot to apply kernel args and initramfs."
