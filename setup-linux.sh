#!/usr/bin/env bash
# Ubuntu / Debian setup script — mirrors setup.sh for macOS
set -euo pipefail

# ── Helpers ───────────────────────────────────────────────────────────────────
info()    { printf "  \033[0;34m→\033[0m %s\n" "$*"; }
success() { printf "  \033[0;32m✓\033[0m %s\n" "$*"; }
warn()    { printf "  \033[0;33m⚠\033[0m %s\n" "$*"; }

installed() { dpkg -s "$1" &>/dev/null; }
cmd()       { command -v "$1" &>/dev/null; }

# ── Require Debian / Ubuntu ───────────────────────────────────────────────────
if ! cmd apt-get; then
  echo "This script targets Ubuntu/Debian (apt). Exiting." >&2
  exit 1
fi

# ── System update + build essentials ─────────────────────────────────────────
info "Updating apt..."
sudo apt-get update -q

apt_packages=(
  # Toolchain
  build-essential
  pkg-config
  curl
  wget
  unzip
  git

  # Shell
  zsh

  # Terminal multiplexer
  tmux

  # Clipboard (replaces reattach-to-user-namespace on macOS)
  xclip

  # Fuzzy finding / search (LazyVim / telescope deps)
  fzf
  ripgrep
  fd-find       # binary is fdfind; we symlink to fd below

  # Dev productivity
  silversearcher-ag   # ag — referenced in .vimrc
  universal-ctags     # alias mktag in zshrc
  wget
  jq
  tree
  htop

  # Python (for thefuck + LSP servers)
  python3
  python3-pip
  python3-dev
  python3-venv

  # Misc deps
  software-properties-common
  apt-transport-https
  gnupg
  ca-certificates
  lsb-release
)

info "Installing apt packages..."
for pkg in "${apt_packages[@]}"; do
  [[ "$pkg" == \#* ]] && continue
  if installed "$pkg"; then
    success "$pkg already installed"
  else
    info "Installing $pkg..."
    sudo apt-get install -y "$pkg"
  fi
done

# fd ships as fdfind on Debian/Ubuntu — alias to fd
if cmd fdfind && ! cmd fd; then
  info "Symlinking fdfind → fd..."
  sudo ln -sf "$(which fdfind)" /usr/local/bin/fd
  success "fd symlinked"
fi

# ── Neovim (stable AppImage — apt version is often too old) ──────────────────
if ! cmd nvim; then
  info "Installing Neovim (latest stable)..."
  NVIM_VERSION=$(curl -s https://api.github.com/repos/neovim/neovim/releases/latest \
    | grep '"tag_name"' | cut -d'"' -f4)
  curl -Lo /tmp/nvim.appimage \
    "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux-x86_64.appimage"
  chmod +x /tmp/nvim.appimage
  sudo mv /tmp/nvim.appimage /usr/local/bin/nvim
  success "Neovim ${NVIM_VERSION} installed"
else
  success "nvim already installed ($(nvim --version | head -1))"
fi

# ── GitHub CLI ────────────────────────────────────────────────────────────────
if ! cmd gh; then
  info "Installing GitHub CLI..."
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
  sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] \
https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list
  sudo apt-get update -q && sudo apt-get install -y gh
  success "GitHub CLI installed"
else
  success "gh already installed"
fi

# ── lazygit ───────────────────────────────────────────────────────────────────
if ! cmd lazygit; then
  info "Installing lazygit..."
  LG_VERSION=$(curl -s https://api.github.com/repos/jesseduffield/lazygit/releases/latest \
    | grep '"tag_name"' | cut -d'"' -f4 | sed 's/v//')
  curl -Lo /tmp/lazygit.tar.gz \
    "https://github.com/jesseduffield/lazygit/releases/download/v${LG_VERSION}/lazygit_${LG_VERSION}_Linux_x86_64.tar.gz"
  tar -xf /tmp/lazygit.tar.gz -C /tmp lazygit
  sudo install /tmp/lazygit /usr/local/bin
  success "lazygit ${LG_VERSION} installed"
else
  success "lazygit already installed"
fi

# ── git-delta ─────────────────────────────────────────────────────────────────
if ! cmd delta; then
  info "Installing git-delta..."
  DELTA_VERSION=$(curl -s https://api.github.com/repos/dandavison/delta/releases/latest \
    | grep '"tag_name"' | cut -d'"' -f4)
  curl -Lo /tmp/delta.deb \
    "https://github.com/dandavison/delta/releases/download/${DELTA_VERSION}/git-delta_${DELTA_VERSION}_amd64.deb"
  sudo dpkg -i /tmp/delta.deb
  success "git-delta installed"
else
  success "git-delta already installed"
fi

# ── Starship prompt ───────────────────────────────────────────────────────────
if ! cmd starship; then
  info "Installing Starship prompt..."
  curl -sS https://starship.rs/install.sh | sh -s -- --yes
  success "Starship installed"
else
  success "Starship already installed"
fi

# ── mise (runtime version manager) ───────────────────────────────────────────
if ! cmd mise; then
  info "Installing mise..."
  curl https://mise.run | sh
  # Activate for the rest of this script
  export PATH="$HOME/.local/bin:$PATH"
  eval "$("$HOME/.local/bin/mise" activate bash)"
  success "mise installed"
else
  success "mise already installed"
fi

# ── Elixir / Erlang (via erlang-solutions) ────────────────────────────────────
if ! cmd elixir; then
  info "Installing Erlang + Elixir (erlang-solutions repo)..."
  UBUNTU_CODENAME=$(lsb_release -sc)
  wget -qO /tmp/erlang-solutions.deb \
    "https://packages.erlang-solutions.com/erlang-solutions_2.0_all.deb"
  sudo dpkg -i /tmp/erlang-solutions.deb
  sudo apt-get update -q
  sudo apt-get install -y esl-erlang elixir
  success "Elixir $(elixir --version | head -1) installed"
else
  success "Elixir already installed"
fi

# ── PostgreSQL 17 ─────────────────────────────────────────────────────────────
if ! cmd psql; then
  info "Installing PostgreSQL 17 (PGDG apt repo)..."
  sudo install -d /usr/share/postgresql-common/pgdg
  curl -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc --fail \
    https://www.postgresql.org/media/keys/ACCC4CF8.asc
  echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] \
