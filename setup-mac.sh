#!/usr/bin/env bash
set -euo pipefail

echo "🚀 Starting fresh Mac setup..."

# --- Install Xcode CLI ---
if ! xcode-select -p &>/dev/null; then
    echo "🛠 Installing Xcode Command Line Tools..."
    xcode-select --install || true
fi

# --- Install Homebrew ---
if ! command -v brew &>/dev/null; then
    echo "🍺 Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# --- Clone dotfiles ---
DOTFILES_DIR="$HOME/dotfiles"
if [ ! -d "$DOTFILES_DIR" ]; then
    echo "📂 Cloning dotfiles..."
    git clone git@github.com:yourname/dotfiles.git "$DOTFILES_DIR"
else
    echo "📂 Dotfiles repo already exists, pulling latest..."
    cd "$DOTFILES_DIR" && git pull
fi
cd "$DOTFILES_DIR"

# --- Brew Bundle ---
echo "📦 Installing apps via Brewfile..."
brew bundle --file="$DOTFILES_DIR/Brewfile"

# --- Symlink dotfiles ---
echo "🔗 Linking dotfiles with stow..."
stow .

# --- FZF extras ---
if [ -d "$(brew --prefix)/opt/fzf" ]; then
    echo "⚡ Installing fzf key bindings..."
    "$(brew --prefix)/opt/fzf/install" --all --no-bash --no-fish
fi

echo "✅ Setup complete!"
echo "➡️  Restart your terminal or run: exec zsh"

