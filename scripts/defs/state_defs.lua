-- scripts/defs/state_defs.lua
local states = {
    -- 基础状态
    default = {
        visuals = { build = "samansha" },
        tags = { "samansha" },
        badges = { "mana" },
        skills = {
            "brisk",         -- 被动：高移速，回蓝扣血
            "chop_enhance",  -- 主动：动作拦截
            "samansha_hit",  -- 被动：攻击吸血
            "to_flower",     -- 主动：切形态
            "shadow_prison", -- 轮盘：范围指定
            "lunar_fire",    -- 轮盘：方向指定
            "range_skill"    --自动远程攻击
        },
        triggers = {
            actions = {
                CHOP = "chop_enhance"
            },
            events = {
                onhitother = "samansha_hit"
            },
            keys = {
                KEY_Z = "to_flower",
                KEY_V = "range_skill",
            },
            wheel = {
                "shadow_prison",
                "lunar_fire"
            }
        }
    },

    -- 花形态
    flower = {
        visuals = { build = "samansha_flower" },
        tags = { "samansha_flower" },
        badges = { "spark", "mana" },
        skills = {
            "wind_edge",      -- 被动：高攻击，回血扣蓝
            "flower_defense", -- 被动：受击反伤
            "to_default"      -- 主动：切形态
        },
        triggers = {
            events = {
                attacked = "flower_defense"
            },
            keys = {
                KEY_Z = "to_default"
            }
            -- 演示：此形态没有 wheel，按 X 打开轮盘会提示空或被拦截
        }
    },
}

return states
