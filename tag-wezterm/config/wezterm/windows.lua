local M = {}

-- local bash_path = "C:/Program Files/Git/usr/bin/bash.exe"
local bash_path = "D:/msys64/usr/bin/bash.exe"

local function file_exists(file_name)
    local success, err = io.open(file_name, "r")
    if success then
        success:close()
        return true
    else
        return false
    end
end

local function config_env(config)
    local p = (bash_path or ""):lower()

    if p:find("msys", 1, true) then
        config.set_environment_variables = {
            MSYSTEM = "UCRT64",
            MSYS2_PATH_TYPE = "inherit",
            MSYS = "winsymlinks:nativestrict",
            CHERE_INVOKING = "enabled_from_arguments",
        }
    elseif p:find("git", 1, true) then
        config.set_environment_variables = {
            MSYSTEM = "MINGW64",
            MSYS = "winsymlinks:nativestrict",
            CHERE_INVOKING = "enabled_from_arguments",
        }
    end
end

function M.apply(config)
    config.font_size = 13.0
    config.enable_tab_bar = true
    config.tab_bar_at_bottom = false
    config.hide_tab_bar_if_only_one_tab = false
    config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"
    config.color_scheme = 'Firefly Traditional'
    config.window_background_opacity = 0.7

    if file_exists(bash_path) then
        config.default_prog = { bash_path, "-l", "-i" }
        config_env(config)
    else
        config.default_prog = { 'powershell.exe' }
    end

    config.skip_close_confirmation_for_processes_named = {
        'cmd.exe',
        'bash.exe',
        'powershell.exe',
    }
end

return M
