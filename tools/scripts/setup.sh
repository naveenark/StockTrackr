#!/bin/bash

# Store current config profile and shell
configProfile=~/.bash_profile
currentShell=bash

# Determine current shell and update config path
function get_current_shell() {
  if [[ $SHELL == "/bin/zsh" ]]; then
    configProfile=~/.zshrc
    currentShell=zsh
  else
    configProfile=~/.bash_profile
    currentShell=bash
  fi
  return 0
}

# Check if a command exists
function is_installed() {
  local command="$1"
  type "$command" >/dev/null 2>&1
  return $?
}

# Detect Apple Silicon
function is_apple_silicon() {
  [[ $(sysctl -n machdep.cpu.brand_string) =~ "Apple" ]]
  return $?
}

# Highlighted echo block
function highlighted_echo() {
  local message="$1"
  local dashline
  dashline=$(printf '%*s' "$(tput cols)" '' | tr ' ' '*')

  echo ""
  echo "$dashline"
  echo -e "$message"
  echo "$dashline"
  echo ""
  return 0
}

# Configure mise for current shell
function configure_mise_shell() {
  if command -v mise >/dev/null 2>&1 && ! grep -q "mise activate" "$configProfile"; then
    echo "eval \"\$(mise activate $currentShell)\"" >> "$configProfile"
  fi
  return 0
}

# Reload shell profile
function reload_shell_config() {
  highlighted_echo "🔁 Reloading your shell profile..."
  if [[ $currentShell == "zsh" ]]; then
    zsh -c "source '$configProfile'" >/dev/null 2>&1 || true
  else
    source "$configProfile" >/dev/null
  fi
  return 0
}

### --- Main Execution ---

get_current_shell

# Install Homebrew
if ! is_installed brew; then
  highlighted_echo "🍺 Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Configure path based on architecture
if is_apple_silicon; then
  highlighted_echo "💻 Apple Silicon detected"
  if [[ ":$PATH:" != *:"/opt/homebrew/bin":* ]]; then
    export PATH="/opt/homebrew/bin:$PATH"
    reload_shell_config
  fi
else
  highlighted_echo "💻 Intel-based Mac detected"
fi

# Install mise and tools from .tool-versions
if ! is_installed mise; then
  highlighted_echo "⬇️ Installing mise..."
  brew install mise

  highlighted_echo "🔍 Configuring mise..."
  configure_mise_shell
  reload_shell_config

  highlighted_echo "📦 Installing all tools from .tool-versions..."
  mise install
  reload_shell_config

elif is_installed mise; then
  highlighted_echo "📦 mise is already installed"

  highlighted_echo "📦 Installing all tools from .tool-versions..."
  mise install
  configure_mise_shell
  reload_shell_config
fi

# Install Mint
if ! is_installed mint; then
  highlighted_echo "🌱 Installing Mint..."
  brew install mint
fi

highlighted_echo "📦 Installing Mint dependencies..."
mint bootstrap

# Install xcstrings-tool via Homebrew (faster than Mint due to swift-syntax)
if ! is_installed xcstrings-tool; then
  highlighted_echo "🌐 Installing xcstrings-tool..."
  brew tap liamnichols/formulae
  brew install xcstrings-tool
fi

highlighted_echo "✅ Setup Complete! You're good to go 🚀"
