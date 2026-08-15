# --- Configurações Básicas ---
export EDITOR='nano'
export TERMINAL='ghostty'
HISTFILE=~/.zsh_history
HISTSIZE=1000
SAVEHIST=1000
setopt SHARE_HISTORY

# --- Plugins (Instalados via Pacman) ---
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# --- Prompt (Starship) ---
eval "$(starship init zsh)"

# --- Aliases ---
alias ll='ls -alF --color=auto'
alias c='clear'
alias update='sudo pacman -Syu'

# --- Iniciar com sua Imagem (Fastfetch) ---
# Só roda se for uma sessão interativa
if [[ -o interactive ]]; then
	fastfetch --logo "$HOME/dotfiles/assets/fastfetch-logo.jpeg" --logo-type kitty --logo-width 45 --structure Title:Separator:OS:Host:Kernel:Uptime:Packages:Shell:WM:Terminal:CPU:GPU:Memory:Disk
fi

# --- Ferramentas de Desenvolvimento ---
export CHROME_EXECUTABLE=/usr/bin/google-chrome-stable
eval "$(fnm env --use-on-cd)"
