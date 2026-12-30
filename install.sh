#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(zsh git scripts systemd mango terminal desktop vscode ai-tools wallpapers)

usage() {
  cat <<EOF
Usage: ./install.sh [OPTION]

Options:
  --stow       Symlink dotfiles into \$HOME using GNU Stow (default)
  --packages   Install pacman, AUR (yay), flatpak packages & VS Code extensions
  --services   Enable user systemd services (low-battery-notify)
  --all        Run --packages, --stow, and --services
  -h, --help   Show this help message
EOF
}

install_packages() {
  echo "==> Installing official pacman packages..."
  if [[ -s "$DOTFILES_DIR/packages/pacman.txt" ]]; then
    sudo pacman -S --needed --noconfirm - < "$DOTFILES_DIR/packages/pacman.txt"
  fi

  if command -v yay >/dev/null 2>&1 && [[ -s "$DOTFILES_DIR/packages/aur.txt" ]]; then
    echo "==> Installing AUR packages via yay..."
    yay -S --needed --noconfirm - < "$DOTFILES_DIR/packages/aur.txt"
  else
    echo "!! Skipping AUR packages (yay not installed or aur.txt empty)."
  fi

  if command -v flatpak >/dev/null 2>&1 && [[ -s "$DOTFILES_DIR/packages/flatpak.txt" ]]; then
    echo "==> Installing Flatpak apps..."
    while IFS= read -r app; do
      [[ -n "$app" ]] && flatpak install -y flathub "$app" || true
    done < "$DOTFILES_DIR/packages/flatpak.txt"
  fi

  if command -v code >/dev/null 2>&1 && [[ -s "$DOTFILES_DIR/packages/vscode-extensions.txt" ]]; then
    echo "==> Installing VS Code extensions..."
    while IFS= read -r ext; do
      [[ -n "$ext" ]] && code --install-extension "$ext" --force || true
    done < "$DOTFILES_DIR/packages/vscode-extensions.txt"
  fi
}

stow_dotfiles() {
  if ! command -v stow >/dev/null 2>&1; then
    echo "==> Installing GNU Stow..."
    sudo pacman -S --needed --noconfirm stow
  fi

  # Ensure parent directories exist so stow links files cleanly instead of folding whole dirs
  mkdir -p \
    "$HOME/.config/zsh" \
    "$HOME/.config/systemd/user" \
    "$HOME/.config/Code/User" \
    "$HOME/.local/bin" \
    "$HOME/.agents" \
    "$HOME/.claude" \
    "$HOME/.codex" \
    "$HOME/wallpapers"

  echo "==> Stowing packages into $HOME..."
  cd "$DOTFILES_DIR"
  for pkg in "${STOW_PACKAGES[@]}"; do
    echo "  -> stow $pkg"
    stow -v -R -t "$HOME" "$pkg"
  done

  echo "==> Done! Tip: if zsh isn't your default shell yet, run: chsh -s /usr/bin/zsh"
}

enable_services() {
  echo "==> Reloading & enabling user systemd services..."
  systemctl --user daemon-reload
  systemctl --user enable low-battery-notify.service
}

MODE="${1:---stow}"
case "$MODE" in
  --stow)
    stow_dotfiles
    ;;
  --packages)
    install_packages
    ;;
  --services)
    enable_services
    ;;
  --all)
    install_packages
    stow_dotfiles
    enable_services
    ;;
  -h|--help)
    usage
    ;;
  *)
    echo "Unknown option: $MODE" >&2
    usage
    exit 1
    ;;
esac
