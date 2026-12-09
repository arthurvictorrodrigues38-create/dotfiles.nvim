#!/bin/sh

set -eu

PROJECT_DIR=$(CDPATH= cd "$(dirname "$0")" && pwd)

DATA_DIR="${XDG_DATA_HOME:-"$HOME/.local/share"}"
INSTALL_DIR="$DATA_DIR/dotfiles.nvim"

CONFIG_DIR="${XDG_CONFIG_HOME:-"$HOME/.config"}/nvim"
PLUGIN_DIR="$CONFIG_DIR/lua/plugins"
SPEC_FILE="$PLUGIN_DIR/dotfiles.lua"



if ! command -v git >/dev/null 2>&1 ||
   ! command -v nvim >/dev/null 2>&1 ||
   ! command -v cp >/dev/null 2>&1; then
    printf "Algumas dependências estão ausentes. Deseja tentar instalá-las? [y/N] "
    read -r answer

    case "$answer" in
        y|Y|yes|YES) echo "Autorização recebida." ;;
        *) echo "Instalação cancelada."; exit 1 ;;
    esac
fi

if command -v apk >/dev/null 2>&1; then
    PKG_MANAGER=apk
elif command -v apt-get >/dev/null 2>&1; then
    PKG_MANAGER=apt-get
elif command -v pacman >/dev/null 2>&1; then
    PKG_MANAGER=pacman
else
    echo "Sistema não suportado." >&2
    exit 1
fi

echo "Gerenciador detectado: $PKG_MANAGER"
