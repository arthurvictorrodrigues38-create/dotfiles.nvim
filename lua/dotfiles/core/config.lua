local M = {}

M.nvim_config_dir = vim.fn.stdpath("config")

M.user_config_dir = vim.env.XDG_CONFIG_HOME or vim.fn.expand("~/.config")

M.supported_shells = { "bash", "zsh", "fish", "ash" }

M.shell_config_files = {
    bash = { ".bashrc", ".bash_profile", ".profile" },
    zsh = { ".zshrc", ".zprofile", ".zshenv" },
    fish = { "fish/config.fish" },
    ash = { ".profile" },
}

return M
