#!/bin/sh

set -eu

PROJECT_DIR=$(CDPATH= cd "$(dirname "$0")" && pwd)

DATA_DIR="${XDG_DATA_HOME:-"$HOME/.local/share"}"
INSTALL_DIR="$DATA_DIR/dotfiles.nvim"

CONFIG_DIR="${XDG_CONFIG_HOME:-"$HOME/.config"}/nvim"
PLUGIN_DIR="$CONFIG_DIR/lua/plugins"
SPEC_FILE="$PLUGIN_DIR/dotfiles.lua"



MISSING=""
command -v git >/dev/null 2>&1 || MISSING="$MISSING git"
command -v nvim >/dev/null 2>&1 || MISSING="$MISSING neovim"

if [ -n "$MISSING" ]; then
    printf "Dependências ausentes:%s\n" "$MISSING"
    printf "Deseja instalá-las? [y/N] "
    read -r answer
    case "$answer" in
        y|Y|yes|YES) ;;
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

if [ -n "$MISSING" ]; then
    run_privileged() {
        if [ "$(id -u)" -eq 0 ]; then
            "$@"
        elif command -v sudo >/dev/null 2>&1; then
            sudo "$@"
        elif command -v doas >/dev/null 2>&1; then
            doas "$@"
        else
            echo "É necessário acesso administrativo." >&2
            exit 1
        fi
    }

    case "$PKG_MANAGER" in
        apk) run_privileged apk add $MISSING ;;
        apt-get)
            run_privileged apt-get update
            run_privileged apt-get install -y $MISSING
            ;;
        pacman) run_privileged pacman -Sy --needed --noconfirm $MISSING ;;
    esac
fi

for cmd in git nvim cp; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "Dependência não encontrada: $cmd" >&2
        exit 1
    }
done

if [ -e "$INSTALL_DIR" ] || [ -e "$SPEC_FILE" ]; then
    echo "Instalação existente detectada. Nada foi sobrescrito." >&2
    exit 1
fi

mkdir -p "$DATA_DIR" "$PLUGIN_DIR" "$INSTALL_DIR"
cp -R "$PROJECT_DIR/lua/." "$INSTALL_DIR/"

printf "%s\n" "return {" "    dir = \"$INSTALL_DIR\"," "    name = \"dotfiles.nvim\"," "    lazy = false," "    config = function()" "        require(\"dotfiles\").setup()" "    end," "}" > "$SPEC_FILE"
echo "dotfiles.nvim instalado com sucesso!"
