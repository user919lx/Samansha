-- scripts/profiles/test/nikki_test_state.lua
local states = {
    -- 基础形态：作为继承模板
    ["basic"] = {
        skills = {
            "state_switch",
            "state_test_key_override",
            "state_test_event_override",
            "state_test_event_override2",
            "state_test_action_override",
            "state_test_action_override2",

            -- 技能轮盘测试
            "open_wheel",
            "shadow_prison",
            "lunar_fire",
            "skillwheel_instant",
        },
        triggers = {
            keys = {
                ["KEY_Z"] = "state_switch", -- Z 切换形态
                ["KEY_X"] = "open_wheel",   -- Z 切换形态
            }
        }
    },
    -- 默认空状态：什么都不做，用于测试切回后的“脏数据清理”
    ["default"] = {
        -- 测试默认build不填 自动根据prefab名设置build
        -- 不写任何 triggers 和 skills，依赖基础形态的继承
    },
    ["state_effect"] = {
        -- 测试build为函数
        visuals = {
            build = function(inst)
                return "willow"
            end
        },
        badges = { "mana", "spark" },
        tags = { "state_effect" },
        effects = {
            "eff_test_default",
            "eff_test_custom_mod"
        },
        skills = {
            "effect_test_basic",
            "effect_test_refresh",
            "effect_test_add",
            "effect_test_toggle",
            "effect_test_drain",
            "effect_test_regen",
        },
        triggers = {
            keys = {
                ["KEY_R"] = "effect_test_basic",   -- R 触发 基础 Effect 测试
                ["KEY_T"] = "effect_test_refresh", -- T 触发 刷新模式 Effect 测试
                ["KEY_G"] = "effect_test_add",     -- G 触发 叠加模式 Effect 测试
                ["KEY_H"] = "effect_test_toggle",
                ["KEY_V"] = false,                 --   屏蔽  KEY_V 按键技能
                ["KEY_B"] = "effect_test_drain",   -- B 触发 消耗资源测试
                ["KEY_N"] = "effect_test_regen",   -- N 触发 回复资源测试
            },
            events = {
                ["onhitother"] = {
                    ["state_test_event_override"] = true,  -- 追加/保留
                    ["state_test_event_override2"] = false -- 精准剔除
                },
            },
            actions = {
                ["CHOP"] = {
                    ["state_test_action_override"] = true,  -- 追加/保留
                    ["state_test_action_override2"] = false -- 精准剔除
                }
            }
        }
    },
    ["state_skill"] = {
        visuals = { build = "samansha_flower" },
        badges = {  "spark" , "mana" },
        skills = {
            "test_skill_only_client",
            "test_skill_with_client",
            "test_skill_only_server",
            "test_skill_cost",
            "test_skill_range"
        },
        tags = { "state_skill", "can_cast_range" },
        triggers = {
            keys = {
                ["KEY_X"] = "state_test_key_override", -- 由默认的V改成X触发
                ["KEY_R"] = "test_skill_only_client",  --
                ["KEY_T"] = "test_skill_with_client",  --
                ["KEY_G"] = "test_skill_only_server",  --
                ["KEY_V"] = "test_skill_cost",         --
                ["KEY_B"] = "test_skill_range",        -- B 触发 范围条件技能测试
            },
            events = {
                ["onhitother"] = "state_test_action_override2"
            },
            actions = {
                ["CHOP"] = "state_test_event_override2"
            }
        }
    }
}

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

for state, state_tags in pairs(SG_STATE_MAP) do
    local skill_key = "skillwheel_state_" .. state
    table.insert(states["basic"].skills, skill_key)
end



return states
