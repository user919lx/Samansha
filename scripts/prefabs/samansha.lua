local MakePlayerCharacter = require "prefabs/player_common"

local assets = {
    -- build
    Asset("ANIM", "anim/samansha.zip"),
    Asset("ANIM", "anim/samansha_flower.zip"),
    Asset("ANIM", "anim/ghost_samansha_build.zip"),
    -- 存档图标
    Asset("ATLAS", "images/saveslot_portraits/samansha.xml"),
    Asset("ATLAS", "bigportraits/samansha.xml"),     -- 大肖像 选人界面用
    Asset("ATLAS", "images/map_icons/samansha.xml"), -- 地图图标
    -- avatars是图标，以下分别对应 计分版图标、幽灵下计分版图标以及物品栏右下角自我检查图标
    Asset("ATLAS", "images/avatars/avatar_samansha.xml"),
    Asset("ATLAS", "images/avatars/avatar_ghost_samansha.xml"),
    Asset("ATLAS", "images/avatars/self_inspect_samansha.xml")
}

---common_postinit
local common_postinit = function(inst)
    inst:AddTag("samansha")
    inst.MiniMapEntity:SetIcon("samansha.tex")
end
local master_postinit = function(inst)
    -- 选择人物的声音
    inst.soundsname = "willow"

    -- 三围设定
    inst.components.hunger:SetMax(300)
    inst.components.sanity:SetMax(300)
    inst.components.health:SetMaxHealth(300)

    inst:AddComponent("nikki_spark")
    inst.components.nikki_spark.max = 300
    inst:AddComponent("nikki_mana")
    inst.components.nikki_mana.max = 500
end

return MakePlayerCharacter("samansha", {}, assets, common_postinit,
    master_postinit)
