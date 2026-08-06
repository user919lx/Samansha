return {
    ["samansha"] = {
        effect = "defs/test_effect_defs",
        skill = "defs/test_skill_defs",
        state = "defs/test_state_defs",
        prefabs = { "samansha", "wilson" },
        default_state = "default", -- 指定出生时的初始形态
        basic_state = "basic",     -- 指定所有形态的基础形态
        custom_resources = {
            -- 【极简写法】：全套按规范，只需提供组件名和 UI 贴图
            ["mana"] = {
                component = { name = "nikki_mana" },
                -- ui参数约定：
                -- build = bank = "{res_id}badge" (比如这里是manabadge)时，
                -- 可省略 build 和 bank。此项表示资源Badge的对应Build和Bank
                -- anim = "anim" 时，可以省略 anim，对应显示百分比的anim名
                -- 如果完全按照约定，可以简写为true，框架在初始化配置时会自动配置UI相关内容
                ui = true
            },
            -- 【自行配置重定向函数】
            ["spark"] = {
                component = {
                    name = "nikki_spark", -- 组件名
                    get_current = "GetCurrent",
                    do_delta = "DoDelta",
                    add_regen = "SetRegenMod",
                    remove_regen = "RemoveRegenMod"
                },
                replica = {
                    get_percent = "GetPercent",
                    get_max = "GetMax",
                    get_rate_scale = "GetRateScale"
                },
                ui = {
                    bank = "sparkbadge",
                    build = "sparkbadge",
                    anim = "anim"
                }
            }

        }
    },
}
