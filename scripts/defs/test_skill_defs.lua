-- scripts/profiles/test/nikki_test_skill.lua
local NEW_STATE_MAP = {
    ["default"] = "state_effect",
    ["state_effect"] = "state_skill",
    ["state_skill"] = "default",
}
return {
    ["open_wheel"] = {
        name = "打开技能轮盘",
        client_only = true,
        on_client_cast = function(inst)
            if inst.components.talker then inst.components.talker:Say("打开技能轮盘！") end
            print("[Test] 打开技能轮盘！")
            -- if inst.replica.nikki_skillwheel then
            --     inst.replica.nikki_skillwheel:OpenWheel()
            -- end
        end,
        fn = function(inst)
            print("[Test] 服务端不应执行该技能逻辑！")
            return true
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
    ["skill_test_effect_basic"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_basic", inst)
            return true
        end,
    },
    ["skill_test_effect_refresh"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_refresh", inst)
            return true
        end,
    },
    -- 测试用例: add 叠加模式
    ["skill_test_effect_add"] = {
        fn = function(inst, params, def)
            inst.components.nikki_effect:Apply("eff_test_add", inst)
            return true
        end,
    },

    --  ================
    --  Skill 测试
    --  ================

    -- 测试用例组1: 功能执行测试 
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

    -- 测试用例组2: 资源消耗测试
    ["test_skill_cost"] = {
        cost = { resource = "hunger", amount = 10 }, -- 释放时扣 10 饥饿
        client_fn = function(inst)
            -- 模拟客机瞬发特效，用于测试服务端验资失败时，预测是否会穿帮
            if inst.SpawnChild then
                local fx = SpawnPrefab("explode_small")
                fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
            end
            return true
        end,
        fn = function(inst)
            print("[Test] 服务端验资 10 饥饿通过，真实逻辑执行。")
            return true
        end
    },

    -- 测试用例 3: Toggle 互斥与智能免单机制
    ["skill_toggle_test"] = {
        cost = { resource = "mana", amount = 50 }, -- 开启扣 50，关闭应免费
        toggle = { "eff_test_add" },
    },

    -- 测试用例 4: 检索范围扩张与条件准入
    ["skill_range_test"] = {
        range = 15,                          -- 挂载后，角色的 max_range 应扩张到 15
        required_tags = { "can_cast_this" }, -- 必须有该 tag 才能释放
        fn = function(inst)
            print("[Test] 大范围条件技能释放成功！")
            return true
        end
    },

    -- 测试用例 5: 动作劫持测试 (配合形态的 compiled_triggers 使用)
    ["skill_action_hook"] = {
        fn = function(inst, params)
            print("[Test] 原生动作被成功劫持！目标: ", params.target)
            return true
        end
    }
}
