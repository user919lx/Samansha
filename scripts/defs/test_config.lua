return {
    ["samansha"] = {
        effect = "defs/test_effect_defs",
        skill = "defs/test_skill_defs",
        state = "defs/test_state_defs",
        prefabs = { "samansha", "wilson" },
        default_state = "default", -- 指定出生时的初始形态
        basic_state = "basic",     -- 指定所有形态的基础形态
        custom_resources = {
            ["mana"] = {
                component = { name = "nikki_mana" } -- 极简写法
            },
            ["spark"] = {
                component = {
                    name = "nikki_spark",
                }
            }
        }
    },
}
