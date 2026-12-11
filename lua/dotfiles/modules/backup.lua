local M = {}

local neovim = require("dotfiles.modules.neovim")
local backup = require("dotfiles.core.backup")

function M.open_browser()
    local dir = neovim.config_dir
    local buf = vim.api.nvim_create_buf(false, true)
    local width, height = 60, 20

    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        col = math.floor((vim.o.columns - width) / 2),
        row = math.floor((vim.o.lines - height) / 2),
        style = "minimal",
        border = "rounded",
    })

    local entries = {}

    local function render()
        local files, err = neovim.list_files(dir)

        if not files then
            vim.notify(err, vim.log.levels.ERROR)
            return
        end

        entries = files
        local lines = { " BACKUP: " .. dir, "", " [ENTER] Abrir / Criar backup", " [H] Voltar", "" }

        for _, entry in ipairs(entries) do
            local prefix = entry.is_dir and "[DIR] " or "[FILE] "
            table.insert(lines, prefix .. entry.name)
        end

        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.bo[buf].modifiable = false
        vim.api.nvim_win_set_cursor(win, { 6, 0 })
    end

    vim.keymap.set("n", "q", function()
        vim.api.nvim_win_close(win, true)
    end, { buffer = buf })

    vim.keymap.set("n", "<CR>", function()
        local index = vim.api.nvim_win_get_cursor(win)[1] - 5
        local entry = entries[index]

        if not entry then
            return
        end

        if entry.is_dir then
            dir = entry.path
            render()
            return
        end

        local ok, result = backup.create(entry.path)

        if ok then
            vim.notify("Backup criado: " .. result, vim.log.levels.INFO)
        else
            vim.notify("Falha no backup: " .. tostring(result), vim.log.levels.ERROR)
        end
    end, { buffer = buf })

    vim.keymap.set("n", "h", function()
        if dir ~= neovim.config_dir then
            dir = vim.fn.fnamemodify(dir, ":h")
            render()
        end
    end, { buffer = buf })

    render()
    return buf, win
end

return M
