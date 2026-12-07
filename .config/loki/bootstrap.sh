#!/usr/bin/env bash
# loki bootstrap: run as your user after install.sh and the dotfiles checkout
set -euo pipefail
L="$HOME/.config/loki"

echo '== packages'
sudo pacman -Syu --needed --noconfirm - <"$L/pacman.txt"
if ! command -v paru >/dev/null; then
  tmp=$(mktemp -d)
  git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
  (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
fi
if [ -s "$L/aur.txt" ]; then paru -S --needed --noconfirm - <"$L/aur.txt"; fi
if [ -s "$L/flatpak.txt" ]; then
  flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  xargs -r -a "$L/flatpak.txt" flatpak install --user -y --noninteractive flathub
fi

echo '== /etc'
(cd "$L/etc" && find . -type f -printf '%P\n') | while read -r f; do
  sudo install -Dm644 "$L/etc/$f" "/etc/$f"
done
sudo udevadm control --reload
sudo sysctl --system >/dev/null

echo '== services'
sudo systemctl enable --now nftables tlp bluetooth apparmor auditd fstrim.timer snapper-cleanup.timer
systemctl --user daemon-reload
systemctl --user enable --now notes-sync.timer 2>/dev/null || true

echo '== containers'
sudo nvidia-ctk cdi generate --output=/etc/cdi/nvidia.yaml >/dev/null 2>&1 || true
for d in "$L"/containers/*/; do
  if [ -f "$d/Containerfile" ]; then podman build -t "$(basename "$d")" "$d"; fi
done

echo 'loki bootstrap done'
