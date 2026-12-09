local M = {}

local settings = {
    "user.name",
    "user.email",
    "core.editor",
    "init.defaultBranch",
}

function M.get_config_status()
    local result = {}

    for _, key in ipairs(settings) do
        local value = vim.fn.system({ "git", "config", "--global", "--get", key })

        result[key] = vim.v.shell_error == 0 and "Configurado" or "Não configurado"
    end

    return result
end

function M.open_menu()
    local status = M.get_config_status()
    local lines = { "          GIT", "" }

    for _, key in ipairs(settings) do
        table.insert(lines, "  " .. key)
        table.insert(lines, "    " .. status[key])
    end

    table.insert(lines, "")
    table.insert(lines, "  [Q] Voltar")

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false

    local width, height = 48, #lines
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2),
        style = "minimal",
        border = "rounded",
    })

    vim.keymap.set("n", "q", function()
        vim.api.nvim_win_close(win, true)
    end, { buffer = buf, nowait = true })
end

return M
