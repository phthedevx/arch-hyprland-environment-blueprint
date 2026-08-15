#!/usr/bin/env bash
# =============================================================================
# install.sh — Bootstrap pós-formatação do Arch Linux + Hyprland
# Repositório: dotfiles
# =============================================================================
set -euo pipefail

# --- Cores para output ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERRO]${NC} $1"; }

# =============================================================================
# ETAPA 0: Verificações
# =============================================================================
header() {
    echo ""
    echo -e "${CYAN}══════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════════════════${NC}"
    echo ""
}

if [[ $EUID -eq 0 ]]; then
    error "Não execute este script como root. Use seu usuário normal."
    exit 1
fi

header "🚀 BOOTSTRAP — Arch Linux + Hyprland Dotfiles"
info "Diretório dos dotfiles: $DOTFILES_DIR"
echo ""
read -rp "Deseja continuar com a instalação? [s/N] " confirm
[[ "$confirm" =~ ^[sS]$ ]] || { info "Instalação cancelada."; exit 0; }

# =============================================================================
# ETAPA 1: Instalar pacotes nativos (pacman)
# =============================================================================
header "📦 ETAPA 1: Instalando pacotes nativos (pacman)"

if [[ -f "$DOTFILES_DIR/pkglist.txt" ]]; then
    info "Instalando pacotes de pkglist.txt..."
    sudo pacman -S --needed --noconfirm - < "$DOTFILES_DIR/pkglist.txt" || warn "Alguns pacotes podem ter falhado."
    success "Pacotes nativos instalados."
else
    warn "pkglist.txt não encontrado. Pulando..."
fi

# =============================================================================
# ETAPA 2: Instalar helper AUR (yay) e pacotes AUR
# =============================================================================
header "📦 ETAPA 2: Instalando AUR helper e pacotes AUR"

if ! command -v yay &>/dev/null; then
    info "Instalando yay..."
    tmpdir=$(mktemp -d)
    git clone https://aur.archlinux.org/yay-bin.git "$tmpdir/yay-bin"
    (cd "$tmpdir/yay-bin" && makepkg -si --noconfirm)
    rm -rf "$tmpdir"
    success "yay instalado."
else
    success "yay já está instalado."
fi

if [[ -f "$DOTFILES_DIR/pkglist-aur.txt" ]]; then
    info "Instalando pacotes AUR de pkglist-aur.txt..."
    yay -S --needed --noconfirm - < "$DOTFILES_DIR/pkglist-aur.txt" || warn "Alguns pacotes AUR podem ter falhado."
    success "Pacotes AUR instalados."
else
    warn "pkglist-aur.txt não encontrado. Pulando..."
fi

# =============================================================================
# ETAPA 3: Criar symlinks com GNU Stow
# =============================================================================
header "🔗 ETAPA 3: Criando symlinks com GNU Stow"

if ! command -v stow &>/dev/null; then
    warn "GNU Stow não encontrado. Instalando..."
    sudo pacman -S --noconfirm stow
fi

# Backup de configs existentes que não são symlinks
info "Fazendo backup de configs existentes..."
backup_dir="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup_dir"

targets=(".zshrc" ".tmux.conf" ".gitconfig")
for target in "${targets[@]}"; do
    if [[ -e "$HOME/$target" && ! -L "$HOME/$target" ]]; then
        mv "$HOME/$target" "$backup_dir/$target"
        info "Backup: $target → $backup_dir/$target"
    fi
done

