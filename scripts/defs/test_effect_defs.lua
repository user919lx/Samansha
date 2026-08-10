local test_on_apply = function(inst, def, context)
    inst.AnimState:SetBloomEffectHandle("shaders/anim.ksh")
    local name = def.name or "Unnamed Effect"
    if inst.components.talker then inst.components.talker:Say(string.format("效果 %s 激活！", name)) end
    print(string.format("[Test] 效果 %s 激活！", name))
end

local test_on_remove = function(inst, def, context)
    inst.AnimState:ClearBloomEffectHandle()
    local name = def.name or "Unnamed Effect"
    local duration = GetTime() - context.start_time
    if inst.components.talker then inst.components.talker:Say(string.format("效果 %s 失效！", name)) end
    print(string.format("[Test] 效果 %s 失效！持续时间: %s", name, duration))
end

local test_on_update = function(inst, dt, def, context)
    local current_time = GetTime()
    local last_print = context.data.last_print

    -- 测试 fn 轮询：每秒打印一次
    if not last_print or (current_time - last_print >= 1) then
        local name = def.name or "Unnamed Effect"
        local lasted_time = current_time - context.start_time

        -- 【核心优化】：使用语法糖获取总剩余时间，完美兼容 add 和 refresh 模式
        local remaining_time = context:GetTotalRemain()
        local layer = context.layer

        -- 使用 string.format 让日志对齐，方便控制台观察
        print(string.format("[Test] %s 生效中... | 层数: %d | 已生效: %.1fs | 剩余: %.1fs",
            name, layer, lasted_time, remaining_time))

        context.data.last_print = current_time
    end
end

return {
    -- 基础 Effect测试
    ["eff_test_basic"] = {
        name = "基础Effect测试",
        stack = { mode = "ignore" },
        duration = 5,
        tags = { "test_tag_ignore" },
        mods = {
            atk = 1,
            spd = 1
        }, -- 增加 50% 攻击力
        drain = { res = "health", rate = 1 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    -- 刷新模式测试：切入时刷新持续时间
    ["eff_test_refresh"] = {
        name = "刷新模式测试",
        stack = { mode = "refresh" },
        duration = 5,
        mods = { atk = 1 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    -- 叠加模式测试
    ["eff_test_add"] = {
        name = "叠加模式测试",
        stack = { mode = "add", max = 3 },
        duration = 5,
        mods = { atk = 1 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    -- 切换模式测试
    ["eff_test_toggle"] = {
        name = "切换模式测试",
        stack = { mode = "toggle" },
        mods = { atk = 1 },
        cost = { res = "sanity", amount = 10 },
        drain = { res = "sanity", rate = 1 },
        duration = 5,
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    -- 测试Drain效果
    eff_test_drain_hunger = {
        name = "消耗饥饿测试",
        stack = { mode = "toggle" },
        drain = { res = "hunger", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    eff_test_drain_sanity = {
        name = "消耗理智测试",
        stack = { mode = "toggle" },
        drain = { res = "sanity", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    eff_test_drain_health = {
        name = "消耗生命测试",
        stack = { mode = "toggle" },
        drain = { res = "health", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    eff_test_drain_mana = {
        name = "消耗法力测试",
        stack = { mode = "toggle" },
        drain = { res = "mana", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    eff_test_drain_spark = {
        name = "消耗电力测试",
        stack = { mode = "toggle" },
        drain = { res = "spark", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },

    -- 新增：回复型 Effect 测试（不改旧的 drain 定义）
    eff_test_regen_hunger = {
        name = "回复饥饿测试",
        stack = { mode = "toggle" },
        regen = { res = "hunger", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    eff_test_regen_sanity = {
        name = "回复理智测试",
        stack = { mode = "toggle" },
        regen = { res = "sanity", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    eff_test_regen_health = {
        name = "回复生命测试",
        stack = { mode = "toggle" },
        regen = { res = "health", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    eff_test_regen_mana = {
        name = "回复法力测试",
        stack = { mode = "toggle" },
        regen = { res = "mana", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },
    eff_test_regen_spark = {
        name = "回复电力测试",
        stack = { mode = "toggle" },
        regen = { res = "spark", rate = 100 },
        on_apply = test_on_apply,
        on_remove = test_on_remove,
        fn = test_on_update
    },

    -- 默认 Effect 测试 用于测试永久状态效果
    eff_test_default = {
        name = "默认Effect测试",
        stack = { mode = "ignore" },
        mods = { spd = 1 },
        fn = function(inst, dt, def, context)
            -- 每秒打印一次
            local current_time = GetTime()
            local last_print = context.data.last_print
            if not last_print or (current_time - last_print >= 1) then
                local fx = SpawnPrefab("sparks")
                fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
                print(string.format("[Test] %s 生效中... | 层数: %d",
                    def.name, context.layer))
                context.data.last_print = current_time
            end
        end
    },
    eff_test_custom_mod = {
        name = "自定义Modifier测试",
        stack = { mode = "ignore" },
        mods = {
            defense = 0.5,
            fire_scale = 10,
        },
    },


}
