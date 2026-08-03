return {
    ["samansha"] = {
        skill = "defs/skill_defs",
        state = "defs/state_defs",
        prefabs = { "samansha" },
        default = {
            state = "default",
            -- 永久默认加载的技能池（无论怎么切形态都不会丢）
            skills = {
                "open_skill_wheel",
                "power_mode"
            },
            -- 永久生效的全局触发器（将由 Manager 自动混入到每个 State 中）
            triggers = {
                keys = {
                    KEY_X = "open_skill_wheel", -- 全局按 X 呼出轮盘
                    KEY_B = "power_mode",       -- 全局按 V 开启/关闭爆发模式
                }
            }
        }
    },
}
