Assets = {
    -- widgets
    Asset("ANIM", "anim/manabadge.zip"),
    Asset("ANIM", "anim/sparkbadge.zip"),
}
PrefabFiles = {
    "samansha",
}
-- AddReplicableComponent("nikki_mana")
-- AddReplicableComponent("nikki_spark")

AddModCharacter("samansha", "FEMALE")


-- local BADGE_SPACING = 62 -- 与 Combined Status 三围徽章间距一致
-- local function AddExtraStatusWidget(self)
--     if self.owner and self.owner:HasTag("samansha") then
--         local sx, sy = self.stomach:GetPositionXYZ()
--         local dir = sx < 0 and -1 or 1
--         local NikkiPanel = require("widgets/nikki_panel")
--         self.nikki_panel = self:AddChild(NikkiPanel(self.owner, dir, BADGE_SPACING))
--         self.nikki_panel:SetPosition(sx + dir * BADGE_SPACING, sy, 0)
--     end
-- end
-- if not GLOBAL.TheNet:IsDedicated() then
--     AddClassPostConstruct("widgets/statusdisplays", AddExtraStatusWidget)
-- end

local NikkiFrameworkManager = require("nikki_framework_manager")
if NikkiFrameworkManager then
    local my_config = GLOBAL.require("defs/test_config")
    NikkiFrameworkManager.Init(my_config, env)
    print("[Nikki Example Mod Samansha] 成功将配置注入 Nikki Framework！")
end
