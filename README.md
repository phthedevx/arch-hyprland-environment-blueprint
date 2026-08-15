# 🏗️ Arch Linux + Hyprland — Dotfiles

> Blueprint completo para restaurar meu ambiente de desenvolvimento e desktop após uma formatação limpa.

## 📸 Stack Ativa

| Componente        | Ferramenta                        |
|:------------------|:----------------------------------|
| **WM**            | Hyprland                          |
| **Bar**           | Waybar                            |
| **Terminal**      | Ghostty                           |
| **Shell**         | ZSH + Starship                    |
| **Launcher**      | Rofi                              |
| **Notificações**  | SwayNotificationCenter (swaync)   |
| **Lock Screen**   | Hyprlock                          |
| **Wallpaper**     | AWWW (swww fork)                  |
| **File Manager**  | Nemo                              |
| **Editor**        | Neovim (Lazy.nvim)                |
| **Multiplexer**   | Tmux + TPM (Catppuccin)           |
| **Login Manager** | SDDM (Astronaut Theme)            |
| **Tema GTK**      | adw-gtk3-dark                     |
| **Ícones**        | WhiteSur-dark                     |
| **Cursor**        | macOS (apple_cursor)              |
| **Fonte**         | JetBrainsMono Nerd Font           |
| **Palette**       | Catppuccin Mocha                  |

## 📁 Estrutura

```
dotfiles/
├── .config/
│   ├── cava/          # Visualizador de áudio
│   ├── colors/        # Paleta de cores centralizada (Catppuccin Mocha)
│   ├── fontconfig/    # Fallback de fontes do sistema
│   ├── ghostty/       # Terminal Ghostty
│   ├── hypr/          # Hyprland + Hyprlock
│   ├── nvim/          # Neovim (Lazy.nvim)
│   ├── rofi/          # Launcher de aplicações
│   ├── starship.toml  # Prompt do Starship
│   ├── swaync/        # Central de notificações
│   ├── viegphunt/     # Scripts personalizados (wallpaper, launcher, etc.)
│   ├── waybar/        # Barra de status
│   └── wlogout/       # Menu de logout
├── assets/
│   ├── fastfetch-logo.jpeg
│   └── wallpapers/
├── system-etc/
│   ├── environment
│   └── sddm.conf.d/
├── .gitconfig
├── .tmux.conf
├── .zshrc
├── install.sh         # 🚀 Script de bootstrap
├── pkglist.txt        # Pacotes nativos (pacman)
├── pkglist-aur.txt    # Pacotes AUR
└── enabled-services.txt
```

## 🚀 Instalação

Após uma formatação limpa do Arch Linux:

```bash
# 1. Clonar o repositório
git clone https://github.com/phthedevx/arch-hyprland-environment-blueprint.git ~/dotfiles

# 2. Executar o bootstrap
cd ~/dotfiles
./install.sh
```

O script automatiza:
- ✅ Instalação de todos os pacotes (pacman + yay/AUR)
- ✅ Criação de symlinks via GNU Stow
- ✅ Instalação do TPM (Tmux Plugin Manager)
- ✅ Configurações do sistema (/etc/environment, SDDM)
- ✅ Habilitação dos serviços systemd
- ✅ Definição do ZSH como shell padrão

## 📝 Licença

[MIT](LICENSE)
