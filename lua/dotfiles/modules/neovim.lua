local M = {}

M.config_dir = vim.fs.normalize(require("dotfiles.core.config").nvim_config_dir)

function M.list_files(dir)
    dir = vim.fs.normalize(dir or M.config_dir)

    local root = M.config_dir
    local prefix = root .. "/"

    if dir ~= root and dir:sub(1, #prefix) ~= prefix then
        return nil, "Directory outside Neovim config"
    end

    if vim.fn.isdirectory(dir) ~= 1 then
        return nil, "Directory does not exist"
    end

    local entries = {}

    for _, name in ipairs(vim.fn.readdir(dir)) do
        local path = dir .. "/" .. name

        table.insert(entries, {
            name = name,
            path = path,
            is_dir = vim.fn.isdirectory(path) == 1,
        })
    end

    table.sort(entries, function(a, b)
        if a.is_dir ~= b.is_dir then
            return a.is_dir
        end

        return a.name:lower() < b.name:lower()
    end)

    return entries
end

function M.show_storage_warning(path)
    local buf = vim.api.nvim_create_buf(false, true)

    local lines = {
        " Sem armazenamento para backup!",
        "",
        " Por favor, libere armazenamento",
        " ou edite o arquivo sem backup.",
        "",
        " [L] Liberar armazenamento",
        " [S] Editar sem backup",
    }

    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

    local width = 48
    local height = #lines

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
    vim.keymap.set("n", "l", function()
        vim.api.nvim_win_close(win, true)
    end, { buffer = buf, nowait = true })

    vim.keymap.set("n", "q", function()
        vim.api.nvim_win_close(win, true)
    end, { buffer = buf, nowait = true })

    vim.keymap.set("n", "s", function()
        local confirm_buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_lines(confirm_buf, 0, -1, false, {
            " ATENCAO: EDITAR SEM BACKUP",
            "",
            " O arquivo original nao tera copia",
            " de seguranca.",
            "",
            " [Y] Confirmar",
            " [N] Cancelar",
        })
        local confirm_win = vim.api.nvim_open_win(confirm_buf, true, {
            relative = "editor",
            width = 42,
            height = 7,
            col = math.floor((vim.o.columns - 42) / 2),
            row = math.floor((vim.o.lines - 7) / 2),
            style = "minimal",
            border = "rounded",
        })
        vim.api.nvim_buf_set_option(confirm_buf, "modifiable", false)
        vim.keymap.set("n", "y", function()
            if not path or path == "" then
                vim.notify("Caminho do arquivo nao informado", vim.log.levels.ERROR)
                return
            end
            vim.api.nvim_win_close(confirm_win, true)
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
            end
            vim.cmd("edit " .. vim.fn.fnameescape(path))
        end, { buffer = confirm_buf, nowait = true })

        vim.keymap.set("n", "n", function()
            vim.api.nvim_win_close(confirm_win, true)
        end, { buffer = confirm_buf, nowait = true })
        vim.keymap.set("n", "q", function()
            vim.api.nvim_win_close(confirm_win, true)
        end, { buffer = confirm_buf, nowait = true })
    end, { buffer = buf, nowait = true })

    return buf, win
end

function M.edit_file(path)
    local backup = require("dotfiles.core.backup")
    local ok, result = backup.create(path)

    if ok then
        vim.cmd("edit " .. vim.fn.fnameescape(path))
        return true
    end

    if result == "INSUFFICIENT_STORAGE" then
        M.show_storage_warning(path)
        return false, result
    end

    vim.notify("Falha no backup: " .. tostring(result), vim.log.levels.ERROR)
    return false, result
end

function M.open_browser()
    local dir = M.config_dir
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
        local files, err = M.list_files(dir)

        if not files then
            vim.notify(err, vim.log.levels.ERROR)
            return
        end

        entries = files
        local lines = { " NEOVIM: " .. dir, "" }

        for _, entry in ipairs(entries) do
            local prefix = entry.is_dir and "[DIR] " or "[FILE] "
            table.insert(lines, prefix .. entry.name)
        end

        vim.bo[buf].modifiable = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.bo[buf].modifiable = false
        vim.api.nvim_win_set_cursor(win, { 3, 0 })
    end

    vim.keymap.set("n", "q", function()
        vim.api.nvim_win_close(win, true)
    end, { buffer = buf })

    vim.keymap.set("n", "<CR>", function()
        local index = vim.api.nvim_win_get_cursor(win)[1] - 2
        local entry = entries[index]

        if not entry then
            return
        end

        if entry.is_dir then
            dir = entry.path
            render()
        else
            vim.api.nvim_win_close(win, true)
            M.edit_file(entry.path)
        end
    end, { buffer = buf })

    vim.keymap.set("n", "h", function()
        if dir ~= M.config_dir then
            dir = vim.fn.fnamemodify(dir, ":h")
            render()
        end
    end, { buffer = buf })

    render()
    return buf, win
end

return M
