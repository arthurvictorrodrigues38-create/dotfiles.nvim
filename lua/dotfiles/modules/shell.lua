local M = {}

local shells = require("dotfiles.core.config").supported_shells

function M.list_shells()
    local available = {}

    for _, name in ipairs(shells) do
        if vim.fn.executable(name) == 1 then
            table.insert(available, {
                name = name,
                path = vim.fn.exepath(name),
            })
        end
    end

    return available
end

function M.get_current_shell()
    local handle = io.popen("ps -e -o pid=,ppid=,comm=")
    if not handle then
        return nil, "Cannot read process list"
    end

    local processes = {}

    for line in handle:lines() do
        local pid, ppid, name = line:match("^%s*(%d+)%s+(%d+)%s+(.+)$")
        if pid then
            processes[tonumber(pid)] = {
                pid = tonumber(pid),
                ppid = tonumber(ppid),
                name = name,
            }
        end
    end

    local ok, _, code = handle:close()
    if not ok then
        return nil, "Failed to read process list (exit code: " .. tostring(code) .. ")"
    end

    local current = processes[vim.fn.getpid()]
    if not current then
        return nil, "Current process not found"
    end

    local supported = {}
    for _, name in ipairs(shells) do
        supported[name] = true
    end

    while current and current.ppid ~= 0 do
        current = processes[current.ppid]
        if not current then
            break
        end

        local name = current.name:match("([^/]+)$")
        if supported[name] then
            return {
                name = name,
                path = vim.fn.exepath(name),
                pid = current.pid,
            }
        end
    end

    return nil, "No supported shell found"
end

function M.list_config_files(shell_name)
    local config = require("dotfiles.core.config")
    local files = config.shell_config_files[shell_name]

    if not files then
        return nil, "Unsupported shell"
    end

    local found = {}

    for _, file in ipairs(files) do
        local path = vim.fn.expand("~/" .. file)

        if vim.fn.filereadable(path) == 1 then
            table.insert(found, path)
        end
    end

    return found
end

function M.open_menu()
    local available = M.list_shells()
    local current, shell_error = M.get_current_shell()
    local lines = { "          SHELL", "" }

    for _, shell in ipairs(available) do
        local marker = current and current.name == shell.name and " *" or ""
        table.insert(lines, "  " .. shell.name .. marker)
        table.insert(lines, "    " .. shell.path)
    end

    if shell_error then
        table.insert(lines, "")
        table.insert(lines, "  Erro: " .. shell_error)
    else
        table.insert(lines, "")
        table.insert(lines, "  * Shell atual")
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
