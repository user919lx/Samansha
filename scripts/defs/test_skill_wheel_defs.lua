local ICON_SCALE = 0.6

--------------------------------------------------------------------------
-- 瞄准圈 (Reticule) 辅助计算函数
--------------------------------------------------------------------------
local function ReticuleTargetAllowWaterFn()
    local player = ThePlayer
    if player == nil then
        return Vector3(0, 0, 0)
    end
    local ground = TheWorld.Map
    local pos = Vector3()
    for radius = 7, 0, -.25 do
        pos.x, pos.y, pos.z = player.entity:LocalToWorldSpace(radius, 0, 0)
        if ground:IsPassableAtPoint(pos.x, 0, pos.z, true) and not ground:IsGroundTargetBlocked(pos) then
            return pos
        end
    end
    return pos
end

local function LineReticuleTargetFn(inst)
    if ThePlayer and ThePlayer.components.playercontroller ~= nil and ThePlayer.components.playercontroller.isclientcontrollerattached then
        return Vector3(ThePlayer.entity:LocalToWorldSpace(5, 0, 0))
    end
end

local function LineReticuleMouseTargetFn(inst, mousepos)
    if mousepos == nil then
        return
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local dx = mousepos.x - x
    local dz = mousepos.z - z
    local length_squared = dx * dx + dz * dz
    if length_squared <= 0 then
        return inst.components.reticule.targetpos
    end

    local scale = 6.5 / math.sqrt(length_squared)
    return Vector3(x + dx * scale, 0, z + dz * scale)
end

local function LineReticuleUpdatePositionFn(inst, pos, reticule, ease, smoothing, dt)
    if ThePlayer == nil then
        return
    end

    reticule.Transform:SetPosition(ThePlayer.Transform:GetWorldPosition())
    local rotation = reticule:GetAngleToPoint(inst.components.reticule.targetpos)
    if ease and dt then
        local current_rotation = reticule.Transform:GetRotation()
        rotation = Lerp(current_rotation, current_rotation + ReduceAngle(rotation - current_rotation), dt * smoothing)
    end
    reticule.Transform:SetRotation(rotation)
end

--------------------------------------------------------------------------
-- 轮盘 UI 与瞄准圈映射字典
--------------------------------------------------------------------------

return {
    ["shadow_prison"] = {
        ui = {
            image = {
                atlas = "images/spell_icons.xml",
                normal = "shadow_pillars.tex",
            },
        },
        aoe = {
            allow_water = true,
            reticule = {
                reticuleprefab = "reticuleaoe",
                pingprefab = "reticuleaoeping",
                targetfn = ReticuleTargetAllowWaterFn,
            }
        },

    },
    ["lunar_fire"] = {
        -- [顶层] 动作与游戏逻辑
        ui = {
            widget_scale = ICON_SCALE,
            anim = {
                bank = "spell_icons_willow",
                build = "spell_icons_willow",
                anims = {
                    idle = { anim = "lunar_fire" },
                    focus = { anim = "lunar_fire_focus", loop = true },
                    down = { anim = "lunar_fire_pressed" },
                    cooldown = { anim = "lunar_fire_cooldown" },
                },
                cooldowncolor = { 1, 0.5, 0.5, 0.5 },
            },
        },
        aoe = {
            state = "castspellmind",
            allow_water = true,
            deploy_radius = 0,
            reticule = {
                reticuleprefab = "reticuleline",
                pingprefab = "reticulelineping",
                mousetargetfn = LineReticuleMouseTargetFn,
                targetfn = LineReticuleTargetFn,
                updatepositionfn = LineReticuleUpdatePositionFn,
            },
        },

    },
}
