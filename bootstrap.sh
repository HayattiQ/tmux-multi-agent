#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMUX_CONF_SOURCE="$REPO_DIR/.tmux.conf"
TMUX_LOCAL_EXAMPLE="$REPO_DIR/.tmux.local.conf.example"
TPM_DIR="${HOME}/.tmux/plugins/tpm"

log() {
  printf '[bootstrap] %s\n' "$*"
}

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

install_tmux() {
  if have_cmd tmux; then
    return
  fi

  log "tmux が見つかりません。インストールを試みます。"

  if have_cmd brew; then
    brew install tmux
    return
  fi

  if have_cmd apt-get; then
    sudo apt-get update
    sudo apt-get install -y tmux
    return
  fi

  if have_cmd dnf; then
    sudo dnf install -y tmux
    return
  fi

  if have_cmd pacman; then
    sudo pacman -Sy --noconfirm tmux
    return
  fi

  log "サポート外のパッケージマネージャです。tmux を手動でインストールしてください。"
  exit 1
}

install_tpm() {
  if [ -d "$TPM_DIR/.git" ]; then
    log "TPM は既にインストール済みです。"
    return
  fi

  log "TPM をインストールします。"
  mkdir -p "$(dirname "$TPM_DIR")"
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
}

backup_if_exists() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    local backup="${target}.backup.$(date +%Y%m%d%H%M%S)"
    log "既存ファイルをバックアップ: $target -> $backup"
    mv "$target" "$backup"
  fi
}

link_file() {
  local source="$1"
  local target="$2"

  if [ -L "$target" ] && [ "$(readlink "$target")" = "$source" ]; then
    log "リンクは既に最新です: $target"
    return
  fi

  backup_if_exists "$target"
  ln -s "$source" "$target"
  log "リンク作成: $target -> $source"
}

main() {
  install_tmux

  if ! have_cmd git; then
    log "git が必要です。先に git をインストールしてください。"
    exit 1
  fi

  install_tpm
  link_file "$TMUX_CONF_SOURCE" "${HOME}/.tmux.conf"

  if [ ! -e "${HOME}/.tmux.local.conf" ]; then
    cp "$TMUX_LOCAL_EXAMPLE" "${HOME}/.tmux.local.conf"
    log "~/.tmux.local.conf を作成しました。PC ごとの設定を追記してください。"
  else
    log "~/.tmux.local.conf は既存のため変更しません。"
  fi

  log "セットアップ完了。次の手順:"
  log "1) tmux を起動"
  log "2) Prefix + I でプラグインをインストール (デフォルト Prefix = Ctrl-a)"
}

main "$@"
