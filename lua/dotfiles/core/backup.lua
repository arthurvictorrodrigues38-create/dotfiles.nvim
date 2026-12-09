local M = {}

function M.check_file(path)
    local stat = vim.uv.fs_stat(path)

    if not stat then
        return false, "File does not exist"
    end

    if stat.type ~= "file" then
        return false, "Not a regular file"
    end

    local file = io.open(path, "rb")
    if not file then
        return false, "Cannot read file"
    end

    file:close()
    return true
end

M.MIN_FREE_SPACE = 1024 * 1024

function M.create(path)
    local ok, err = M.check_file(path)

    if not ok then
        return false, err
    end

    local free_space, space_err = M.available_space(path)
    if not free_space then
        return false, space_err
    end
    local stat = vim.uv.fs_stat(path)
    if not stat then
        return false, "Cannot get file size"
    end
    if free_space < stat.size + M.MIN_FREE_SPACE then
        return false, "INSUFFICIENT_STORAGE"
    end

    local timestamp = os.date("%Y%m%d-%H%M%S")
    local backup_path = path .. "." .. timestamp .. ".bak"
    local suffix = 1
    while vim.uv.fs_stat(backup_path) do
        backup_path = path .. "." .. timestamp .. "-" .. suffix .. ".bak"
        suffix = suffix + 1
    end

    local input = io.open(path, "rb")
    if not input then
        return false, "Cannot open original file"
    end

    local content = input:read("*a")
    input:close()

    local output = io.open(backup_path, "wb")
    if not output then
        return false, "Cannot create backup"
    end

    local write_ok, write_err = output:write(content)
    local close_ok, close_err = output:close()

    if not write_ok or not close_ok then
        os.remove(backup_path)
        return false, "Backup write failed: " .. tostring(write_err or close_err)
    end

    return true, backup_path
end

function M.available_space(path)
    local handle = io.popen("df -Pk " .. vim.fn.shellescape(path) .. " 2>/dev/null")
    if not handle then
        return nil, "Cannot check disk space"
    end
    local output = handle:read("*a")
    local success, _, code = handle:close()
    if not success then
        return nil, "Cannot check disk space (df exit code: " .. tostring(code) .. ")"
    end
    local available = output:match("[^\n]+\n[^\n]+%s+(%d+)%s+%d+%%")
    if not available then
        return nil, "Cannot parse disk space"
    end
    return tonumber(available) * 1024
end

function M.format_size(bytes)
    if bytes >= 1024 ^ 3 then
        return string.format("%.2f GB", bytes / 1024 ^ 3)
    end

    return string.format("%.0f MB", bytes / 1024 ^ 2)
end

return M
