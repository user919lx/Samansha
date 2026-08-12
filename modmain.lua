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
    local my_config = require("defs/test_config")
    NikkiFrameworkManager.Init(my_config, env)
end
