# Dotfiles (Arch Linux + MangoWC)

Personal dotfiles managed with **GNU Stow**.

## What's Included

| Package | Contents |
| --- | --- |
| `zsh` | `.zshrc` |
| `git` | `.gitconfig` |
| `scripts` | `~/.local/bin/` (`low-battery-notify`, `screen-record`) |
| `systemd` | User unit `low-battery-notify.service` |
| `mango` | MangoWC, Quickshell (`mybar`), Matugen templates, Rofi, Gtklock, `xdg-desktop-portal` |
| `terminal` | Alacritty, Fastfetch, Btop, Neovim |
| `desktop` | Fcitx5, Fontconfig, GTK 3, Thunar, Autostart (`zalo.desktop`), `mimeapps.list` |
| `vscode` | VS Code `settings.json`, `keybindings.json`, `snippets/` |
| `ai-tools` | OpenCode config/skills, `.agents/skills`, Claude `settings.json`, Codex `config.toml` *(API key redacted)* |
| `wallpapers` | `~/wallpapers/` collection |
| `packages/` | Exported `pacman.txt`, `aur.txt`, `flatpak.txt`, `vscode-extensions.txt` |

## Fresh Install

```bash
git clone <your-repo-url> ~/Projects/dotfiles
cd ~/Projects/dotfiles
chmod +x install.sh

# Install packages, symlink configs, and enable systemd user service:
./install.sh --all

# Or stow individual packages:
stow -t "$HOME" zsh git mango terminal
```

## Post-Install Checklist

1. **Restore separate backups (not in Git)**:
   - `~/.ssh/` (`id_ed25519`, `id_ed25519.pub`, `known_hosts`) — set permissions `chmod 700 ~/.ssh && chmod 600 ~/.ssh/id_ed25519`
2. **Re-authenticate CLI tools**:
   - `gh auth login`
   - Fill in `experimental_bearer_token` in `~/.codex/config.toml` (redacted before commit)
   - Set `XINGCHI_API_KEY` if using OpenCode
3. **Username note**:
   - A few configs (`mango/config.conf`, `gtklock/config.ini`, `gtklock/style.css`, `.zshrc`) reference `/home/cuong75201`. If you pick a different username after reinstalling, update those paths accordingly.
4. **Default shell**:
   - `chsh -s /usr/bin/zsh`
