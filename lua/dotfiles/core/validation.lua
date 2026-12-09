local M = {}

function M.is_valid_path(path)
    return type(path) == "string" and path ~= "" and not path:find("%z")
end

function M.is_regular_file(path)
    if not M.is_valid_path(path) then
        return false
    end

    local stat = vim.uv.fs_stat(path)
    return stat ~= nil and stat.type == "file"
end

function M.is_directory(path)
    if not M.is_valid_path(path) then
        return false
    end

    local stat = vim.uv.fs_stat(path)
    return stat ~= nil and stat.type == "directory"
end

return M
