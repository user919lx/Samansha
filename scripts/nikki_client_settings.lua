local json = require("json")

local FILE_NAME = "nikki_skill_framework_client_settings"

-- 默认设置
local settings = {
    show_range = true, -- 默认显示射程
}

local NikkiClientSettings = {}

-- 保存配置到本地磁盘 (client_save/{FILE_NAME})
function NikkiClientSettings.Save()
    local success, str = pcall(json.encode, settings)
    if success then
        TheSim:SetPersistentString(FILE_NAME, str, false)
    end
end

-- 从本地磁盘读取配置
function NikkiClientSettings.Load()
    TheSim:GetPersistentString(FILE_NAME, function(load_success, str)
        if load_success and str and str ~= "" then
            local success, data = pcall(json.decode, str)
            if success and type(data) == "table" then
                for k, v in pairs(data) do
                    settings[k] = v
                end
            end
        end
    end)
end

-- Getter / Setter 接口
function NikkiClientSettings.GetShowRange()
    return settings.show_range
end

function NikkiClientSettings.SetShowRange(val)
    settings.show_range = val
    NikkiClientSettings.Save() -- 每次修改立刻持久化落盘
end

function NikkiClientSettings.ToggleShowRange()
    NikkiClientSettings.SetShowRange(not settings.show_range)
    return settings.show_range
end

-- 模块加载时自动读取本地配置
NikkiClientSettings.Load()

return NikkiClientSettings
