#!/usr/bin/env bash
set -euo pipefail

# Don't rely on the shell env: this may run before .bash_env_vars.sh is ever sourced
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

mkdir -p ~/.local/bin
mkdir -p ~/kod/clones

sudo apt update
sudo apt upgrade -y
sudo apt install build-essential -y
sudo apt install eza -y
sudo apt install tmux -y

# Install neovim
if ! command -v nvim &>/dev/null; then
  echo "Installing neovim..."
  curl -Lo "$WORKDIR/nvim.tar.gz" https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
  tar xzf "$WORKDIR/nvim.tar.gz" -C "$WORKDIR"
  # Keep the whole release dir: nvim needs its runtime (share/nvim/runtime) next to the binary
  mkdir -p ~/.local/opt
  rm -rf ~/.local/opt/nvim
  mv "$WORKDIR/nvim-linux-x86_64" ~/.local/opt/nvim
  ln -sf ~/.local/opt/nvim/bin/nvim ~/.local/bin/nvim
  echo "neovim installed"
else
  echo "nvim already installed, skipping"
fi

# Starship
echo "Installing Starship..."
curl -sS https://starship.rs/install.sh | bash

# Lazydocker
echo "Installing/updating lazydocker..."
curl https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash

# Lazygit
if ! command -v lazygit &>/dev/null; then
  echo "Installing lazygit..."
  LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | \grep -Po '"tag_name": *"v\K[^"]*')
  LAZYGIT_ARCH=$(uname -m | sed -e 's/aarch64/arm64/')
  curl -Lo "$WORKDIR/lazygit.tar.gz" "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_Linux_${LAZYGIT_ARCH}.tar.gz"
  tar xf "$WORKDIR/lazygit.tar.gz" -C "$WORKDIR"
  mv -f "$WORKDIR/lazygit" ~/.local/bin/lazygit
  echo "lazygit installed"
else
  echo "lazygit already installed, skipping"
fi

# Fzf
if [ -d "$XDG_DATA_HOME/fzf" ]; then
  echo "Updating fzf..."
  git -C "$XDG_DATA_HOME/fzf" pull
else
  echo "Cloning fzf..."
  git clone --depth 1 https://github.com/junegunn/fzf.git "$XDG_DATA_HOME/fzf"
fi
echo "Installing fzf..."
"$XDG_DATA_HOME/fzf/install" --bin

# Git Flow
if ! command -v git-flow &>/dev/null; then
  echo "Installing git-flow..."
  curl -Lo "$WORKDIR/gitflow-installer.sh" https://raw.github.com/nvie/gitflow/develop/contrib/gitflow-installer.sh
  chmod +x "$WORKDIR/gitflow-installer.sh"
  (cd "$WORKDIR" && sudo ./gitflow-installer.sh)
  echo "git-flow installed"
else
  echo "git-flow already installed, skipping"
fi

# Hetzner-Zero-Trust-VPS
HETZNER_DIR=~/kod/clones/Hetzner-Zero-Trust-VPS
if [ -d "$HETZNER_DIR/.git" ]; then
  echo "Updating Hetzner-Zero-Trust-VPS..."
  git -C "$HETZNER_DIR" pull
else
  echo "Cloning Hetzner-Zero-Trust-VPS..."
  git clone https://github.com/marton-harangi/Hetzner-Zero-Trust-VPS.git "$HETZNER_DIR"
