Assets = {
    -- widgets
    Asset("ANIM", "anim/manabadge.zip"),
    Asset("ANIM", "anim/sparkbadge.zip"),
}
PrefabFiles = {
    "samansha",
}

AddModCharacter("samansha", "FEMALE")



local NikkiFrameworkManager = require("nikki_framework_manager")
if NikkiFrameworkManager then
    local my_config = GLOBAL.require("defs/test_config")
    NikkiFrameworkManager.Init(my_config, env)
    print("[Nikki Example Mod Samansha] 成功将配置注入 Nikki Framework！")
end
