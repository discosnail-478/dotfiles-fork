#!/usr/bin/env bash
set -euo pipefail

# ── Helpers ───────────────────────────────────────────────────────────────────
info() { printf "  \033[0;34m→\033[0m %s\n" "$*"; }
success() { printf "  \033[0;32m✓\033[0m %s\n" "$*"; }
warn() { printf "  \033[0;33m⚠\033[0m %s\n" "$*"; }

# ── Xcode CLI tools ───────────────────────────────────────────────────────────
if ! xcode-select -p &>/dev/null; then
  info "Installing Xcode Command Line Tools..."
  xcode-select --install
  read -rp "  Press Enter once the install completes..."
else
  success "Xcode CLI tools already installed"
fi

# ── Homebrew ──────────────────────────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  success "Homebrew already installed"
fi

info "Updating Homebrew..."
brew update --quiet

# ── Formulae ──────────────────────────────────────────────────────────────────
formulae=(
  # Shell
  zsh
  starship   # prompt — eval "$(starship init zsh)" in zshrc
  oh-my-posh # not used but harmless; omz is installed separately below

  # Runtime manager (replaces rbenv + pyenv)
  mise # eval "$(mise activate zsh)" in zprofile

  # Editor
  neovim
  tree-sitter-cli # needed by nvim treesitter
  lazygit         # LazyVim git integration

  # Terminal multiplexer
  tmux
  reattach-to-user-namespace # tmux clipboard on macOS

  # Fuzzy finding / search (LazyVim / telescope deps)
  fzf
  ripgrep # rg — used by telescope live_grep
  fd      # used by telescope find_files

  # Languages & runtimes
  elixir
  erlang
  node
  python@3.13
  go

  # Databases
  postgresql@17

  # Package managers
  pnpm

  # Git / GitHub
  git
  gh        # GitHub CLI
  git-delta # nicer git diffs (optional but common)

  # Dev productivity
  the_silver_searcher # ag — referenced in .vimrc (ag.vim)
  ctags               # alias mktag in zshrc
  thefuck             # README install, alias fuck() in old zshrc
  wget                # alias scrape= in zshrc; README install step
  jq
  tree
  htop

  # Tmux clipboard / yank support
  # (tmux-yank plugin uses pbcopy natively on macOS — no extra formula needed)
)

info "Installing Homebrew formulae..."
for formula in "${formulae[@]}"; do
  # skip comment lines
  [[ "$formula" == \#* ]] && continue
  if brew list --formula "$formula" &>/dev/null; then
    success "$formula already installed"
  else
    info "Installing $formula..."
    brew install "$formula"
  fi
done

# ── Casks ─────────────────────────────────────────────────────────────────────
casks=(
  ghostty     # terminal — your primary terminal
  claude-code # AI coding tool
  deskflow    # KVM software — share keyboard/mouse across machines
)

info "Installing Homebrew casks..."
for cask in "${casks[@]}"; do
  if brew list --cask "$cask" &>/dev/null; then
    success "$cask already installed"
  else
    info "Installing $cask..."
    brew install --cask "$cask"
  fi
done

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
  "$(brew --prefix)/opt/fzf/install" --key-bindings --completion --no-update-rc
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
success "Setup complete! Manual steps remaining:"
echo "  1. Symlink dotfiles if not already done (rake install from ~/.dotfiles)"
echo "  2. Open tmux and press prefix+I (Ctrl-a+I) to install tmux plugins"
echo "  3. Open nvim — LazyVim will auto-install plugins on first launch"
echo "  4. Run: mise use --global node@lts python@3.13 (or your preferred versions)"
echo "  5. Start PostgreSQL: brew services start postgresql@17"
