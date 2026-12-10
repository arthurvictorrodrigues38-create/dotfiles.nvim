#!/bin/sh

. "$(dirname "$0")/../lib/version.sh"

for version in 0.9.5 0.11.1 0.11.2 0.12.2; do
    if dotfiles_nvim_version_supported "NVIM v$version"; then
        echo "$version: compatível"
    else
        echo "$version: incompatível"
    fi
done
