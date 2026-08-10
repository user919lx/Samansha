return {
    -- ========================================================
    -- 1. 全局扩展层 (Global Extensions)
    -- ========================================================
    custom_resources = {
        ["mana"] = {
            component = { name = "nikki_mana" },
            ui = true
        },
        ["spark"] = {
            component = {
                name = "nikki_spark",
                get_current = "GetCurrent",
                do_delta = "DoDelta",
                set_regen = "SetRegenMod",
                remove_regen = "RemoveRegenMod"
            },
            replica = {
                get_percent = "GetPercent",
                get_max = "GetMax",
                get_rate_scale = "GetRateScale"
            },
            ui = { bank = "sparkbadge", build = "sparkbadge", anim = "anim" }
        }
    },
    custom_modifiers = {
        ["defense"] = {
            apply = function(inst, val, effect_id, layers)
                local total_absorb = val * (layers or 1)
                if inst.components.health and inst.components.health.externalabsorbmodifiers then
                    inst.components.health.externalabsorbmodifiers:SetModifier(inst, total_absorb, effect_id)
                end
            end,
            remove = function(inst, effect_id)
                if inst.components.health and inst.components.health.externalabsorbmodifiers then
                    inst.components.health.externalabsorbmodifiers:RemoveModifier(inst, effect_id)
                end
            end
        },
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
    },

    -- ========================================================
    -- 2. 数据源 (Defs) - 直接汇入全局池
    -- ========================================================
    defs = {
        effect = "defs/test_effect_defs",
        skill = "defs/test_skill_defs",
        state = {
            file = "defs/test_state_defs",
            basic = "basic",
            default = "default",
        }
    },

    -- ========================================================
    -- 3. 装配目标 (Apply To) - 告诉框架组件挂给谁
    -- ========================================================
    apply_to = {
        player = {
            tag = "player",
            prefabs = { "samansha", "wilson" },
        },
        skill = {
            prefabs = { "deerclops" },
        },
        effect = {
            tag = "_combat",
        }
    }
}
