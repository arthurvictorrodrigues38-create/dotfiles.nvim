dotfiles_nvim_version_supported() {
    printf '%s\n' "$1" | awk '
        {
            sub(/^NVIM v/, "")
            split($0, version, ".")
            major = version[1] + 0
            minor = version[2] + 0
            patch = version[3] + 0

            if (major > 0 || minor > 11 || (minor == 11 && patch >= 2))
                exit 0

            exit 1
        }
    '
}
