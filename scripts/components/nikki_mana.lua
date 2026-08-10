-- components/nikki_mana.lua
-- 法力值组件：管理法力的最大值、当前值、自然回复与击中回复

local SourceModifierList = require("util/sourcemodifierlist")

-- ====================================================
-- 模块1：组件构造函数
-- ====================================================

local function oncurrent(self, current)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetCurrent(current)
    end
end

local function onrate_scale(self, rate_scale)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetRateScale(rate_scale)
    end
end

local function onmax(self, max)
    if self.inst.replica and self.inst.replica.nikki_mana then
        self.inst.replica.nikki_mana:SetMax(max)
    end
end
local BASE_REGEN = 50 / TUNING.TOTAL_DAY_TIME -- 每天回复 50 点法力
local NikkiMana = Class(function(self, inst)
        self.inst = inst
        self.max = 100
        self.current = self.max
        self.base_regen_rate = BASE_REGEN
        -- 自然回复倍率修饰列表（加法叠加，初始为 1）
        self.regen_mods = SourceModifierList(self.inst, 1, SourceModifierList.additive)
        -- 击中回复倍率修饰列表（加法叠加，初始为 0）
        self.hit_mods = SourceModifierList(self.inst, 0, SourceModifierList.additive)
        -- 计算并同步回复速率缩放等级
        self:UpdateRateScale()
        -- 启动定时更新（每秒触发 OnUpdate）
        self.inst:StartUpdatingComponent(self)
        -- 监听击中事件，触发击中回复
        self.inst:ListenForEvent("onhitother", function(owner, data)
            self:OnHitOther(data)
        end)
    end,
    nil,
    {
        current = oncurrent,
        rate_scale = onrate_scale,
        max = onmax,
    })

-- ====================================================
-- 模块2：数据存取（存档与读档）
-- ====================================================

function NikkiMana:OnSave()
    return {
        current = self.current,
    }
end

function NikkiMana:OnLoad(data)
    if data then
        self.current = data.current or self.max
    end
end

-- ====================================================
-- 模块3：核心数值操作
-- ====================================================

--- 数值变更（带钳制）
function NikkiMana:DoDelta(delta)
    if not delta or delta == 0 then
        return self.current
    end
    self.current = math.clamp(self.current + delta, 0, self.max)
    return self.current
end

--- 获取当前法力值
function NikkiMana:GetCurrent()
    return self.current
end

--- 获取法力上限
function NikkiMana:GetMax()
    return self.max
end

--- 设置法力上限（自动按比例调整当前值）
function NikkiMana:SetMax(max)
    local percent = self:GetPercent()
    self.max = max
    self.current = math.clamp(percent * self.max, 0, self.max)
end

--- 按百分比设置法力值
function NikkiMana:SetPercent(per)
    local target = per * self.max
    local delta = target - self.current
    self:DoDelta(delta)
end

--- 获取当前法力百分比
function NikkiMana:GetPercent()
    return self.current / self.max
end

-- ====================================================
-- 模块4：自然回复系统（Passive Regen）
-- ====================================================

--- 设置自然回复倍率修饰
function NikkiMana:SetRegenMod(source, m, key)
    self.regen_mods:SetModifier(source or self.inst, m, key)
    self:UpdateRateScale()
end

--- 移除自然回复倍率修饰
function NikkiMana:RemoveRegenMod(source, key)
    self.regen_mods:RemoveModifier(source or self.inst, key)
    self:UpdateRateScale()
end

--- 获取当前每秒自然回复量（基础回复 × 倍率）
function NikkiMana:GetCurrentRegenRate()
    return self.regen_mods:Get()
end

-- ====================================================
-- 模块5：击中回复系统（On-Hit Regen）
-- ====================================================

--- 设置击中回复倍率修饰
function NikkiMana:SetHitMod(source, m, key)
    self.hit_mods:SetModifier(source or self.inst, m, key)
end

--- 移除击中回复倍率修饰
function NikkiMana:RemoveHitMod(source, key)
    self.hit_mods:RemoveModifier(source or self.inst, key)
end

--- 获取当前击中回复倍率（叠加值）
function NikkiMana:GetHitRegen()
    return self.hit_mods:Get()
end

--- 击中事件处理：按实际伤害值 × 倍率回复法力
function NikkiMana:OnHitOther(data)
    if not data then
        return
    end

    local damageresolved = data.damageresolved or data.damage or 0
    if damageresolved <= 0 then
        return
    end

    local percent = self:GetHitRegen()
    if percent and percent > 0 then
        local amount = percent * damageresolved
        self:DoDelta(amount)
    end
end

-- ====================================================
-- 模块6：更新与同步（定时驱动）
-- ====================================================

--- 计算并更新回复速率缩放等级（用于 UI 特效反馈）
function NikkiMana:UpdateRateScale()
    local current_rate = self:GetCurrentRegenRate()
    local base_rate = self.base_regen_rate

    local rate_mult = (base_rate ~= 0) and (current_rate / base_rate) or 0

    self.rate_scale =
        (rate_mult >= 20 and RATE_SCALE.INCREASE_HIGH) or
        (rate_mult >= 10 and RATE_SCALE.INCREASE_MED) or
        (rate_mult > 0 and RATE_SCALE.INCREASE_LOW) or
        (rate_mult < -20 and RATE_SCALE.DECREASE_HIGH) or
        (rate_mult < -10 and RATE_SCALE.DECREASE_MED) or
        (rate_mult < 0 and RATE_SCALE.DECREASE_LOW) or
        RATE_SCALE.NEUTRAL
end

--- 获取当前回复速率缩放等级
function NikkiMana:GetRateScale()
    return self.rate_scale
end

--- 定时更新：每秒根据回复速率恢复法力
function NikkiMana:OnUpdate(dt)
    local current_regen_rate = self:GetCurrentRegenRate()
    self:DoDelta(current_regen_rate * dt)
end

return NikkiMana
