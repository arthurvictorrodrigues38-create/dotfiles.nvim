#!/bin/sh

set -eu

VERSION="0.2.0"

INSTALL_LAZYVIM=0
YES=0

while [ "$#" -gt 0 ]; do
    case "$1" in
        -y|--yes)
            YES=1
            ;;
        -h|--help)
            printf "dotfiles.nvim %s\nUso: install.sh [opções]\n  -h, --help          Mostra esta ajuda\n  -v, --version       Mostra a versão\n  -y, --yes           Instala dependências sem perguntar\n  --install-lazyvim   Instala o LazyVim Starter\n" "$VERSION"
            exit 0
            ;;
        -v|--version)
            echo "dotfiles.nvim $VERSION"
            exit 0
            ;;
        --install-lazyvim)
            INSTALL_LAZYVIM=1
            ;;
        *)
            echo "Opção desconhecida: $1" >&2
            exit 1
            ;;
    esac
    shift
done

PROJECT_DIR=$(CDPATH= cd "$(dirname "$0")" && pwd)

DATA_DIR="${XDG_DATA_HOME:-"$HOME/.local/share"}"
INSTALL_DIR="$DATA_DIR/dotfiles.nvim"

CONFIG_DIR="${XDG_CONFIG_HOME:-"$HOME/.config"}/nvim"
PLUGIN_DIR="$CONFIG_DIR/lua/plugins"
SPEC_FILE="$PLUGIN_DIR/dotfiles.lua"

if [ "$INSTALL_LAZYVIM" -eq 1 ] && [ -e "$CONFIG_DIR" ]; then
    echo "Configuração do Neovim já existe: $CONFIG_DIR" >&2
    echo "Faça backup antes de instalar o LazyVim." >&2
    exit 1
fi



MISSING=""
command -v git >/dev/null 2>&1 || MISSING="$MISSING git"
command -v nvim >/dev/null 2>&1 || MISSING="$MISSING neovim"
command -v awk >/dev/null 2>&1 || MISSING="$MISSING gawk"

if [ -n "$MISSING" ] && [ "$YES" -ne 1 ]; then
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

for cmd in git nvim cp awk; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "Dependência não encontrada: $cmd" >&2
        exit 1
    }
done
. "$PROJECT_DIR/lib/version.sh"
if ! dotfiles_nvim_version_supported "$(nvim --version | head -n 1)"; then
    echo "Neovim incompatível. Versão mínima exigida: 0.11.2." >&2
    exit 1
fi


if [ -e "$INSTALL_DIR" ] || [ -e "$SPEC_FILE" ]; then
    echo "Instalação existente detectada. Nada foi sobrescrito." >&2
    exit 1
fi

if [ "$INSTALL_LAZYVIM" -eq 1 ]; then
    echo "Instalando LazyVim Starter..."
    mkdir -p "$(dirname "$CONFIG_DIR")"
    git clone https://github.com/LazyVim/starter "$CONFIG_DIR"
fi

mkdir -p "$DATA_DIR" "$PLUGIN_DIR" "$INSTALL_DIR/lua"
cp -R "$PROJECT_DIR/lua/." "$INSTALL_DIR/lua/"

printf "%s\n" "return {" "    dir = \"$INSTALL_DIR\"," "    name = \"dotfiles.nvim\"," "    lazy = false," "    config = function()" "        require(\"dotfiles\").setup()" "    end," "}" > "$SPEC_FILE"
echo "dotfiles.nvim instalado com sucesso!"
