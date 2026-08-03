-- 官方指示器函数引用
local function LineReticuleTargetFn(inst)
    if ThePlayer and ThePlayer.components.playercontroller ~= nil then
        return Vector3(ThePlayer.entity:LocalToWorldSpace(5, 0, 0))
    end
end
local function LineReticuleUpdatePositionFn(inst, pos, reticule, ease, smoothing, dt)
    if ThePlayer == nil then return end
    reticule.Transform:SetPosition(ThePlayer.Transform:GetWorldPosition())
    local rotation = reticule:GetAngleToPoint(inst.components.reticule.targetpos)
    if ease and dt then
        local current_rotation = reticule.Transform:GetRotation()
        rotation = Lerp(current_rotation, current_rotation + ReduceAngle(rotation - current_rotation), dt * smoothing)
    end
    reticule.Transform:SetRotation(rotation)
end
local function EndLunarFire(fx, doer)
    if doer.components.channelcaster then
        doer.components.channelcaster:StopChanneling()
    end
end
local skills = {
    -- ============================================
    -- 全局常驻技能 (由 config 注入)
    -- ============================================
    open_skill_wheel = {
        on_client_cast = function(inst)
            if inst.replica.nikki_skillwheel then
                inst.replica.nikki_skillwheel:OpenWheel()
            end
            return false -- 纯客机行为，拦截 RPC
        end,
    },

    -- 演示 Toggle 开关技能：V 键爆发模式
    power_mode = {
        name = "爆发!",
        is_toggle = true,
        cost = {
            resource = "spark",
            when = "drain",
            rate = 1, -- 每秒耗电 5
            min_start = 10,
        },
        bonus = {
            atk = 2.0,         -- 攻击力翻倍
            health_regen = -1, -- 每秒掉血 1
        },
        on_active = function(inst, def)
            inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
            return true
        end,
        on_deactive = function(inst, def)
            if inst.components.talker then inst.components.talker:Say("脱力...") end
            inst.AnimState:ClearBloomEffectHandle()
            return true
        end,
    },

    -- ============================================
    -- Default 形态专属技能
    -- ============================================

    -- 复合被动：提升移速，缓慢回蓝，缓慢掉饱食度
    brisk = {
        bonus = {
            spd = 1.3,
            mana_regen = 2,
            hunger_regen = -0.5,
        },
    },
    range_skill = {
        range = 10,
        on_cast = function(inst, params, def)
            print("[Component NikkiSkill] range_skill 施放")
        end
    },

    -- 动作触发：强化砍树，每次额外扣减饱食度
    chop_enhance = {
        cost = {
            resource = "hunger",
            amount = 1,
            when = "cast",
        },
        on_cast = function(inst, params, def)
            if inst.components.talker then inst.components.talker:Say("砍树加速！") end
            -- 如果目标是树，直接强行多执行一次砍击
            if params.target and params.target.components.workable then
                params.target.components.workable:WorkedBy(inst, 4)
                local fx = SpawnPrefab("explosivehit")
                fx.Transform:SetPosition(params.target.Transform:GetWorldPosition())
            end
            return true
        end,
    },

    -- 事件触发：攻击吸血 (on_hit)
    samansha_hit = {
        cost = {
            resource = "mana",
            amount = 5,
            when = "hit", -- 只有触发并命中时扣蓝
        },
        on_hit = function(inst, params, def)
            local damage = params.damage or 0
            if damage > 0 and inst.components.health then
                -- 汲取造成伤害的 20% 恢复生命值
                inst.components.health:DoDelta(damage * 0.2)
                return true
            end
            return false
        end,
    },

    -- 切形态：到 flower
    to_flower = {
        on_cast = function(inst)
            inst.components.nikki_state:SetState("flower")
            return true
        end,
    },
    -- 轮盘技能 1：AOE 范围囚牢
    shadow_prison = {
        name = "囚牢",
        cost = { resource = "sanity", amount = 15 },
        ui = {
            -- 借用原版暗影燃料贴图作为图标
            atlas = "images/inventoryimages.xml",
            normal = "nightmarefuel.tex",
            anim_tag = "book",
            reticule = {
                reticuleprefab = "reticuleaoe",
                pingprefab = "reticuleaoeping",
            }
        },
        on_cast = function(inst, params)
            local pos = params.pos
            if pos then
                print("[Component NikkiSkill] 囚牢施放位置 %s", tostring(pos))
                local spell = SpawnPrefab("shadow_pillar_spell")
                spell.caster = inst
                spell.item = inst.spell_caster
                local platform = TheWorld.Map:GetPlatformAtPoint(pos.x, pos.z)
                if platform ~= nil then
                    spell.entity:SetParent(platform.entity)
                    spell.Transform:SetPosition(platform.entity:WorldToLocalSpace(pos:Get()))
                else
                    spell.Transform:SetPosition(pos:Get())
                end
                return true
            end
            return false
        end,
    },
    -- 轮盘技能 2：方向喷火
    lunar_fire = {
        name = "月焰",
        cost = { resource = "spark", amount = 20 },
        ui = {
            -- 借用原版木头贴图作为图标
            atlas = "images/inventoryimages.xml",
            normal = "log.tex",
            anim_tag = "throw_line",
            reticule = {
                reticuleprefab = "reticuleline",
                pingprefab = "reticulelineping",
                targetfn = LineReticuleTargetFn,
                updatepositionfn = LineReticuleUpdatePositionFn,
            }
        },
        on_cast = function(inst, params)
            if inst.components.rider and inst.components.rider:IsRiding() then
                return false, "CANT_SPELL_MOUNTED"
            end
            if inst.components.channelcaster and
                not inst.components.channelcaster:IsChanneling()
            then
                local fx = SpawnPrefab("flamethrower_fx")
                fx.entity:SetParent(inst.entity)
                fx:SetFlamethrowerAttacker(inst)
                local endtask = fx:DoTaskInTime(TUNING.WILLOW_LUNAR_FIRE_TIME, EndLunarFire, inst)
                fx:ListenForEvent("stopchannelcast", function()
                    if fx then
                        endtask:Cancel()
                        fx:KillFX()
                        fx = nil
                    end
                end, inst)
                if inst.components.channelcaster:StartChanneling() then
                    return true
                end
                fx:Remove()
            end
            return false
        end,
    },

    -- ============================================
    -- Flower 形态专属技能
    -- ============================================
    -- 复合被动：提升攻击力，缓慢回血，缓慢掉蓝
    wind_edge = {
        bonus = {
            atk = 1.5,
            health_regen = 1,
            mana_regen = -2,
        },
    },
    -- 事件触发：受击反伤 (on_hurt)
    flower_defense = {
        cost = {
            resource = "sanity",
            amount = 5,
            when = "hurt",
        },
        on_hurt = function(inst, params, def)
            local attacker = params.attacker
            -- 受到攻击时，对攻击者造成反击真实伤害
            if attacker and attacker.components.combat then
                attacker.components.combat:GetAttacked(inst, 20)
                -- 借用原版电火花特效
                local fx = SpawnPrefab("sparks")
                fx.Transform:SetPosition(attacker.Transform:GetWorldPosition())
                return true
            end
            return false
        end,
    },
    -- 切形态：到 default
    to_default = {
        on_cast = function(inst)
            inst.components.nikki_state:SetState("default")
            return true
        end,
    },
}

return skills
