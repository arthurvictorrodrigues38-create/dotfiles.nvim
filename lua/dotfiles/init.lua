local M = {}

function M.open()
    local buf = vim.api.nvim_create_buf(false, true)

    local lines = {
        "          DOTFILES.NVIM",
        "",
        "  [N] Neovim",
        "  [S] Shell",
        "  [G] Git",
        "  [Y] Sistema",
        "  [B] Backup",
        "",
        "  [Q] Sair",
    }

    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

    local width, height = 38, #lines

    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2),
        style = "minimal",
        border = "rounded",
    })

    vim.api.nvim_buf_set_option(buf, "modifiable", false)

    vim.keymap.set("n", "q", function()
        vim.api.nvim_win_close(win, true)
    end, { buffer = buf, nowait = true })

    vim.keymap.set("n", "n", function()
        vim.api.nvim_win_close(win, true)
        require("dotfiles.modules.neovim").open_browser()
    end, { buffer = buf, nowait = true })

    vim.keymap.set("n", "s", function()
        vim.api.nvim_win_close(win, true)
        require("dotfiles.modules.shell").open_menu()
    end, { buffer = buf, nowait = true })

    vim.keymap.set("n", "g", function()
        vim.api.nvim_win_close(win, true)
        require("dotfiles.modules.git").open_menu()
    end, { buffer = buf, nowait = true })

    vim.keymap.set("n", "y", function()
        vim.api.nvim_win_close(win, true)
        require("dotfiles.modules.system").open_menu()
    end, { buffer = buf, nowait = true })

    vim.keymap.set("n", "b", function()
        vim.api.nvim_win_close(win, true)
        require("dotfiles.modules.backup").open_browser()
    end, { buffer = buf, nowait = true })
    return buf, win
end

function M.setup()
    vim.api.nvim_create_user_command("Dotfiles", function()
        M.open()
    end, {})
end

return M