# Backup de .config dirs que não são symlinks
for dir in "$DOTFILES_DIR/.config"/*/; do
    dirname=$(basename "$dir")
    target="$HOME/.config/$dirname"
    if [[ -e "$target" && ! -L "$target" ]]; then
        mv "$target" "$backup_dir/.config/$dirname"
        mkdir -p "$backup_dir/.config"
        info "Backup: .config/$dirname → $backup_dir/.config/$dirname"
    fi
done

# Executar stow
info "Executando stow..."
cd "$DOTFILES_DIR"
stow --restow --target="$HOME" .
success "Symlinks criados com sucesso."

# =============================================================================
# ETAPA 4: Instalar Tmux Plugin Manager (TPM)
# =============================================================================
header "🔌 ETAPA 4: Instalando Tmux Plugin Manager"

TPM_DIR="$HOME/.tmux/plugins/tpm"
if [[ ! -d "$TPM_DIR" ]]; then
    info "Clonando TPM..."
    git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
    success "TPM instalado. Execute 'prefix + I' dentro do tmux para instalar plugins."
else
    success "TPM já está instalado."
fi

# =============================================================================
# ETAPA 5: Copiar configurações do sistema
# =============================================================================
header "⚙️  ETAPA 5: Configurações do sistema (/etc/)"

if [[ -d "$DOTFILES_DIR/system-etc" ]]; then
    info "Copiando /etc/environment..."
    if [[ -f "$DOTFILES_DIR/system-etc/environment" ]]; then
        sudo cp "$DOTFILES_DIR/system-etc/environment" /etc/environment
        success "/etc/environment configurado."
    fi

    info "Copiando configuração do SDDM..."
    if [[ -d "$DOTFILES_DIR/system-etc/sddm.conf.d" ]]; then
        sudo mkdir -p /etc/sddm.conf.d
        sudo cp "$DOTFILES_DIR/system-etc/sddm.conf.d/"* /etc/sddm.conf.d/
        success "SDDM configurado."
    fi
else
    warn "Pasta system-etc/ não encontrada. Pulando..."
fi

# =============================================================================
# ETAPA 6: Habilitar serviços do systemd
# =============================================================================
header "🔧 ETAPA 6: Habilitando serviços do systemd"

# Serviços do sistema
system_services=(
    "bluetooth.service"
    "NetworkManager.service"
    "NetworkManager-dispatcher.service"
    "NetworkManager-wait-online.service"
    "power-profiles-daemon.service"
    "sddm.service"
    "systemd-timesyncd.service"
    "thermald.service"
)

for svc in "${system_services[@]}"; do
    if sudo systemctl enable "$svc" 2>/dev/null; then
        success "Habilitado: $svc"
    else
        warn "Falha ao habilitar: $svc"
    fi
done

# Serviços do usuário
user_services=(
    "pipewire.service"
    "pipewire-pulse.service"
    "wireplumber.service"
)

for svc in "${user_services[@]}"; do
    if systemctl --user enable "$svc" 2>/dev/null; then
        success "Habilitado (user): $svc"
    else
        warn "Falha ao habilitar (user): $svc"
    fi
done

# =============================================================================
# ETAPA 7: Configurações finais
# =============================================================================
header "✨ ETAPA 7: Configurações finais"

# Definir ZSH como shell padrão
if [[ "$SHELL" != "$(which zsh)" ]]; then
    info "Definindo ZSH como shell padrão..."
    chsh -s "$(which zsh)"
    success "Shell padrão alterado para ZSH."
else
    success "ZSH já é o shell padrão."
fi

# Criar diretório de screenshots
mkdir -p "$HOME/Pictures/Screenshots"
mkdir -p "$HOME/Pictures/Wallpapers"

# Copiar wallpapers para o diretório padrão
if [[ -d "$DOTFILES_DIR/assets/wallpapers" ]]; then
    info "Copiando wallpapers..."
    cp -n "$DOTFILES_DIR/assets/wallpapers/"* "$HOME/Pictures/Wallpapers/" 2>/dev/null || true
    success "Wallpapers copiados para ~/Pictures/Wallpapers/"
fi

# Copiar imagem do fastfetch
if [[ -f "$DOTFILES_DIR/assets/fastfetch-logo.jpeg" ]]; then
    info "Copiando imagem do fastfetch..."
    cp "$DOTFILES_DIR/assets/fastfetch-logo.jpeg" "$HOME/Pictures/sasuke.jpeg" 2>/dev/null || true
fi

# =============================================================================
# RESUMO FINAL
# =============================================================================
header "🎉 INSTALAÇÃO CONCLUÍDA!"

echo -e "${GREEN}Resumo:${NC}"
echo "  ✅ Pacotes nativos e AUR instalados"
echo "  ✅ Symlinks criados via GNU Stow"
echo "  ✅ TPM (Tmux Plugin Manager) configurado"
echo "  ✅ Configurações do sistema aplicadas"
echo "  ✅ Serviços do systemd habilitados"
echo "  ✅ ZSH como shell padrão"
echo ""
echo -e "${YELLOW}Próximos passos:${NC}"
echo "  1. Reinicie o sistema para aplicar todas as mudanças"
echo "  2. Abra o tmux e pressione 'Ctrl+Z, I' para instalar plugins"
echo "  3. Wallpapers estão em ~/Pictures/Wallpapers/"
echo ""
echo -e "${CYAN}Bom uso! 🚀${NC}"
