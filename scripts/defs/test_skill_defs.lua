-- scripts/profiles/test/nikki_test_skill.lua
local NEW_STATE_MAP = {
    ["default"] = "state_effect",
    ["state_effect"] = "state_skill",
    ["state_skill"] = "default",
}
local skills = {
    ["open_wheel"] = {
        name = "打开技能轮盘",
        client_only = true,
        client_fn = function(inst)
            if inst.components.talker then inst.components.talker:Say("打开技能轮盘！") end
            print("[Test] 打开技能轮盘！")
            if inst.replica.nikki_skillwheel then
                inst.replica.nikki_skillwheel:OpenWheel()
            end
        end,
    },
    --  ================
    --   State + Trigger 测试
    --  ================
    -- 切换形态
    ["state_switch"] = {
        fn = function(inst, params, def)
            local current_state = inst.components.nikki_state:GetState()
            local new_state = NEW_STATE_MAP[current_state] or "default"
            inst.components.nikki_state:SetState(new_state)
            print(string.format("[Test] 切换形态: %s -> %s", current_state, new_state))
            return true
        end,
    },
    -- 触发器 触发、覆盖和屏蔽
    ["state_test_key_override"] = {
        name = "测试按键覆盖",
        fn = function(inst, params, def)
            local name = def.name or "Unnamed Skill"
            if inst.components.talker then inst.components.talker:Say(string.format("技能触发：%s ", name)) end
            print("[Test] test_key_override 触发")
            return true
        end,
        default_triggers = {
            keys = {
                ["KEY_V"] = true
            }
        }
    },
    ["state_test_event_override"] = {
        name = "测试事件覆盖",
        fn = function(inst, params, def)
            local name = def.name or "Unnamed Skill"
            if inst.components.talker then inst.components.talker:Say(string.format("技能触发：%s ", name)) end
            print("[Test] test_event_override 触发")
            return true
        end,
        default_triggers = {
            events = {
                ["onhitother"] = true
            }
        }
    },
    ["state_test_event_override2"] = {
        name = "测试事件覆盖2",
        fn = function(inst, params, def)
            local target = params.target
            if target and target:IsValid() then
                local fx = SpawnPrefab("explode_small")
                fx.Transform:SetPosition(target.Transform:GetWorldPosition())
                return true
            end
        end,
        default_triggers = {
            events = {
                ["onhitother"] = true
            }
        }
    },
    ["state_test_action_override"] = {
        name = "测试动作覆盖",
        fn = function(inst, params, def)
            local name = def.name or "Unnamed Skill"
            if inst.components.talker then inst.components.talker:Say(string.format("技能触发：%s ", name)) end
            print("[Test] test_action_override 触发")
            return true
        end,
        default_triggers = {
            actions = {
                ["CHOP"] = true
            }
        }
    },
    ["state_test_action_override2"] = {
        name = "测试动作覆盖2",
        fn = function(inst, params, def)
            local target = params.target
            if target and target:IsValid() then
                local fx = SpawnPrefab("explosivehit")
                fx.Transform:SetPosition(target.Transform:GetWorldPosition())
                return true
            end
        end,
        default_triggers = {
            actions = {
                ["CHOP"] = true
            }
        }
    },

    --  ================
    --   Effect测试
    --  ================
    ["effect_test_basic"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_basic", inst)
            return true
        end,
    },
    ["effect_test_refresh"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_refresh", inst)
            return true
        end,
    },
    -- 测试用例: add 叠加模式
    ["effect_test_add"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_add", inst)
            return true
        end,
    },
    -- 测试用例: Toggle 互斥与智能免单机制
    ["effect_test_toggle"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_toggle", inst)
        end
    },
    ["effect_test_drain"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_drain_hunger", inst)
            inst.components.nikki_effect:Apply("eff_test_drain_sanity", inst)
            inst.components.nikki_effect:Apply("eff_test_drain_health", inst)
            inst.components.nikki_effect:Apply("eff_test_drain_mana", inst)
            inst.components.nikki_effect:Apply("eff_test_drain_spark", inst)
        end
    },
    ["effect_test_regen"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_regen_hunger", inst)
            inst.components.nikki_effect:Apply("eff_test_regen_sanity", inst)
            inst.components.nikki_effect:Apply("eff_test_regen_health", inst)
            inst.components.nikki_effect:Apply("eff_test_regen_mana", inst)
            inst.components.nikki_effect:Apply("eff_test_regen_spark", inst)
        end
    },

    --  ================
    --  Skill 测试
    --  ================

    -- 测试用例组: 功能执行测试
    ["test_skill_only_client"] = {
        name = "纯Client技能",
        required_tags = { "state_skill" },
        client_only = true,
        client_fn = function(inst, params, def)
            if inst.components.talker then inst.components.talker:Say("纯Client技能触发！") end
            print("[Test] 纯Client技能 打印信息")
            return true
        end,
        fn = function(inst, params, def)
            if inst.components.talker then inst.components.talker:Say("[错误]服务端不应执行该技能逻辑！") end
            print("[Test] Error 服务端不应执行该技能逻辑！")
            return true
        end,
    },
    ["test_skill_with_client"] = {
        name = "双端技能测试",
        required_tags = { "state_skill" },
        client_fn = function(inst, params, def)
            if inst.components.talker then inst.components.talker:Say("双端技能触发！") end
            local formatted_time = os.date("%Y-%m-%d %H:%M:%S", os.time())
            print(string.format("[Test] 双端技能测试 Client端打印 | 时间: %s", formatted_time))
            return inst:HasTag("with_server_tag")
        end,
        fn = function(inst, params, def)
            if inst.components.talker then inst.components.talker:Say("双端技能测试 Server端触发") end
            local formatted_time = os.date("%Y-%m-%d %H:%M:%S", os.time())
            print(string.format("[Test] 双端技能测试 Server端打印 | 时间: %s", formatted_time))
            return true
        end,
    },
    ["test_skill_only_server"] = {
        name = "纯Server技能测试",
        required_tags = { "state_skill" },
        fn = function(inst, params, def)
            if inst.components.talker then inst.components.talker:Say("服务端技能执行！") end
            print("[Test] 纯Server技能测试 仅限服务端打印此信息")
            return true
        end,
    },

    -- 测试用例: 资源消耗
    ["test_skill_cost"] = {
        cost = { res = "hunger", amount = 10 }, -- 释放时扣 10 饥饿
        fn = function(inst, params, def)
            local cost = def.cost
            print(string.format("[Test] 资源消耗技能触发！消耗: %s %d", cost.res, cost.amount))
            if inst:HasTag("no_cost") then
                if inst.components.talker then inst.components.talker:Say("临时测试 不扣除资源") end
                print("临时测试 不扣除资源")
                return false
            end
            return true
        end
    },
    -- 测试用例: 检索条件准入和射程范围
    ["test_skill_range"] = {
        name = "范围条件技能测试",
        cd = 5,                               -- 冷却时间 5 秒
        range = 15,
        required_tags = { "can_cast_range" }, -- 必须有该 tag 才能释放
        fn = function(inst, params, def)
            local name = def.name or "Unnamed Skill"
            print(string.format("[Test] %s 释放成功！", name))
            return true
        end
    },


    --  ================
    --  SkillWheel 测试
    --  ================
    -- 技能轮配置复杂的，可以选择在单独的文件中定义 wheel 配置，然后在这里引用
    ["shadow_prison"] = {
        name = "技能轮-暗影囚牢",
        cd = 10,
        cost = { res = "sanity", amount = 25 },
        fn = function(inst, params, def)
            local pos = params and params.pos
            if not pos then return false end
            print(string.format("[NikkiSkill] 囚牢施放位置 %s", tostring(pos)))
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
        end,
    },
    ["lunar_fire"] = {
        name = "技能轮-月焰",
        cd = 15,
        cost = { res = "sanity", amount = 25 },
        required_tags = { "state_effect" },
        fn = function(inst, params, def)
            if inst.components.rider and inst.components.rider:IsRiding() then
                return false, "CANT_SPELL_MOUNTED"
            end

            if inst.components.channelcaster and not inst.components.channelcaster:IsChanneling() then
                local fx = SpawnPrefab("flamethrower_fx")
                fx.entity:SetParent(inst.entity)
                fx:SetFlamethrowerAttacker(inst)

                local function EndLunarFire(fx, doer)
                    if doer.components.channelcaster then
                        doer.components.channelcaster:StopChanneling()
                    end
                end

                local endtask = fx:DoTaskInTime(TUNING.WILLOW_LUNAR_FIRE_TIME or 3, EndLunarFire, inst)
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
    ["skillwheel_instant"] = {
        name = "技能轮-瞬发技能示例",
        cd = 5,
        wheel = {
            instant = true, -- 顶层瞬发标志
            ui = {
                image = {
                    atlas = "images/inventoryimages.xml",
                    normal = "log.tex",
                },
            },
        },
        client_fn = function(inst, params, def)
            local name = def.name or "Unnamed Skill"
            print(string.format("[Test] Client端： %s 释放成功！", name))
            return true
        end,
        fn = function(inst, params, def)
            local name = def.name or "Unnamed Skill"
            print(string.format("[Test] Server端： %s 释放成功！", name))
            return true
        end
    },
}
-- 添加技能轮的触发技能 展示不同 state_tag 的动作动画
local SG_STATE_MAP = {
    ["book"] = { "book" },
    ["castspellmind"] = { "willow_ember" },
    ["remotecast_pre"] = { "remotecontrol" },
    ["commune_with_abigail"] = { "abigail_flower" },
    ["slingshot_special"] = { "slingshot" },
    ["combat_lunge_start"] = { "aoeweapon_lunge" },
    ["combat_leap_start"] = { "aoeweapon_leap" },
    ["combat_superjump_start"] = { "aoeweapon_leap", "superjump" },
    ["parry_pre"] = { "parryweapon" },
    ["blowdart_special"] = { "blowdart" },
    ["throw_line"] = { "throw_line" },
    ["castspell"] = {}, 
}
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
for state, state_tags in pairs(SG_STATE_MAP) do
        local skill_key = "skillwheel_state_" .. state
    skills[skill_key] = {
        name = string.format("技能轮-State示例(%s)", state),
        helptext = "帮助文本：技能轮-State示例",
        wheel = {
            ui = {
                image = {
                    atlas = "images/inventoryimages.xml",
                    normal = "log.tex",
                },
            },
            aoe = {
                state = state,
                allow_water = true,
                reticule = {
                    reticuleprefab = "reticuleaoe",
                    pingprefab = "reticuleaoeping",
                    targetfn = ReticuleTargetAllowWaterFn,
                }
            },
        },
        fn = function(inst, params, def)
            local name = def.name or "Unnamed Skill"
            local state = def.wheel and def.wheel.aoe and def.wheel.aoe.state
            print(string.format("[Test] Server端： %s 释放成功！ SG State: %s", name, state))
            return true
        end,
    }
end

-- 加载技能轮配置
local ok, skillwheels = pcall(require, "defs/test_skill_wheel_defs")
if ok and type(skillwheels) == "table" then
    for id, wheel_data in pairs(skillwheels) do
        if skills[id] then
            -- 本文件的wheel定义优先
            skills[id].wheel = skills[id].wheel or wheel_data
        end
    end
end



return skills