https://apt.postgresql.org/pub/repos/apt $(lsb_release -sc)-pgdg main" \
    | sudo tee /etc/apt/sources.list.d/pgdg.list
  sudo apt-get update -q && sudo apt-get install -y postgresql-17
  success "PostgreSQL 17 installed"
else
  success "psql already installed"
fi

# ── pnpm ──────────────────────────────────────────────────────────────────────
if ! cmd pnpm; then
  info "Installing pnpm..."
  curl -fsSL https://get.pnpm.io/install.sh | sh -
  export PNPM_HOME="$HOME/.local/share/pnpm"
  export PATH="$PNPM_HOME:$PATH"
  success "pnpm installed"
else
  success "pnpm already installed"
fi

# ── thefuck ───────────────────────────────────────────────────────────────────
if ! cmd thefuck; then
  info "Installing thefuck..."
  pip3 install --user thefuck --quiet
  success "thefuck installed"
else
  success "thefuck already installed"
fi

# ── Oh My Zsh ─────────────────────────────────────────────────────────────────
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  info "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
  success "Oh My Zsh already installed"
fi

# ── Catppuccin ZSH theme ──────────────────────────────────────────────────────
THEME_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/catppuccin"
if [[ ! -d "$THEME_DIR" ]]; then
  info "Installing catppuccin oh-my-zsh theme..."
  git clone https://github.com/catppuccin/zsh-theme.git "$THEME_DIR"
else
  success "catppuccin theme already installed"
fi

# ── Dotfiles submodules (zsh-autosuggestions, zsh-syntax-highlighting) ────────
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$DOTFILES_DIR/.gitmodules" ]]; then
  info "Initialising git submodules..."
  git -C "$DOTFILES_DIR" submodule update --init --recursive
  success "Submodules initialised"
fi

# ── Tmux Plugin Manager (TPM) ─────────────────────────────────────────────────
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [[ ! -d "$TPM_DIR" ]]; then
  info "Installing TPM (tmux plugin manager)..."
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
  success "TPM installed — open tmux and press prefix+I to install plugins"
else
  success "TPM already installed"
fi

# ── fzf shell integration ─────────────────────────────────────────────────────
if [[ ! -f "$HOME/.fzf.zsh" ]]; then
  info "Setting up fzf shell integration..."
  /usr/share/doc/fzf/examples/install --key-bindings --completion --no-update-rc 2>/dev/null \
    || warn "fzf integration script not found — run: $(which fzf) --zsh > ~/.fzf.zsh manually"
fi

# ── Set zsh as default shell ───────────────────────────────────────────────────
if [[ "$SHELL" != "$(which zsh)" ]]; then
  info "Setting zsh as default shell..."
  chsh -s "$(which zsh)"
  success "Default shell changed to zsh (takes effect on next login)"
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
success "Setup complete! Manual steps remaining:"
echo "  1. Log out and back in (or: exec zsh) for shell change to take effect"
echo "  2. Symlink dotfiles if not already done (rake install from ~/.dotfiles)"
echo "  3. Open tmux and press prefix+I (Ctrl-a+I) to install tmux plugins"
echo "  4. Open nvim — LazyVim will auto-install plugins on first launch"
echo "  5. Run: mise use --global node@lts python@3.13 (or your preferred versions)"
echo "  6. Start PostgreSQL: sudo systemctl enable --now postgresql"
