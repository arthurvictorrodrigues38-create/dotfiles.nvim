local M = {}

M.config_dir = require("dotfiles.core.config").user_config_dir

function M.list_configs()
    local entries = {}

    local handle = vim.loop.fs_scandir(M.config_dir)
    if not handle then
        return nil, "Cannot read config directory"
    end

    while true do
        local name, kind = vim.loop.fs_scandir_next(handle)
        if not name then
            break
        end

        table.insert(entries, {
            name = name,
            type = kind,
            path = M.config_dir .. "/" .. name,
        })
    end

    table.sort(entries, function(a, b)
        return a.name:lower() < b.name:lower()
    end)

    return entries
end

function M.open_menu()
    local entries, err = M.list_configs()
    local lines = { "          SISTEMA", "" }

    if not entries then
        table.insert(lines, "  Erro: " .. err)
    else
        for _, entry in ipairs(entries) do
            table.insert(lines, "  " .. entry.name .. " [" .. entry.type .. "]")
        end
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
