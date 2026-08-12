---@diagnostic disable: lowercase-global
name = "暖暖框架示范Mod【开发版】"
author = "LongFei_gamer"
version = "1.0.0"
desc = [[
暖暖技能框架示范 Mod~
按Z切换形态，按X打开技能轮盘
按R/T/G/H/B/N触发不同的技能测试
详情请看 scripts/defs/test_state_defs.lua 下的 states 配置
]]
description = "Version " .. version .. "\n\n" .. desc

forumthread = ""
api_version = 10

dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false
hamlet_compatible = false

all_clients_require_mod = true
client_only_mod = false

icon_atlas = "modicon.xml"
icon = "modicon.tex"

mod_dependencies = {
    {
        workshop = "workshop-3781535039",
    },
    -- {
    --     ["NikkiFramework"] = false,
    -- },
}