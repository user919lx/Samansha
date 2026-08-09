return {
    ["samansha"] = {
        effect = "defs/test_effect_defs",
        skill = "defs/test_skill_defs",
        state = {
            file = "defs/test_state_defs",
            basic = "basic", -- 基础形态，相关的Skill Effect Triggers等都会被所有state继承
            default = "default", -- 出生时的初始形态
        },
        prefabs = { "samansha", "wilson" },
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
        },
        custom_modifiers = {
            -- 示例：防御减伤 (加法型叠加，0.1 = 10% 减伤)
            ["defense"] = {
                apply = function(inst, val, effect_id, layers)
                    local total_absorb = val * (layers or 1)
                    if inst.components.health and inst.components.health.externalabsorbmodifiers then
                        -- 注意：原生这个接口在战斗判定里是吸收伤害比例
                        inst.components.health.externalabsorbmodifiers:SetModifier(inst, total_absorb, effect_id)
                    end
                end,
                remove = function(inst, effect_id)
                    if inst.components.health and inst.components.health.externalabsorbmodifiers then
                        inst.components.health.externalabsorbmodifiers:RemoveModifier(inst, effect_id)
                    end
                end
            },
            -- 烧伤倍率
            ["fire_scale"] = {
                apply = function(inst, val, effect_id, layers)
                    local total_scale = val * (layers or 1)
                    if inst.components.health ~= nil then
                        inst.components.health.fire_damage_scale = total_scale
                    end
                end,
                remove = function(inst, effect_id)
                    if inst.components.health ~= nil then
                        inst.components.health.fire_damage_scale = 1
                    end
                end
            }
        }
    },
}
