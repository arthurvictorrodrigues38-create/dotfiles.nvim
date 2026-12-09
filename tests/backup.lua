local backup = require("dotfiles.core.backup")

backup.available_space = function()
    return 512 * 1024
end

local path = vim.fn.tempname()
local file = io.open(path, "w")
file:write("teste")
file:close()

local ok, err = backup.create(path)

print("Resultado:", ok)
print("Erro:", err)

os.remove(path)
