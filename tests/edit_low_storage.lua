local backup = require("dotfiles.core.backup")
local module = require("dotfiles.modules.neovim")

backup.available_space = function()
    return 512 * 1024
end

local path = "/tmp/dotfiles-low-storage-test.lua"
local file = io.open(path, "w")
file:write("Teste de pouco armazenamento\n")
file:close()

module.edit_file(path)