fi
chmod +x "$HETZNER_DIR"/*.sh

# bat
sudo apt install bat -y
ln -sf /usr/bin/batcat ~/.local/bin/bat

# fd
sudo apt install fd-find -y
ln -sf "$(which fdfind)" ~/.local/bin/fd

sudo apt-get install ripgrep -y
sudo apt install fastfetch -y || echo "fastfetch is not in this Ubuntu release, skipping"
sudo apt install ncdu -y
sudo apt install python3-pip -y

curl -fsSL https://opencode.ai/install | bash

# zoxide
if ! command -v zoxide &>/dev/null; then
  echo "Installing zoxide..."
  curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
else
  echo "zoxide already installed, skipping"
fi

# fnm (install dir matches FNM_PATH in .bashrc; shell setup is already in .bashrc)
if [ ! -x "$XDG_DATA_HOME/fnm/fnm" ]; then
  echo "Installing fnm..."
  curl -fsSL https://fnm.vercel.app/install | bash -s -- --install-dir "$XDG_DATA_HOME/fnm" --skip-shell
else
  echo "fnm already installed, skipping"
fi

# Yazi
if ! command -v yazi &>/dev/null; then
  echo "Installing yazi..."
  sudo apt install unzip -y
  YAZI_TARGET="$(uname -m)-unknown-linux-gnu"
  curl -Lo "$WORKDIR/yazi.zip" "https://github.com/sxyazi/yazi/releases/latest/download/yazi-${YAZI_TARGET}.zip"
  unzip -q "$WORKDIR/yazi.zip" -d "$WORKDIR"
  mv -f "$WORKDIR/yazi-${YAZI_TARGET}/yazi" "$WORKDIR/yazi-${YAZI_TARGET}/ya" ~/.local/bin/
  echo "yazi installed"
else
  echo "yazi already installed, skipping"
fi

# Openers/previewers used by yazi.toml
sudo apt install zathura libimage-exiftool-perl imv mediainfo mpv ffmpeg -y

# Ubuntu's imv package only ships imv-wayland/imv-x11; link the launcher as `imv`
if ! command -v imv &>/dev/null && [ -x /usr/libexec/imv/imv ]; then
  ln -sfn /usr/libexec/imv/imv ~/.local/bin/imv
fi

# ImageMagick 7 (`magick`), used by yazi previews and photo-info; apt only has v6
if ! command -v magick &>/dev/null; then
  echo "Installing ImageMagick 7..."
  IM_VERSION="$(curl -fsSL https://api.github.com/repos/ImageMagick/ImageMagick/releases/latest | grep '"tag_name"' | cut -d'"' -f4)"
  IM_NAME="ImageMagick-${IM_VERSION}-portable-Q16-HDRI-linux-x64"
  curl -fsSLo "$WORKDIR/imagemagick.tar.xz" "https://github.com/ImageMagick/ImageMagick/releases/download/${IM_VERSION}/${IM_NAME}.tar.xz"
  mkdir -p ~/.local/opt
  tar xf "$WORKDIR/imagemagick.tar.xz" -C ~/.local/opt
  ln -sfn ~/.local/opt/"$IM_NAME" ~/.local/opt/imagemagick
  ln -sfn ~/.local/opt/imagemagick/bin/magick ~/.local/bin/magick
  echo "ImageMagick ${IM_VERSION} installed"
else
  echo "magick already installed, skipping"
fi

# WSL-only tools
if grep -qi microsoft /proc/version; then
  if ! command -v wsl-open &>/dev/null; then
    echo "Installing wsl-open..."
    curl -fsSLo ~/.local/bin/wsl-open https://raw.githubusercontent.com/4U6U57/wsl-open/master/wsl-open.sh
    chmod +x ~/.local/bin/wsl-open
  else
    echo "wsl-open already installed, skipping"
  fi

  # /etc/wsl.conf (takes effect after `wsl --shutdown`)
  if ! cmp -s ~/.config/wsl.conf /etc/wsl.conf; then
    echo "Installing /etc/wsl.conf..."
    [ ! -f /etc/wsl.conf ] || sudo cp /etc/wsl.conf /etc/wsl.conf.bak
    sudo install -m 644 ~/.config/wsl.conf /etc/wsl.conf
  fi
fi

# diff-so-fancy (git pager and `git add -p` filter)
if ! command -v diff-so-fancy &>/dev/null; then
  echo "Installing diff-so-fancy..."
  curl -fsSLo ~/.local/bin/diff-so-fancy https://github.com/so-fancy/diff-so-fancy/releases/latest/download/diff-so-fancy
  chmod +x ~/.local/bin/diff-so-fancy
else
  echo "diff-so-fancy already installed, skipping"
fi

# difftastic (used by `git difftool`)
if ! command -v difft &>/dev/null; then
  echo "Installing difftastic..."
  curl -Lo "$WORKDIR/difft.tar.gz" "https://github.com/Wilfred/difftastic/releases/latest/download/difft-$(uname -m)-unknown-linux-gnu.tar.gz"
  tar xzf "$WORKDIR/difft.tar.gz" -C "$WORKDIR"
  mv -f "$WORKDIR/difft" ~/.local/bin/difft
else
  echo "difftastic already installed, skipping"
fi

# GitHub CLI
if ! command -v gh &>/dev/null; then
  echo "Installing gh..."
  sudo mkdir -p -m 755 /etc/apt/keyrings
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
  sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  sudo apt update
  sudo apt install gh -y
else
  echo "gh already installed, skipping"
fi

# uv (PATH is already set in .bash_env_vars.sh)
if ! command -v uv &>/dev/null && [ ! -x ~/.local/bin/uv ]; then
  echo "Installing uv..."
  curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
else
  echo "uv already installed, skipping"
fi

# uv tools
for tool in ruff ty; do
  ~/.local/bin/uv tool install "$tool"
done

# Claude Code
if [ ! -x ~/.local/bin/claude ]; then
  echo "Installing Claude Code..."
  curl -fsSL https://claude.ai/install.sh | bash
else
  echo "Claude Code already installed, skipping"
fi

# yt-dlp
if [ ! -x ~/.local/bin/yt-dlp ]; then
  echo "Installing yt-dlp..."
  curl -fLo "$WORKDIR/yt-dlp" https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp
  install -m 755 "$WORKDIR/yt-dlp" ~/.local/bin/yt-dlp
else
  echo "yt-dlp already installed, skipping"
fi

# localias (pinned to 2.x; 3.0 is a major release)
if [ ! -x ~/.local/bin/localias ]; then
  echo "Installing localias..."
  curl -fLo "$WORKDIR/localias" 'https://github.com/peterldowns/localias/releases/download/v2.2.0%2Bcommit.d73df9b/localias-linux-amd64'
  install -m 755 "$WORKDIR/localias" ~/.local/bin/localias
  # lets it listen on 80/443 without root
  sudo setcap cap_net_bind_service=+eip ~/.local/bin/localias
else
  echo "localias already installed, skipping"
fi

# lazyssh
if [ ! -x ~/.local/bin/lazyssh ]; then
  echo "Installing lazyssh..."
  curl -fLo "$WORKDIR/lazyssh.tar.gz" https://github.com/Adembc/lazyssh/releases/latest/download/lazyssh_Linux_x86_64.tar.gz
  tar xzf "$WORKDIR/lazyssh.tar.gz" -C "$WORKDIR" lazyssh
  install -m 755 "$WORKDIR/lazyssh" ~/.local/bin/lazyssh
else
  echo "lazyssh already installed, skipping"
fi

# tclip (no prebuilt releases: build it with a temporary Go that is deleted with $WORKDIR)
if [ ! -x ~/.local/bin/tclip ]; then
  echo "Building tclip..."
  GO_VERSION=$(curl -fsSL 'https://go.dev/VERSION?m=text' | sed -n 1p)
  curl -fLo "$WORKDIR/go.tar.gz" "https://go.dev/dl/${GO_VERSION}.linux-$(dpkg --print-architecture).tar.gz"
  tar xzf "$WORKDIR/go.tar.gz" -C "$WORKDIR"
  env -u GOROOT XDG_CONFIG_HOME="$WORKDIR/go-config" GOPATH="$WORKDIR/gopath" GOCACHE="$WORKDIR/go-build" \
    GOBIN="$HOME/.local/bin" GOFLAGS=-modcacherw CGO_ENABLED=0 \
    "$WORKDIR/go/bin/go" install github.com/tailscale-dev/tclip/cmd/tclip@latest
else
  echo "tclip already installed, skipping"
fi

# Tailscale
if ! command -v tailscale &>/dev/null; then
  echo "Installing Tailscale..."
  curl -fsSL https://tailscale.com/install.sh | sh
else
  echo "tailscale already installed, skipping"
fi

# Docker Engine with buildx and compose plugins
if ! command -v docker &>/dev/null; then
  echo "Installing Docker..."
  curl -fsSL https://get.docker.com | sh
  sudo usermod -aG docker "$(id -un)"
else
  echo "docker already installed, skipping"
fi

# Node and global npm packages (through fnm)
export PATH="$XDG_DATA_HOME/fnm:$PATH"
eval "$(fnm env --shell bash)"
fnm install 22
fnm default 22
fnm use 22
npm install -g @dokploy/cli defuddle knap

# Yazi plugins and flavors listed in ~/.config/yazi/package.toml
if command -v ya &>/dev/null || [ -x ~/.local/bin/ya ]; then
  echo "Installing yazi plugins..."
  PATH="$HOME/.local/bin:$PATH" ya pkg install
  # relative-motions still calls ya.mgr_emit, which yazi 26 renamed to ya.emit
  RM_MAIN=~/.config/yazi/plugins/relative-motions.yazi/main.lua
  [ -f "$RM_MAIN" ] && sed -i 's/ya\.mgr_emit(/ya.emit(/g' "$RM_MAIN"
fi
