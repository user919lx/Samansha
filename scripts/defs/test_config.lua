return {
    -- ========================================================
    -- 数据源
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
    -- 装配目标
    -- ========================================================
    apply_to = {
        player = {
            -- tag = "player",
            prefabs = { "samansha", "wilson" },
        },
        skill = {
            prefabs = { "deerclops" },
        },
        effect = {
            tag = "_combat",
        }
    },
    -- ========================================================
    -- 自定义扩展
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
            apply = function(inst, val, effect_id)
                if inst.components.health and inst.components.health.externalabsorbmodifiers then
                    inst.components.health.externalabsorbmodifiers:SetModifier(inst, val, effect_id)
                end
            end,
            remove = function(inst, effect_id)
                if inst.components.health and inst.components.health.externalabsorbmodifiers then
                    inst.components.health.externalabsorbmodifiers:RemoveModifier(inst, effect_id)
                end
            end
        },
        ["fire_scale"] = {
            apply = function(inst, val, effect_id)
                if inst.components.health ~= nil then
                    inst.components.health.fire_damage_scale = val
                end
            end,
            remove = function(inst, effect_id)
                if inst.components.health ~= nil then
                    inst.components.health.fire_damage_scale = 1
                end
            end
        }
    },
}
