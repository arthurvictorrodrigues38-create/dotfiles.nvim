local M = {}

function M.exists(path)
    return vim.uv.fs_stat(path) ~= nil
end

function M.is_file(path)
    local stat = vim.uv.fs_stat(path)
    return stat ~= nil and stat.type == "file"
end

function M.is_dir(path)
    local stat = vim.uv.fs_stat(path)
    return stat ~= nil and stat.type == "directory"
end

return M
